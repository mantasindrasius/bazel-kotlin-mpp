# Advanced patterns: internal job coordinator

## 5. Internal Job Coordinator Pattern (Internal Greyhound Topics)

**Critical Rule**: When the same service produces and consumes from a Greyhound topic (internal async processing), use a coordinator pattern.

**Port Definition:**

```typescript
// Secondary port - Job coordinator
interface IJobCoordinator {
  scheduleJob(job: Job): Promise<void>;
  getJobStatus(jobId: string): Promise<JobStatus>;
}

interface Job {
  id: string;
  type: string;
  payload: unknown;
  priority?: number;
}

interface JobStatus {
  id: string;
  status: 'pending' | 'processing' | 'completed' | 'failed';
  result?: unknown;
  error?: string;
}
```

**Production Adapter (Greyhound-Based):**

```typescript
import { GreyhoundPublisher, GreyhoundConsumer } from '@wix/ambassador-greyhound-service/rpc';

export class GreyhoundJobCoordinator implements IJobCoordinator {
  private jobStatuses = new Map<string, JobStatus>();

  constructor(
    private publisher: GreyhoundPublisher,
    private consumer: GreyhoundConsumer,
    private topicName: string,
  ) {
    this.setupConsumer();
  }

  async scheduleJob(job: Job): Promise<void> {
    this.jobStatuses.set(job.id, {
      id: job.id,
      status: 'pending',
    });

    await this.publisher.publish({
      topic: this.topicName,
      message: JSON.stringify(job),
    });
  }

  async getJobStatus(jobId: string): Promise<JobStatus> {
    const status = this.jobStatuses.get(jobId);
    if (!status) {
      throw new Error(`Job ${jobId} not found`);
    }
    return status;
  }

  private setupConsumer() {
    this.consumer.subscribe({
      topic: this.topicName,
      handler: async (message) => {
        const job = JSON.parse(message) as Job;
        await this.processJob(job);
      },
    });
  }

  private async processJob(job: Job): Promise<void> {
    this.jobStatuses.set(job.id, {
      id: job.id,
      status: 'processing',
    });

    try {
      // Process job logic here
      const result = await this.executeJob(job);

      this.jobStatuses.set(job.id, {
        id: job.id,
        status: 'completed',
        result,
      });
    } catch (error) {
      this.jobStatuses.set(job.id, {
        id: job.id,
        status: 'failed',
        error: error.message,
      });
    }
  }

  private async executeJob(job: Job): Promise<unknown> {
    // Delegate to actual job processor
    return {};
  }
}
```

**Test Adapter (In-Memory, Synchronous):**

```typescript
export class InMemoryJobCoordinator implements IJobCoordinator {
  private jobs: Job[] = [];
  private jobStatuses = new Map<string, JobStatus>();
  private jobProcessor?: (job: Job) => Promise<unknown>;

  async scheduleJob(job: Job): Promise<void> {
    this.jobs.push(job);
    this.jobStatuses.set(job.id, {
      id: job.id,
      status: 'pending',
    });
  }

  async getJobStatus(jobId: string): Promise<JobStatus> {
    const status = this.jobStatuses.get(jobId);
    if (!status) {
      throw new Error(`Job ${jobId} not found`);
    }
    return status;
  }

  // Test-specific: Process all jobs synchronously
  async processAllJobs(): Promise<void> {
    const pendingJobs = [...this.jobs];
    this.jobs = [];

    for (const job of pendingJobs) {
      await this.processJob(job);
    }
  }

  private async processJob(job: Job): Promise<void> {
    this.jobStatuses.set(job.id, {
      id: job.id,
      status: 'processing',
    });

    try {
      if (!this.jobProcessor) {
        throw new Error('Job processor not configured');
      }

      const result = await this.jobProcessor(job);

      this.jobStatuses.set(job.id, {
        id: job.id,
        status: 'completed',
        result,
      });
    } catch (error) {
      this.jobStatuses.set(job.id, {
        id: job.id,
        status: 'failed',
        error: error.message,
      });
    }
  }

  // Test configuration
  setJobProcessor(processor: (job: Job) => Promise<unknown>) {
    this.jobProcessor = processor;
  }

  getPendingJobs(): Job[] {
    return [...this.jobs];
  }

  clear() {
    this.jobs = [];
    this.jobStatuses.clear();
  }
}
```

**Service Usage:**

```typescript
export class IconGenerationService implements IIconGenerationService {
  constructor(
    private coordinator: IJobCoordinator,
    private iconGenerator: IIconGenerator,
  ) {
    // In production, wire up consumer to call this method
    if (coordinator instanceof GreyhoundJobCoordinator) {
      coordinator.setJobProcessor((job) => this.processGenerationJob(job));
    }
  }

  async requestIconGeneration(request: IconRequest): Promise<string> {
    const jobId = generateId();

    await this.coordinator.scheduleJob({
      id: jobId,
      type: 'generate-icon',
      payload: request,
    });

    return jobId;
  }

  async getGenerationStatus(jobId: string): Promise<GenerationStatus> {
    const status = await this.coordinator.getJobStatus(jobId);

    return {
      jobId: status.id,
      status: status.status,
      iconUrl: status.result?.iconUrl,
      error: status.error,
    };
  }

  // Internal: Called by coordinator
  private async processGenerationJob(job: Job): Promise<{ iconUrl: string }> {
    const request = job.payload as IconRequest;
    const icon = await this.iconGenerator.generate(request);

    return { iconUrl: icon.url };
  }
}
```

**Test:**

```typescript
describe('IconGenerationService', () => {
  let service: IconGenerationService;
  let coordinator: InMemoryJobCoordinator;
  let iconGenerator: MockIconGenerator;

  beforeEach(() => {
    coordinator = new InMemoryJobCoordinator();
    iconGenerator = new MockIconGenerator();

    service = new IconGenerationService(coordinator, iconGenerator);

    // Wire up job processor for test
    coordinator.setJobProcessor(async (job) => {
      if (job.type === 'generate-icon') {
        const request = job.payload as IconRequest;
        const icon = await iconGenerator.generate(request);
        return { iconUrl: icon.url };
      }
      throw new Error(`Unknown job type: ${job.type}`);
    });
  });

  it('schedules icon generation job', async () => {
    const jobId = await service.requestIconGeneration({ prompt: 'test' });

    const jobs = coordinator.getPendingJobs();
    expect(jobs).toHaveLength(1);
    expect(jobs[0].type).toBe('generate-icon');
    expect(jobs[0].id).toBe(jobId);
  });

  it('processes job and returns result', async () => {
    iconGenerator.setResponse({ url: 'https://test.com/icon.svg' });

    const jobId = await service.requestIconGeneration({ prompt: 'test' });

    // Process jobs synchronously in test
    await coordinator.processAllJobs();

    const status = await service.getGenerationStatus(jobId);
    expect(status.status).toBe('completed');
    expect(status.iconUrl).toBe('https://test.com/icon.svg');
  });

  it('handles job failure', async () => {
    iconGenerator.setFailure(new Error('Generation failed'));

    const jobId = await service.requestIconGeneration({ prompt: 'test' });
    await coordinator.processAllJobs();

    const status = await service.getGenerationStatus(jobId);
    expect(status.status).toBe('failed');
    expect(status.error).toContain('Generation failed');
  });

  it('can check status before processing', async () => {
    const jobId = await service.requestIconGeneration({ prompt: 'test' });

    const status = await service.getGenerationStatus(jobId);
    expect(status.status).toBe('pending');
  });
});
```

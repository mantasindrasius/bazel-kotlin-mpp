# Backend Hexagons (Services)

> **A backend hexagon is a wiring package plus the deep packages it depends on, and each deep
> package is a sub-hexagon** with its own interface (primary port), secondary ports and adapters,
> wired to the others by the composition root in the wiring package. How to judge depth and draw
> those inner boundaries: the [`deep-modules`](../../deep-modules/SKILL.md) skill.

### Boundaries

**Hexagons are complete services** with clear entry points:

1. **gRPC Service Methods** (primary ports)
2. **Express Request Handlers** (primary ports)

**Outside the Hexagon**: External Greyhound consumers (consuming from other services)

**Inside the Hexagon**: Internal Greyhound topics (same service produces/consumes) via coordinator pattern

**Inside the Hexagon, in process**: domain events between the service's deep packages. One package
fires a fact through its event port, and the composition root attaches another package's listener.
Nothing crosses the process, so no Greyhound is involved. A listener that is a Greyhound producer
adapter is best-effort only. A fact another service must receive is written atomically with the
state change (an outbox row in the same transaction) and published from that record by a relay.
The other service's consumer stays outside its own hexagon, as below
(`.agents/skills/deep-modules/references/domain-events.md` § _Events across processes_).

### Ports (Backend)

#### Primary Ports (Driving - Inbound)

Entry points to business logic. The example publishes to another service through a secondary port
(`IEventPublisher`), which is the cross-service pattern. Saving and then publishing is
**best-effort**: a crash between the two loses the message. When the other service must receive
it, record it in an outbox in the same transaction as the save, and let a relay publish it. Facts that one deep package of the service
tells another go through that package's event port instead
(`.agents/skills/deep-modules/references/domain-events.md` § _Part of the exported interface_):

```typescript
// @example/example-server/src/services/pdf-assets-service.ts
export class PdfAssetsService implements IPdfAssetsService {
  constructor(
    private repository: IPdfRepository, // Secondary port
    private storageAdapter: IStorageAdapter, // Secondary port
    private logger: ILogger, // Secondary port
    private eventPublisher: IEventPublisher, // Secondary port (Greyhound producer)
  ) {}

  // Primary port method (gRPC endpoint)
  async uploadAsset(request: UploadAssetRequest): Promise<UploadAssetResponse> {
    // Business logic
    this.logger.info('Uploading asset', { assetId: request.assetId });

    const file = await this.storageAdapter.store(request.file);
    const asset = PdfAsset.create({
      id: request.assetId,
      fileUrl: file.url,
    });

    await this.repository.save(asset);

    // Publish event through port
    await this.eventPublisher.publish({
      type: 'asset.uploaded',
      assetId: asset.id,
    });

    return { success: true, assetId: asset.id };
  }
}
```

#### Secondary Ports (Driven - Outbound)

Interfaces to external dependencies:

```typescript
interface IPdfRepository {
  save(asset: PdfAsset): Promise<void>;
  findById(id: string): Promise<PdfAsset | null>;
}

interface IStorageAdapter {
  store(file: File): Promise<StoredFile>;
  retrieve(url: string): Promise<File>;
}

interface IEventPublisher {
  publish(event: DomainEvent): Promise<void>;
}

interface IServiceClient {
  call(request: Request): Promise<Response>;
}

interface IHttpClient {
  fetch(url: string, options?: RequestInit): Promise<Response>;
}
```

### Backend Adapters (Secondary Ports)

Backend adapters implement external dependencies:

1. **Service Clients**: gRPC clients to other services
2. **HTTP Clients**: `fetch` for external APIs (stubbable via import replacement)
3. **Greyhound Producers**: Publishing events to external topics
4. **Repositories**: Ambassador DataStore, databases
5. **Storage**: Media Platform, file systems

**Example:**

```typescript
// Greyhound producer adapter
export class GreyhoundEventPublisher implements IEventPublisher {
  constructor(private publisher: GreyhoundPublisher) {}
  async publish(event: DomainEvent): Promise<void> {
    await this.publisher.publish({ topic: 'events', message: JSON.stringify(event) });
  }
}

// Service client adapter
export class IconGenerationGrpcClient implements IIconGenerationClient {
  constructor(private client: IconsServiceClient) {}
  async generateIcon(request: GenerateRequest): Promise<GenerateResponse> {
    return await this.client.generateIcon(request);
  }
}
```

### External Greyhound Consumers (Outside Hexagon)

**Critical Rule**: External Greyhound consumers (consuming events from other services) are **outside the hexagon**. They should be one-liners that call a service method.

```typescript
// Consumer (outside hexagon)
export const createProductEventsConsumer = (
  service: IIconsService,
): ConsumerHandler<DomainEvent> => ({
  async handle(event: DomainEvent, aspects) {
    await service.consumeProductDomainEvents(event, aspects.context);
  },
});

// Service handles business logic (inside hexagon)
export class IconsService implements IIconsService {
  constructor(private eventPublisher: IEventPublisher) {}

  async consumeProductDomainEvents(event: DomainEvent): Promise<void> {
    if (event.eventType === 'product.created') {
      await this.iconGenerator.generateForProduct(event.entityId);
      await this.eventPublisher.publish({ type: 'icon.generation.started' });
    }
  }
}
```

### Internal Greyhound Topics (Inside Hexagon)

**Critical Rule**: When the same service both produces and consumes from a Greyhound topic (internal async processing), use a **coordinator pattern** instead of real Greyhound.

**Why**: Internal async processing is an implementation detail, not a hexagon boundary. Using real Greyhound makes tests slow and complex.

**Coordinator Interface:**

```typescript
// Port for internal async coordination
interface IJobCoordinator {
  scheduleJob(job: Job): Promise<void>;
}

// Production: Greyhound-based (async)
export class GreyhoundJobCoordinator implements IJobCoordinator {
  constructor(private publisher: GreyhoundPublisher) {}

  async scheduleJob(job: Job): Promise<void> {
    await this.publisher.publish({
      topic: 'internal-jobs',
      message: JSON.stringify(job),
    });
  }
}

// Test: In-memory (synchronous)
export class InMemoryJobCoordinator implements IJobCoordinator {
  private jobs: Job[] = [];

  async scheduleJob(job: Job): Promise<void> {
    this.jobs.push(job);
    await this.processJob(job); // Process synchronously in tests
  }

  getPendingJobs(): Job[] {
    return [...this.jobs];
  }
}
```

**Service Usage:**

```typescript
export class IconGenerationService {
  constructor(private coordinator: IJobCoordinator) {}

  async requestIconGeneration(request: IconRequest): Promise<void> {
    await this.coordinator.scheduleJob({
      type: 'generate-icon',
      data: request,
    });
  }
}

// Test
it('schedules job', async () => {
  const coordinator = new InMemoryJobCoordinator();
  const service = new IconGenerationService(coordinator);

  await service.requestIconGeneration({ prompt: 'test' });

  expect(coordinator.getPendingJobs()).toHaveLength(1);
});
```

For complete coordinator pattern examples, read `.agents/skills/hexagon-testable-architecture/references/patterns-coordinator.md`.

### Backend Testing Strategy

Test services with stubbed dependencies:

```typescript
describe('PdfAssetsService', () => {
  let service: PdfAssetsService;
  let repository: InMemoryPdfRepository;
  let storage: MockStorageAdapter;

  beforeEach(() => {
    repository = new InMemoryPdfRepository();
    storage = new MockStorageAdapter();
    service = new PdfAssetsService(repository, storage);
  });

  it('uploads asset successfully', async () => {
    storage.setResponse({ url: 'https://storage.com/file.pdf' });

    const response = await service.uploadAsset({
      assetId: 'asset-123',
      file: createTestFile(),
    });

    expect(response.success).toBe(true);

    const saved = await repository.findById('asset-123');
    expect(saved?.fileUrl).toBe('https://storage.com/file.pdf');
    expect(storage.storeCallCount).toBe(1);
  });
});
```

For complete testing examples, read `.agents/skills/hexagon-testable-architecture/references/complex-example.md` and `.agents/skills/hexagon-testable-architecture/references/anti-patterns.md`.

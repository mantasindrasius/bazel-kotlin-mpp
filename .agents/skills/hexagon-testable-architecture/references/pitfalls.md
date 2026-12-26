# Common Pitfalls

### ❌ Don't: Put Business Logic in Consumers

```typescript
// BAD: Business logic in consumer
export const createConsumer = (): ConsumerHandler<Event> => ({
  async handle(event: Event) {
    // ❌ Validation, transformation, decision-making
    if (event.type === 'product.created') {
      const product = await fetchProduct(event.productId);
      if (product.needsIcon) await generateIcon(product);
    }
  },
});

// GOOD: Consumer calls service port (one-liner)
export const createConsumer = (service: IIconsService): ConsumerHandler<Event> => ({
  async handle(event: Event, aspects) {
    await service.consumeProductDomainEvents(event, aspects.context);
  },
});
```

### ❌ Don't: Import Production Adapters in Components

```typescript
// BAD
import { ambassadorClient } from '@wix/server-common';
export const MyComponent = () => {
  const save = () => ambassadorClient.save(data); // ❌ Untestable
};

// GOOD
interface MyComponentProps {
  apiAdapter: ApiAdapter;
}
export const MyComponent = ({ apiAdapter }: MyComponentProps) => {
  const save = () => apiAdapter.save(data); // ✅ Testable
};
```

### ❌ Don't: Use Real Greyhound for Internal Topics

```typescript
// BAD: Using real Greyhound for internal async processing
export class JobService {
  constructor(
    private greyhoundPublisher: GreyhoundPublisher,
    private greyhoundConsumer: GreyhoundConsumer,
  ) {}

  async scheduleJob(job: Job): Promise<void> {
    // ❌ Publishing to internal topic couples to Greyhound
    await this.greyhoundPublisher.publish({
      topic: 'internal-jobs',
      message: JSON.stringify(job),
    });
  }
}

// Test requires real Greyhound infrastructure
describe('JobService', () => {
  it('schedules job', async () => {
    // ❌ Slow, requires Greyhound setup
    const greyhound = await setupGreyhound();
    const service = new JobService(greyhound.publisher, greyhound.consumer);
    // ...
  });
});

// GOOD: Use coordinator pattern for internal topics
interface IJobCoordinator {
  scheduleJob(job: Job): Promise<void>;
}

export class JobService {
  constructor(private coordinator: IJobCoordinator) {} // ✅ Testable

  async scheduleJob(job: Job): Promise<void> {
    await this.coordinator.scheduleJob(job);
  }
}

// Test with in-memory coordinator
describe('JobService', () => {
  it('schedules job', async () => {
    const coordinator = new InMemoryJobCoordinator(); // ✅ Fast, synchronous
    const service = new JobService(coordinator);
    await service.scheduleJob(job);

    expect(coordinator.getPendingJobs()).toHaveLength(1);
  });
});
```

### ❌ Don't: Leak Implementation Details to Domain

```typescript
// BAD: Domain depends on database
class PdfAsset {
  @Column() // ❌ TypeORM decorator
  id: string;
}

// GOOD: Pure domain
class PdfAsset {
  constructor(public id: string) {} // ✅ No framework coupling
}
```

# Advanced patterns: service client, HTTP client, repository, event publisher

## Advanced Patterns

### 1. Service Client Pattern (gRPC/HTTP Communication)

**Port Definition:**

```typescript
// Secondary port - Service client
interface IIconGenerationClient {
  generateIcon(request: GenerateIconRequest): Promise<GeneratedIcon>;
  getGenerationStatus(jobId: string): Promise<GenerationStatus>;
}
```

**Production Adapter (gRPC Client):**

```typescript
import { IconsServiceClient } from '@wix/example-icons-api';

export class IconGenerationGrpcClient implements IIconGenerationClient {
  constructor(private client: IconsServiceClient) {}

  async generateIcon(request: GenerateIconRequest): Promise<GeneratedIcon> {
    const response = await this.client.generateIcon({
      prompt: request.prompt,
      style: request.style,
      size: request.size,
    });

    return {
      iconId: response.iconId,
      url: response.url,
      status: response.status,
    };
  }

  async getGenerationStatus(jobId: string): Promise<GenerationStatus> {
    const response = await this.client.getGenerationStatus({ jobId });
    return {
      status: response.status,
      progress: response.progress,
      error: response.error,
    };
  }
}
```

**Test Adapter (Mock):**

```typescript
export class MockIconGenerationClient implements IIconGenerationClient {
  generateCallCount = 0;
  private responses = new Map<string, GeneratedIcon>();

  async generateIcon(request: GenerateIconRequest): Promise<GeneratedIcon> {
    this.generateCallCount++;

    const iconId = `icon-${this.generateCallCount}`;
    const icon: GeneratedIcon = {
      iconId,
      url: `https://test.com/icons/${iconId}.svg`,
      status: 'completed',
    };

    this.responses.set(iconId, icon);
    return icon;
  }

  async getGenerationStatus(jobId: string): Promise<GenerationStatus> {
    return {
      status: 'completed',
      progress: 100,
      error: undefined,
    };
  }

  // Test configuration
  setFailure(shouldFail: boolean) {
    if (shouldFail) {
      this.generateIcon = async () => {
        throw new Error('Icon generation failed');
      };
    }
  }
}
```

### 2. HTTP Client Pattern (Fetch Wrapper)

**Port Definition:**

```typescript
// Secondary port - HTTP client
interface IHttpClient {
  fetch<T>(url: string, options?: RequestInit): Promise<T>;
  get<T>(url: string): Promise<T>;
  post<T>(url: string, body: unknown): Promise<T>;
}
```

**Production Adapter (Fetch):**

```typescript
export class FetchHttpClient implements IHttpClient {
  async fetch<T>(url: string, options?: RequestInit): Promise<T> {
    const response = await fetch(url, options);

    if (!response.ok) {
      throw new Error(`HTTP ${response.status}: ${response.statusText}`);
    }

    return (await response.json()) as T;
  }

  async get<T>(url: string): Promise<T> {
    return this.fetch<T>(url, { method: 'GET' });
  }

  async post<T>(url: string, body: unknown): Promise<T> {
    return this.fetch<T>(url, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(body),
    });
  }
}
```

**Test Adapter (Stub):**

```typescript
export class StubHttpClient implements IHttpClient {
  private responses = new Map<string, unknown>();
  fetchCallCount = 0;
  lastFetchedUrl: string | null = null;

  async fetch<T>(url: string, options?: RequestInit): Promise<T> {
    this.fetchCallCount++;
    this.lastFetchedUrl = url;

    const response = this.responses.get(url);
    if (!response) {
      throw new Error(`No stub response for ${url}`);
    }

    return response as T;
  }

  async get<T>(url: string): Promise<T> {
    return this.fetch<T>(url, { method: 'GET' });
  }

  async post<T>(url: string, body: unknown): Promise<T> {
    return this.fetch<T>(url, {
      method: 'POST',
      body: JSON.stringify(body),
    });
  }

  // Test configuration
  setResponse<T>(url: string, response: T) {
    this.responses.set(url, response);
  }

  clear() {
    this.responses.clear();
    this.fetchCallCount = 0;
    this.lastFetchedUrl = null;
  }
}
```

### 3. Repository Pattern (Data Access)

**Port Definition:**

```typescript
// Secondary port
interface IOrderRepository {
  save(order: Order): Promise<void>;
  findById(id: string): Promise<Order | null>;
  findByUserId(userId: string): Promise<Order[]>;
  delete(id: string): Promise<void>;
  findByStatus(status: OrderStatus): Promise<Order[]>;
}
```

**Production Adapter (Ambassador DataStore):**

```typescript
import { DataStore } from '@wix/ambassador-datastore-server/rpc';

export class AmbassadorOrderRepository implements IOrderRepository {
  constructor(private datastore: DataStore) {}

  async save(order: Order): Promise<void> {
    await this.datastore.put({
      appId: 'orders-app',
      namespace: 'orders',
      itemId: order.id,
      item: JSON.stringify({
        userId: order.userId,
        items: order.items,
        total: order.total,
        status: order.status,
      }),
    });
  }

  async findById(id: string): Promise<Order | null> {
    const result = await this.datastore.get({
      appId: 'orders-app',
      namespace: 'orders',
      itemId: id,
    });

    if (!result.item) return null;

    const data = JSON.parse(result.item);
    return new Order(id, data.userId, data.items, data.total, data.status);
  }

  async findByUserId(userId: string): Promise<Order[]> {
    const results = await this.datastore.query({
      appId: 'orders-app',
      namespace: 'orders',
      filter: { userId },
    });

    return results.items.map((item) => {
      const data = JSON.parse(item.item);
      return new Order(item.itemId, data.userId, data.items, data.total, data.status);
    });
  }

  async delete(id: string): Promise<void> {
    await this.datastore.delete({
      appId: 'orders-app',
      namespace: 'orders',
      itemId: id,
    });
  }

  async findByStatus(status: OrderStatus): Promise<Order[]> {
    const results = await this.datastore.query({
      appId: 'orders-app',
      namespace: 'orders',
      filter: { status },
    });

    return results.items.map((item) => {
      const data = JSON.parse(item.item);
      return new Order(item.itemId, data.userId, data.items, data.total, data.status);
    });
  }
}
```

**Test Adapter (In-Memory):**

```typescript
export class InMemoryOrderRepository implements IOrderRepository {
  private orders = new Map<string, Order>();

  async save(order: Order): Promise<void> {
    this.orders.set(order.id, order);
  }

  async findById(id: string): Promise<Order | null> {
    return this.orders.get(id) || null;
  }

  async findByUserId(userId: string): Promise<Order[]> {
    return Array.from(this.orders.values()).filter((order) => order.userId === userId);
  }

  async delete(id: string): Promise<void> {
    this.orders.delete(id);
  }

  async findByStatus(status: OrderStatus): Promise<Order[]> {
    return Array.from(this.orders.values()).filter((order) => order.order.status === status);
  }

  // Test helpers
  clear() {
    this.orders.clear();
  }
  count(): number {
    return this.orders.size;
  }
  all(): Order[] {
    return Array.from(this.orders.values());
  }
}
```

### 4. Greyhound Event Publisher Pattern

**Port Definition:**

```typescript
interface IEventPublisher {
  publish(event: DomainEvent): Promise<void>;
  publishBatch(events: DomainEvent[]): Promise<void>;
}

interface DomainEvent {
  type: string;
  aggregateId: string;
  payload: unknown;
  timestamp: Date;
}
```

**Production Adapter (Greyhound):**

```typescript
import { GreyhoundPublisher } from '@wix/ambassador-greyhound-service/rpc';

export class GreyhoundEventPublisher implements IEventPublisher {
  constructor(
    private publisher: GreyhoundPublisher,
    private topicName: string,
  ) {}

  async publish(event: DomainEvent): Promise<void> {
    await this.publisher.publish({
      topic: this.topicName,
      message: JSON.stringify({
        type: event.type,
        aggregateId: event.aggregateId,
        payload: event.payload,
        timestamp: event.timestamp.toISOString(),
      }),
    });
  }

  async publishBatch(events: DomainEvent[]): Promise<void> {
    await this.publisher.publishBatch({
      topic: this.topicName,
      messages: events.map((event) => ({
        value: JSON.stringify({
          type: event.type,
          aggregateId: event.aggregateId,
          payload: event.payload,
          timestamp: event.timestamp.toISOString(),
        }),
      })),
    });
  }
}
```

**Test Adapter (In-Memory):**

```typescript
export class InMemoryEventPublisher implements IEventPublisher {
  publishedEvents: DomainEvent[] = [];

  async publish(event: DomainEvent): Promise<void> {
    this.publishedEvents.push(event);
  }

  async publishBatch(events: DomainEvent[]): Promise<void> {
    this.publishedEvents.push(...events);
  }

  // Test helpers
  clear() {
    this.publishedEvents = [];
  }
  getEventsByType(type: string): DomainEvent[] {
    return this.publishedEvents.filter((e) => e.type === type);
  }
  assertEventPublished(type: string, aggregateId: string) {
    const found = this.publishedEvents.some(
      (e) => e.type === type && e.aggregateId === aggregateId,
    );
    if (!found) {
      throw new Error(`Expected event ${type} for ${aggregateId} to be published`);
    }
  }
}
```

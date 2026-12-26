# Dependency injection strategies and migration

## Dependency Injection Strategies

### Manual DI (Recommended for Small Services)

```typescript
// bootstrap.ts
export function bootstrap() {
  // Create adapters
  const datastore = createDataStore();
  const orderRepository = new AmbassadorOrderRepository(datastore);
  const paymentService = new StripePaymentService(stripe);
  const emailService = new SendGridEmailService(sendgrid);

  // Create use cases
  const createOrderUseCase = new CreateOrderUseCase(orderRepository, paymentService, emailService);

  // Create service
  const orderService = new OrderService(
    createOrderUseCase,
    /* other use cases */
  );

  return { orderService };
}
```

### Factory Pattern

```typescript
// factories/use-case-factory.ts
export class UseCaseFactory {
  constructor(
    private repository: IOrderRepository,
    private paymentService: IPaymentService,
    private emailService: IEmailService,
  ) {}

  createOrderUseCase(): CreateOrderUseCase {
    return new CreateOrderUseCase(this.repository, this.paymentService, this.emailService);
  }

  cancelOrderUseCase(): CancelOrderUseCase {
    return new CancelOrderUseCase(this.repository, this.paymentService);
  }
}

// Test factory
export class TestUseCaseFactory extends UseCaseFactory {
  constructor() {
    super(new InMemoryOrderRepository(), new MockPaymentService(), new StubEmailService());
  }
}
```

### Wix Bootstrap Pattern (Current Approach)

```typescript
// src/index.ts
import { bootstrap } from '@wix/serverless-bootstrap';
import { apiGwClient } from '@wix/serverless-api-gw-client';
import { ambassadorPlugin } from '@wix/ambassador-serverless-bootstrap/plugin';
import { greyhound } from '@wix/ambassador-greyhound-serverless-bootstrap/plugin';

import { OrderService } from './services/order-service';
import { AmbassadorOrderRepository } from './adapters/repositories/ambassador-order-repository';

bootstrap({})
  .use(apiGwClient)
  .use(ambassadorPlugin)
  .use(greyhound)
  .config(appConfig)
  .service((ctx) => {
    // Create adapters from context
    const orderRepository = new AmbassadorOrderRepository(ctx.datastore);
    const paymentService = new StripePaymentService(ctx.stripe);
    const emailService = new SendGridEmailService(ctx.sendgrid);

    // Create use cases
    const createOrderUseCase = new CreateOrderUseCase(
      orderRepository,
      paymentService,
      emailService,
    );

    // Create and return service
    return new OrderService(createOrderUseCase);
  })
  .start();
```

## Migration Strategy

### Migrating Existing Code to Hexagonal Architecture

**Step 1: Identify the Hexagon Boundary**

Determine what should be inside (business logic) vs outside (infrastructure).

**Step 2: Extract Ports (Interfaces)**

```typescript
// Before: Direct database access
class OrderService {
  async createOrder(data) {
    await db.query('INSERT INTO orders...', data);
  }
}

// After: Extract port
interface IOrderRepository {
  save(order: Order): Promise<void>;
}

class OrderService {
  constructor(private repository: IOrderRepository) {}

  async createOrder(data) {
    const order = new Order(data);
    await this.repository.save(order);
  }
}
```

**Step 3: Create Adapters**

```typescript
// Production adapter
class PostgresOrderRepository implements IOrderRepository {
  async save(order: Order): Promise<void> {
    await db.query('INSERT INTO orders...', order);
  }
}

// Test adapter
class InMemoryOrderRepository implements IOrderRepository {
  private orders = [];

  async save(order: Order): Promise<void> {
    this.orders.push(order);
  }
}
```

**Step 4: Write Tests with Test Adapters**

```typescript
describe('OrderService', () => {
  it('creates order', async () => {
    const repository = new InMemoryOrderRepository();
    const service = new OrderService(repository);

    await service.createOrder({/* data */});

    expect(repository.count()).toBe(1);
  });
});
```

**Step 5: Refactor Gradually**

Start with critical business logic, then expand.

## Summary

Hexagonal architecture creates:

- **Testable** business logic (no external dependencies)
- **Flexible** infrastructure (swap implementations)
- **Maintainable** code (clear boundaries)
- **Fast** tests (in-memory, no I/O)

**Key Principles:**

1. Business logic at the center
2. Ports define contracts (interfaces)
3. Adapters implement contracts
4. Test with doubles, not real infrastructure
5. Dependencies point inward (toward domain)

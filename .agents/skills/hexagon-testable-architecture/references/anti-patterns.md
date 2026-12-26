# Testing Anti-Patterns

### ❌ Anti-Pattern 1: Testing Adapters Instead of Use Cases

```typescript
// BAD: Testing the adapter implementation
describe('PostgresOrderRepository', () => {
  it('saves order to database', async () => {
    const repo = new PostgresOrderRepository(db);
    await repo.save(order);
    // Testing SQL details...
  });
});
```

**Problem**: You're testing infrastructure, not business logic.

**Solution**: Test use cases with stubbed adapters.

### ❌ Anti-Pattern 2: Real Dependencies in Tests

```typescript
// BAD: Using real database
describe('CreateOrderUseCase', () => {
  let realDatabase: PostgresDatabase;

  beforeEach(async () => {
    realDatabase = await connectToDatabase();
    await realDatabase.migrate();
  });

  it('creates order', async () => {
    // Test with real DB...
  });
});
```

**Problem**: Slow, flaky, requires infrastructure setup.

**Solution**: Use in-memory implementations.

### ❌ Anti-Pattern 3: Partial Mocking

```typescript
// BAD: Mocking only part of the dependency
const orderRepository = {
  save: jest.fn(),
  // Missing other methods!
};
```

**Problem**: Incomplete interface, breaks if use case calls other methods.

**Solution**: Implement full interface with test double class.

### ❌ Anti-Pattern 4: No Assertions on Side Effects

```typescript
// BAD: Only checking return value
it('creates order', async () => {
  const result = await useCase.execute(input);
  expect(result.orderId).toBeDefined();
  // Missing: Did it save? Did it publish event? Did it send email?
});
```

**Problem**: Use case might skip critical steps and test still passes.

**Solution**: Assert all expected interactions.

```typescript
// GOOD
it('creates order', async () => {
  const result = await useCase.execute(input);

  expect(result.orderId).toBeDefined();

  const saved = await repository.findById(result.orderId);
  expect(saved).toBeDefined();

  eventPublisher.assertEventPublished('order.created', result.orderId);
  emailService.assertEmailSentTo(input.userEmail);
  paymentService.assertChargeCalledWith(input.total);
});
```

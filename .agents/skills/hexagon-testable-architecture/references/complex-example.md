# Complex Business Logic Example

### Use Case: Process Order with Inventory Check

**Domain Entities:**

```typescript
class Order {
  constructor(
    public id: string,
    public userId: string,
    public items: OrderItem[],
    public total: number,
    public status: OrderStatus = 'pending',
  ) {}

  validate(): void {
    if (this.items.length === 0) {
      throw new OrderValidationError('Order must have at least one item');
    }
    if (this.total <= 0) {
      throw new OrderValidationError('Total must be positive');
    }
  }

  confirm(): void {
    if (this.status !== 'pending') {
      throw new OrderStateError('Can only confirm pending orders');
    }
    this.status = 'confirmed';
  }

  cancel(): void {
    if (this.status === 'shipped') {
      throw new OrderStateError('Cannot cancel shipped orders');
    }
    this.status = 'cancelled';
  }
}

class OrderItem {
  constructor(
    public productId: string,
    public quantity: number,
    public price: number,
  ) {}

  get total(): number {
    return this.quantity * this.price;
  }
}
```

**Ports:**

```typescript
// Repository port
interface IOrderRepository {
  save(order: Order): Promise<void>;
  findById(id: string): Promise<Order | null>;
}

// Inventory service port
interface IInventoryService {
  checkAvailability(productId: string, quantity: number): Promise<boolean>;
  reserve(productId: string, quantity: number): Promise<void>;
  release(productId: string, quantity: number): Promise<void>;
}

// Payment service port
interface IPaymentService {
  charge(userId: string, amount: number): Promise<Payment>;
}

// Notification port
interface INotificationService {
  sendOrderConfirmation(userId: string, orderId: string): Promise<void>;
  sendInventoryAlert(productId: string): Promise<void>;
}
```

**Use Case:**

```typescript
export class ProcessOrderUseCase {
  constructor(
    private orderRepository: IOrderRepository,
    private inventoryService: IInventoryService,
    private paymentService: IPaymentService,
    private notificationService: INotificationService,
    private eventPublisher: IEventPublisher,
  ) {}

  async execute(input: ProcessOrderInput): Promise<ProcessOrderResult> {
    // 1. Create and validate order
    const order = new Order(
      generateId(),
      input.userId,
      input.items,
      this.calculateTotal(input.items),
    );
    order.validate();

    // 2. Check inventory for all items
    const inventoryChecks = await Promise.all(
      order.items.map((item) =>
        this.inventoryService.checkAvailability(item.productId, item.quantity),
      ),
    );

    const allAvailable = inventoryChecks.every((available) => available);
    if (!allAvailable) {
      throw new InsufficientInventoryError('Some items are out of stock');
    }

    // 3. Reserve inventory
    await Promise.all(
      order.items.map((item) => this.inventoryService.reserve(item.productId, item.quantity)),
    );

    try {
      // 4. Process payment
      const payment = await this.paymentService.charge(order.userId, order.total);

      // 5. Confirm order
      order.confirm();
      await this.orderRepository.save(order);

      // 6. Publish event
      await this.eventPublisher.publish({
        type: 'order.confirmed',
        aggregateId: order.id,
        payload: { orderId: order.id, userId: order.userId, total: order.total },
        timestamp: new Date(),
      });

      // 7. Send confirmation
      await this.notificationService.sendOrderConfirmation(order.userId, order.id);

      return {
        orderId: order.id,
        status: 'success',
        paymentId: payment.id,
      };
    } catch (error) {
      // Rollback: Release inventory
      await Promise.all(
        order.items.map((item) => this.inventoryService.release(item.productId, item.quantity)),
      );

      throw error;
    }
  }

  private calculateTotal(items: OrderItem[]): number {
    return items.reduce((sum, item) => sum + item.total, 0);
  }
}
```

**Complete Test:**

```typescript
describe('ProcessOrderUseCase', () => {
  let useCase: ProcessOrderUseCase;
  let orderRepository: InMemoryOrderRepository;
  let inventoryService: MockInventoryService;
  let paymentService: MockPaymentService;
  let notificationService: MockNotificationService;
  let eventPublisher: InMemoryEventPublisher;

  beforeEach(() => {
    orderRepository = new InMemoryOrderRepository();
    inventoryService = new MockInventoryService();
    paymentService = new MockPaymentService();
    notificationService = new MockNotificationService();
    eventPublisher = new InMemoryEventPublisher();

    useCase = new ProcessOrderUseCase(
      orderRepository,
      inventoryService,
      paymentService,
      notificationService,
      eventPublisher,
    );
  });

  it('processes order successfully when inventory available', async () => {
    // Arrange
    const input: ProcessOrderInput = {
      userId: 'user-123',
      items: [
        { productId: 'prod-1', quantity: 2, price: 10 },
        { productId: 'prod-2', quantity: 1, price: 20 },
      ],
    };

    inventoryService.setAvailability('prod-1', true);
    inventoryService.setAvailability('prod-2', true);
    paymentService.setSuccessResponse({ id: 'payment-123', status: 'completed' });

    // Act
    const result = await useCase.execute(input);

    // Assert
    expect(result.status).toBe('success');
    expect(result.orderId).toBeDefined();
    expect(result.paymentId).toBe('payment-123');

    // Verify order saved
    const order = await orderRepository.findById(result.orderId);
    expect(order?.status).toBe('confirmed');
    expect(order?.total).toBe(40);

    // Verify inventory reserved
    inventoryService.assertReserved('prod-1', 2);
    inventoryService.assertReserved('prod-2', 1);

    // Verify payment charged
    paymentService.assertChargeCalledWith('user-123', 40);

    // Verify event published
    eventPublisher.assertEventPublished('order.confirmed', result.orderId);

    // Verify notification sent
    notificationService.assertConfirmationSentTo('user-123', result.orderId);
  });

  it('fails when inventory unavailable', async () => {
    // Arrange
    const input: ProcessOrderInput = {
      userId: 'user-123',
      items: [{ productId: 'prod-1', quantity: 2, price: 10 }],
    };

    inventoryService.setAvailability('prod-1', false); // Out of stock

    // Act & Assert
    await expect(useCase.execute(input)).rejects.toThrow(InsufficientInventoryError);

    // Verify no side effects
    expect(orderRepository.count()).toBe(0);
    expect(inventoryService.reserveCallCount).toBe(0);
    expect(paymentService.chargeCallCount).toBe(0);
    expect(eventPublisher.publishedEvents).toHaveLength(0);
    expect(notificationService.sentNotifications).toHaveLength(0);
  });

  it('releases inventory when payment fails', async () => {
    // Arrange
    const input: ProcessOrderInput = {
      userId: 'user-123',
      items: [{ productId: 'prod-1', quantity: 2, price: 10 }],
    };

    inventoryService.setAvailability('prod-1', true);
    paymentService.setFailure(new Error('Insufficient funds'));

    // Act & Assert
    await expect(useCase.execute(input)).rejects.toThrow('Insufficient funds');

    // Verify inventory was reserved then released
    inventoryService.assertReserved('prod-1', 2);
    inventoryService.assertReleased('prod-1', 2);

    // Verify no order saved
    expect(orderRepository.count()).toBe(0);

    // Verify no event published
    expect(eventPublisher.publishedEvents).toHaveLength(0);
  });
});
```

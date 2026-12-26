# Fluent Test Patterns — JUnit Jupiter + AssertJ

Idiomatic patterns for JUnit 5 (Jupiter) with AssertJ fluent assertions.

## Three-Act Structure with Jupiter

```java
@DisplayName("Order Service")
class OrderServiceTest {

    @Test
    @DisplayName("applies percentage discount before calculating the total")
    void appliesPercentageDiscount() {
        // Given
        var order = anOrder()
            .withItems(anItem("Widget", 10.00, 3))
            .withDiscount(percent(10))
            .build();

        // When
        var total = orderService.calculateTotal(order);

        // Then
        assertThat(total).isEqualTo(27.00);
    }

    @Test
    @DisplayName("rejects an order with no items")
    void rejectsEmptyOrder() {
        // Given
        var order = anOrder().withNoItems().build();

        // When / Then
        assertValidationError(() -> orderService.submit(order))
            .hasMessageContaining("at least one item");
    }
}
```

## @DisplayName as Specification

`@DisplayName` turns the test report into a readable spec:

```java
@DisplayName("User Service")
class UserServiceTest {

    @Test
    @DisplayName("creates an active user with a generated UUID")
    void createsActiveUser() { ... }

    @Test
    @DisplayName("rejects registration when the email is already taken")
    void rejectsDuplicateEmail() { ... }

    @Test
    @DisplayName("deactivates a user and revokes all active sessions")
    void deactivatesUser() { ... }

    @Test
    @DisplayName("returns empty when the user ID does not exist")
    void returnsEmptyForMissingUser() { ... }
}
```

The report reads:
```
User Service
  ✓ creates an active user with a generated UUID
  ✓ rejects registration when the email is already taken
  ✓ deactivates a user and revokes all active sessions
  ✓ returns empty when the user ID does not exist
```

## @Nested for Grouped Scenarios

Use one level of `@Nested` to group related scenarios — never deeper:

```java
@DisplayName("Payment Processing")
class PaymentProcessingTest {

    @Nested
    @DisplayName("with a valid credit card")
    class ValidCard {

        @Test
        @DisplayName("charges the full amount for orders without discount")
        void chargesFullAmount() { ... }

        @Test
        @DisplayName("charges the discounted amount when a coupon is applied")
        void chargesDiscountedAmount() { ... }
    }

    @Nested
    @DisplayName("with an expired credit card")
    class ExpiredCard {

        @Test
        @DisplayName("rejects the payment with a clear error message")
        void rejectsPayment() { ... }

        @Test
        @DisplayName("does not create an order when payment is rejected")
        void doesNotCreateOrder() { ... }
    }
}
```

## Builder Pattern

Java builders use method chaining with `this` return:

```java
public class OrderBuilder {
    private String id = "order-1";
    private String customerId = "customer-1";
    private List<OrderItem> items = List.of(anItem().build());
    private OrderStatus status = OrderStatus.PENDING;
    private Discount discount = null;

    public static OrderBuilder anOrder() {
        return new OrderBuilder();
    }

    public OrderBuilder withId(String id) {
        this.id = id;
        return this;
    }

    public OrderBuilder withCustomerId(String customerId) {
        this.customerId = customerId;
        return this;
    }

    public OrderBuilder withItems(OrderItem... items) {
        this.items = List.of(items);
        return this;
    }

    public OrderBuilder withNoItems() {
        this.items = List.of();
        return this;
    }

    public OrderBuilder withStatus(OrderStatus status) {
        this.status = status;
        return this;
    }

    public OrderBuilder withDiscount(Discount discount) {
        this.discount = discount;
        return this;
    }

    public Order build() {
        return new Order(id, customerId, items, status, discount);
    }
}
```

Usage — tests import static `anOrder()`:

```java
import static com.example.testutil.OrderBuilder.anOrder;
import static com.example.testutil.OrderItemBuilder.anItem;

@Test
@DisplayName("charges the customer for a paid order")
void chargesCustomer() {
    // Given
    var order = anOrder()
        .withItems(anItem("Widget", 25.00).build())
        .withStatus(OrderStatus.PAID)
        .build();

    // When
    service.process(order);

    // Then
    assertThat(payments.lastCharge()).isEqualTo(25.00);
}
```

## AssertJ Fluent Assertions

Prefer domain-specific asserts (see Custom AssertJ Assertions below) over raw `assertThat` chains:

```java
// Instead of:
assertEquals("Alice", user.getName());
assertTrue(user.isActive());
assertNotNull(user.getId());

// Also avoid — extracting primitives is noisy and loses domain intent:
assertThat(user).extracting(User::isActive).isEqualTo(true);

// Write:
assertThatUser(user)
    .isActive()
    .hasName("Alice")
    .hasValidId();
```

### Collection Assertions

Assert on whole objects using builders — the expected item reads like a spec:

```java
assertThat(userService.findByRole("admin"))
    .containsExactly(
        aUser().withName("Alice").withRole("admin").build(),
        aUser().withName("Bob").withRole("admin").build()
    );
```

When objects don't implement `equals` or you need partial matching, use `satisfiesExactly` to compose per-element assertions:

```java
assertThat(orderService.findRecent())
    .hasSize(2)
    .satisfiesExactly(
        order -> assertThatOrder(order).isPaid().hasTotal(49.99),
        order -> assertThatOrder(order).isPending().hasTotal(12.00)
    );
```

Use `allSatisfy` when every element must meet the same condition:

```java
assertThat(userService.findActive())
    .allSatisfy(user -> assertThatUser(user).isActive().hasRole("member"));
```

Filter first, then assert — reads as "among the paid orders, all totals are positive":

```java
assertThat(orders)
    .filteredOn(Order::isPaid)
    .allSatisfy(order -> assertThatOrder(order).hasPositiveTotal());
```

### Exception Assertions

Wrap typed exception catches in domain-specific assert helpers using `catchThrowableOfType`:

```java
// test-utils/InsufficientFundsAssert.java
public class InsufficientFundsAssert
    extends AbstractThrowableAssert<InsufficientFundsAssert, InsufficientFundsException> {

    private InsufficientFundsAssert(InsufficientFundsException actual) {
        super(actual, InsufficientFundsAssert.class);
    }

    public static InsufficientFundsAssert assertInsufficientFunds(ThrowingCallable action) {
        var ex = catchThrowableOfType(action, InsufficientFundsException.class);
        assertThat(ex).isNotNull();
        return new InsufficientFundsAssert(ex);
    }

    public InsufficientFundsAssert hasBalance(double expected) {
        if (Math.abs(actual.getCurrentBalance() - expected) > 0.01) {
            failWithMessage("expected balance %.2f but was %.2f", expected, actual.getCurrentBalance());
        }
        return this;
    }
}
```

Usage reads as a domain sentence:

```java
assertInsufficientFunds(() -> service.withdraw(account, 1000.00))
    .hasBalance(50.00)
    .hasMessageContaining("balance too low");
```

## Custom AssertJ Assertions

Build domain-specific assertion classes:

```java
public class UserAssert extends AbstractAssert<UserAssert, User> {

    public UserAssert(User actual) {
        super(actual, UserAssert.class);
    }

    public static UserAssert assertThatUser(User actual) {
        return new UserAssert(actual);
    }

    public UserAssert isActive() {
        isNotNull();
        if (!actual.isActive()) {
            failWithMessage("expected user '%s' to be active", actual.getName());
        }
        return this;
    }

    public UserAssert hasEmail(String expected) {
        isNotNull();
        if (!actual.getEmail().equals(expected)) {
            failWithMessage("expected email '%s' but was '%s'", expected, actual.getEmail());
        }
        return this;
    }

    public UserAssert hasRole(String expected) {
        isNotNull();
        if (!actual.getRole().equals(expected)) {
            failWithMessage("expected role '%s' but was '%s'", expected, actual.getRole());
        }
        return this;
    }
}
```

Tests chain domain assertions fluently:

```java
import static com.example.testutil.UserAssert.assertThatUser;

@Test
@DisplayName("creates an active admin user with the given email")
void createsAdminUser() {
    // Given
    var request = aCreateUserRequest()
        .withEmail("alice@example.com")
        .withRole("admin")
        .build();

    // When
    var user = userService.create(request);

    // Then
    assertThatUser(user)
        .isActive()
        .hasEmail("alice@example.com")
        .hasRole("admin");
}
```

## Parameterized Tests

Jupiter's `@ParameterizedTest` with `@CsvSource` for data-driven scenarios:

```java
@ParameterizedTest(name = "rejects invalid email: {0}")
@CsvSource({
    "no-at-sign",
    "@missing-local",
    "double@@at.com",
    "trailing-dot.@example.com"
})
@DisplayName("rejects invalid email formats")
void rejectsInvalidEmail(String invalidEmail) {
    // Given
    var request = aCreateUserRequest().withEmail(invalidEmail).build();

    // When / Then
    assertValidationError(() -> userService.create(request))
        .hasMessageContaining("Invalid email");
}
```

Use `@MethodSource` when test data needs builders:

```java
@ParameterizedTest(name = "calculates total for {0}")
@MethodSource("orderScenarios")
void calculatesOrderTotal(String scenario, Order order, double expectedTotal) {
    assertThat(orderService.calculateTotal(order)).isEqualTo(expectedTotal);
}

static Stream<Arguments> orderScenarios() {
    return Stream.of(
        arguments("single item",
            anOrder().withItems(anItem("A", 10.00).build()).build(),
            10.00),
        arguments("multiple items",
            anOrder().withItems(anItem("A", 10.00).build(), anItem("B", 20.00).build()).build(),
            30.00),
        arguments("with 10% discount",
            anOrder().withItems(anItem("A", 100.00).build()).withDiscount(percent(10)).build(),
            90.00)
    );
}
```

Reserve parameterized tests for the same assertion with different data. If different inputs lead to different behavior, write separate tests.

## Mockito Verification

Verify interactions with clear intent:

```java
@Test
@DisplayName("sends a confirmation email after successful payment")
void sendsConfirmationEmail() {
    // Given
    var order = anOrder().withStatus(PAID).build();
    var customer = aCustomer().withEmail("alice@example.com").build();
    given(paymentGateway.charge(any(), any())).willReturn(PaymentResult.success());

    // When
    orderService.process(order, customer);

    // Then
    verify(emailSender).send(
        eq("alice@example.com"),
        eq("Order Confirmed"),
        contains(order.getId())
    );
}

@Test
@DisplayName("does not send email when the order is still pending")
void noEmailForPendingOrder() {
    // Given
    var order = anOrder().withStatus(PENDING).build();
    var customer = aCustomer().build();

    // When
    orderService.process(order, customer);

    // Then
    verifyNoInteractions(emailSender);
}
```

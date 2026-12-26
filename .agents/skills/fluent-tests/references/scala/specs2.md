# Fluent Test Patterns — specs2

Idiomatic patterns for specs2 with fluent matchers, traits, and builders.

## Three-Act Structure with specs2

specs2's `should` blocks map naturally to the Given/When/Then structure:

```scala
class OrderServiceSpec extends SpecWithJUnit with Mockito {

  "OrderService" should {

    "apply a percentage discount before calculating the total" in new Ctx {
      // Given
      val order = anOrder()
        .withItems(anItem("Widget", price = 10.00, quantity = 3))
        .withDiscount(percent = 10)

      // When
      val result = orderService.calculateTotal(order)

      // Then
      result must beEqualTo(27.00)
    }

    "reject an order with no items" in new Ctx {
      // Given
      val order = anOrder().withNoItems()

      // When
      val result = orderService.submit(order)

      // Then
      result must beAFailureWith("Order must contain at least one item")
    }
  }
}
```

## Ctx Trait for Shared Setup

Extract common setup into a `Ctx` trait. Each test creates `new Ctx` for isolation:

```scala
trait Ctx extends Scope {
  val paymentGateway = mock[PaymentGateway]
  val emailSender = mock[EmailSender]
  val orderRepo = mock[OrderRepository]
  val orderService = new OrderService(orderRepo, paymentGateway, emailSender)

  val defaultCustomer = aCustomer()
    .withId("customer-1")
    .withEmail("alice@example.com")

  def givenOrderExists(order: Order): Unit =
    orderRepo.findById(any()) returns Future.successful(Some(order))

  def givenPaymentSucceeds(): Unit =
    paymentGateway.charge(any(), any())(any()) returns Future.successful(PaymentSuccess)

  def givenPaymentFails(reason: String): Unit =
    paymentGateway.charge(any(), any())(any()) returns Future.successful(PaymentFailure(reason))
}
```

Rules for `Ctx`:
- `given*` helpers use general matchers (`any()`) — they configure behavior, not verify it
- Each test can override only what it needs from the defaults
- Mocks are declared once, not per-test

## Builder Pattern in Scala

Use case class `copy` or a dedicated builder for fluent construction:

```scala
case class OrderBuilder(
  id: String = "order-1",
  customerId: String = "customer-1",
  items: Seq[OrderItem] = Seq(anItem()),
  status: OrderStatus = Pending,
  discount: Option[Discount] = None
) {
  def withId(id: String) = copy(id = id)
  def withCustomerId(id: String) = copy(customerId = id)
  def withItems(items: OrderItem*) = copy(items = items)
  def withNoItems() = copy(items = Seq.empty)
  def withStatus(status: OrderStatus) = copy(status = status)
  def withDiscount(percent: Double) = copy(discount = Some(Percentage(percent)))
  def build(): Order = Order(id, customerId, items, status, discount)
}

def anOrder() = OrderBuilder()
def anItem(
  name: String = "Widget",
  price: Double = 10.00,
  quantity: Int = 1
) = OrderItem(name, price, quantity)
```

Usage:

```scala
"charge the full amount when no discount is applied" in new Ctx {
  // Given
  val order = anOrder()
    .withItems(anItem("Widget", price = 25.00))
    .build()
  givenOrderExists(order)
  givenPaymentSucceeds()

  // When
  orderService.process(order, defaultCustomer)

  // Then
  there was one(paymentGateway).charge(beAmount(25.00), beCustomer(defaultCustomer))(any())
}
```

## Custom Matchers

specs2 matchers compose naturally. Build domain matchers from primitives:

```scala
def beASuccessfulResponse: Matcher[ServiceResponse] =
  (response: ServiceResponse) => (response.isSuccess, s"expected success but got ${response.error}")

def beAFailureWith(message: String): Matcher[ServiceResponse] =
  (response: ServiceResponse) => (
    !response.isSuccess && response.error.contains(message),
    s"expected failure with '$message' but got ${response.error}"
  )

def haveTotal(expected: Double): Matcher[Order] =
  (order: Order) => (
    math.abs(order.total - expected) < 0.01,
    s"expected order total $expected but was ${order.total}"
  )

def beAnActiveUser: Matcher[User] =
  (user: User) => (user.active, s"expected user '${user.name}' to be active")

def haveEmail(expected: String): Matcher[User] =
  (user: User) => (user.email == expected, s"expected email '$expected' but was '${user.email}'")
```

Combine matchers with `and`:

```scala
"create an active user with the given email" in new Ctx {
  // Given
  val request = aCreateUserRequest()
    .withName("Alice")
    .withEmail("alice@example.com")

  // When
  val user = userService.create(request)

  // Then
  user must beAnActiveUser and haveEmail("alice@example.com")
}
```

## Extension Methods via Implicit Class

Use implicit classes to add fluent assertion methods directly on domain types. This lets you write `user.mustBeActive()` instead of `user must beAnActiveUser`:

```scala
implicit class UserOps(user: User) {
  def mustBeActive(): Unit =
    user.active must beTrue.updateMessage(_ => s"expected user '${user.name}' to be active")

  def mustHaveEmail(expected: String): Unit =
    user.email must beEqualTo(expected).updateMessage(_ => s"expected email '$expected' but was '${user.email}'")

  def mustBeFullyOnboarded(): Unit = {
    mustBeActive()
    user.emailVerified must beTrue.updateMessage(_ => s"expected user '${user.name}' to have a verified email")
    user.lastLoginAt must beSome.updateMessage(_ => s"expected user '${user.name}' to have logged in at least once")
  }
}

implicit class OrderOps(order: Order) {
  def mustHaveTotal(expected: Double): Unit =
    order.total must beCloseTo(expected +/- 0.01)

  def mustBePaid(): Unit =
    order.status must beEqualTo(Paid).updateMessage(_ => s"expected order '${order.id}' to be paid but was ${order.status}")
}
```

Usage reads as plain English on the object itself:

```scala
"create a fully onboarded user after registration and verification" in new Ctx {
  // Given
  val request = aCreateUserRequest()
    .withName("Alice")
    .withEmail("alice@example.com")

  // When
  val user = userService.register(request)
  userService.verifyEmail(user.id, "valid-token")
  val verified = userService.findById(user.id).get

  // Then
  verified.mustBeFullyOnboarded()
  verified.mustHaveEmail("alice@example.com")
}

"charge the customer when the order is paid" in new Ctx {
  // Given
  val order = anOrder().withItems(anItem("Widget", price = 25.00)).build()
  givenPaymentSucceeds()

  // When
  orderService.process(order, defaultCustomer)

  // Then
  order.mustBePaid()
  order.mustHaveTotal(25.00)
}
```

Put implicit classes in a shared `TestOps` trait that `Ctx` extends, so they're available in every test without explicit imports.

## Mock Verification Conventions

Use custom matchers for positive verification to express domain intent, general matchers (`any()`) for negative:

```scala
def beRecipient(email: String): Matcher[String] =
  (actual: String) => (actual == email, s"expected recipient '$email' but was '$actual'")

def beSubject(expected: String): Matcher[String] =
  (actual: String) => (actual == expected, s"expected subject '$expected' but was '$actual'")

def beAmount(expected: Double): Matcher[Double] =
  (actual: Double) => (math.abs(actual - expected) < 0.01, s"expected amount $expected but was $actual")

def beCustomer(expected: Customer): Matcher[Customer] =
  (actual: Customer) => (actual.id == expected.id, s"expected customer '${expected.id}' but was '${actual.id}'")
```

```scala
"charge the customer and send a confirmation email" in new Ctx {
  // Given
  val order = anOrder().withStatus(Paid).withTotal(49.99).build()
  givenOrderExists(order)
  givenPaymentSucceeds()

  // When
  orderService.process(order, defaultCustomer)

  // Then — group multiple verifications with got { ... }
  got {
    one(paymentGateway).charge(beAmount(49.99), beCustomer(defaultCustomer))(any())
    one(emailSender).send(
      beRecipient(defaultCustomer.email),
      beSubject("Order Confirmed"),
      contain(order.id)
    )
  }
}

"not send any email when the order is still pending" in new Ctx {
  // Given
  val order = anOrder().withStatus(Pending).build()
  givenOrderExists(order)

  // When
  orderService.process(order, defaultCustomer)

  // Then — general: verify no call at all
  there was no(emailSender).send(any(), any(), any())
}
```

Use `got { ... }` whenever you need to verify multiple mock interactions in the same test. It groups them into a single verification block, making it clear these are all part of the same "Then". Avoid repeating `there was one(...)` on consecutive lines — `got` is more readable and verifies all interactions together.

## Naming Conventions

specs2 `should` blocks naturally form readable specifications:

```scala
"UserService" should {
  "create an active user with a generated UUID" in new Ctx { ... }
  "reject registration when the email is already taken" in new Ctx { ... }
  "deactivate a user and revoke all active sessions" in new Ctx { ... }
  "return None when the user ID does not exist" in new Ctx { ... }
}
```

Read the `should` block as a sentence: "UserService should create an active user with a generated UUID."

Avoid:
- `"test create user"` — describes the method, not the behavior
- `"should work correctly"` — vague, untestable
- `"handles null input"` — says what it handles, not what it does

## Table-Driven Tests with specs2

When the same behavior applies to multiple inputs, use `foreach`:

```scala
"reject invalid email formats" in new Ctx {
  val invalidEmails = Seq(
    "no-at-sign",
    "@missing-local",
    "spaces in@email.com",
    "double@@at.com",
  )

  foreach(invalidEmails) { email =>
    val request = aCreateUserRequest().withEmail(email)
    val result = userService.create(request)
    result must beAFailureWith("Invalid email format")
  }
}
```

Reserve `foreach` for the exact same assertion across different data. If different inputs lead to different outcomes, write separate tests.

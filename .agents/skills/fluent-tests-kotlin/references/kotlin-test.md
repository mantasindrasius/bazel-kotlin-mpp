# Fluent Test Patterns — Kotlin

Idiomatic patterns for `kotlin.test`, the test library that works in common code. Kotlin needs less
machinery than other languages here: default arguments replace builder classes, and extension functions
replace matcher classes.

The examples share one small domain:

```kotlin
enum class OrderStatus { PENDING, PAID, CONFIRMED }

data class Item(val name: String, val priceCents: Long, val quantity: Int)

data class Order(
    val id: String,
    val customerId: String,
    val items: List<Item>,
    val status: OrderStatus,
    val discountPercent: Int,
)

class InvalidOrder(message: String) : Exception(message)

interface OrderRepo {
    fun save(order: Order)
    fun findByCustomer(customerId: String): List<Order>
}

class OrderService(private val repo: OrderRepo) {
    fun total(order: Order): Long =
        order.items.sumOf { it.priceCents * it.quantity } * (100 - order.discountPercent) / 100

    fun submit(order: Order): Order {
        if (order.items.isEmpty()) throw InvalidOrder("an order needs at least one item")
        return order.copy(status = OrderStatus.CONFIRMED).also(repo::save)
    }
}
```

## Three-Act Structure

```kotlin
import kotlin.test.Test
import kotlin.test.assertEquals

class OrderTotalTest {
    private val service = OrderService(InMemoryOrderRepo())

    @Test
    fun `applies the percentage discount to the total`() {
        // Given
        val order = anOrder(items = listOf(anItem(priceCents = 1000, quantity = 3)), discountPercent = 10)

        // When
        val total = service.total(order)

        // Then
        assertEquals(2700, total)
    }
}
```

- `assertEquals` takes the **expected value first**.
- `kotlin.test` makes a new instance of the class for each test on JVM and JS, so a `private val` is fresh setup.
  Prefer it to `lateinit var` with `@BeforeTest`.
- An expression body hides the acts. Keep a block body, except for `runTest` (below).

## Test Names as a Specification

The backticked function name is the sentence; the class name is its subject. Use no `test` prefix and no
`should`.

| Instead of | Write |
| --- | --- |
| `testSubmit` | `` `confirms an order that has items` `` |
| `` `should work with empty order` `` | `` `rejects an order with no items` `` |
| `` `handles discount` `` | `` `applies the percentage discount to the total` `` |

- Use only letters, digits, spaces, commas and hyphens. The JVM forbids `. ; [ ] / < > : \` in names, even in
  backticks.
- One class per subject. `kotlin.test` has no counterpart to JUnit's `@Nested`, so split a class instead of nesting it.

## Builders: Functions with Default Arguments

A builder is a function named `aThing()` / `anThing()`. Every parameter has a default, and the bare call
returns a valid value. The call site then names only what the test is about.

```kotlin
fun anItem(name: String = "Widget", priceCents: Long = 1000, quantity: Int = 1) =
    Item(name, priceCents, quantity)

fun anOrder(
    id: String = "order-1",
    customerId: String = "customer-1",
    items: List<Item> = listOf(anItem()),
    status: OrderStatus = OrderStatus.PENDING,
    discountPercent: Int = 0,
) = Order(id, customerId, items, status, discountPercent)
```

- Always pass arguments by name: `anOrder(status = PAID)`, never `anOrder("x", "y")`.
- Do not write a class with `withX()` methods, unless Java tests use it too.
- Give a recurring variation its own name: `fun aPaidOrder(id: String = "order-1") = anOrder(id = id, status = PAID)`.
- Never put default arguments on the production class only to make tests shorter.
- For deeply nested data, a lambda with receiver (`anOrder { item("Widget") }`) can read better. Start with
  functions and change only when the call site is hard to read.

## Assertions as Extension Functions

An assertion that states intent is an extension function on the domain type. It returns the receiver, so
assertions chain.

```kotlin
import kotlin.test.assertEquals
import kotlin.test.assertTrue

fun Order.assertConfirmed() = apply {
    assertEquals(OrderStatus.CONFIRMED, status, "status of order $id")
}

fun Order.assertItems(vararg names: String) = apply {
    assertEquals(names.toList(), items.map { it.name }, "items of order $id")
}
```

```kotlin
import kotlin.test.Test

class OrderSubmissionTest {
    private val service = OrderService(InMemoryOrderRepo())

    @Test
    fun `confirms an order that has items`() {
        // Given
        val order = anOrder(items = listOf(anItem("Widget"), anItem("Gadget")))

        // When
        val submitted = service.submit(order)

        // Then
        submitted.assertConfirmed().assertItems("Widget", "Gadget")
    }
}
```

- Give every assertion in a helper a message. The stack trace may point at the helper, not at the test.
- For a whole value, one `assertEquals` on a `data class` is better than a chain: the failure prints both sides.
- `check()` and `require()` are production guards, not assertions: their failures do not show expected and actual.
- `assertTrue(a == b)` hides both values. Use `assertEquals`.

### Collections

Assert the exact content, not the size. `List` equality is structural:

```kotlin
import kotlin.test.Test
import kotlin.test.assertEquals

class OrderLookupTest {
    private val repo = InMemoryOrderRepo()

    @Test
    fun `finds only the orders of the given customer`() {
        // Given
        repo.save(anOrder(id = "order-1", customerId = "alice"))
        repo.save(anOrder(id = "order-2", customerId = "bob"))
        repo.save(anOrder(id = "order-3", customerId = "alice"))

        // When
        val found = repo.findByCustomer("alice")

        // Then
        assertEquals(listOf("order-1", "order-3"), found.map { it.id })
    }
}
```

- When order does not matter, compare `toSet()`, or sort both sides when duplicates matter.
- Arrays compare by identity. Use `assertContentEquals`.
- For a rule that holds for every element, put the loop in a helper (`fun List<Order>.assertAllConfirmed()`), never
  in the test body.

## Exceptions

`assertFailsWith` returns the exception. Wrap it in a domain helper, so that the test stays a sentence:

```kotlin
import kotlin.test.Test
import kotlin.test.assertContains
import kotlin.test.assertFailsWith

fun assertInvalidOrder(action: () -> Unit): InvalidOrder = assertFailsWith<InvalidOrder>(block = action)

fun InvalidOrder.assertMessageContains(fragment: String) = apply {
    assertContains(message.orEmpty(), fragment)
}

class OrderRejectionTest {
    private val service = OrderService(InMemoryOrderRepo())

    @Test
    fun `rejects an order with no items`() {
        // Given
        val order = anOrder(items = emptyList())

        // When / Then
        assertInvalidOrder { service.submit(order) }.assertMessageContains("at least one item")
    }
}
```

- Name the narrowest type. `assertFailsWith<Exception>` also passes on an unrelated failure.
- Put only the call under test in the lambda. Setup that throws there makes the test pass for the wrong reason.
- Never use `try` / `catch` in a test body.

## Sealed Results and Null

For code that returns a sealed type, `assertIs` checks the variant and smart-casts it. No `when` in the test:

```kotlin
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertIs

sealed interface Payment {
    data class Charged(val cents: Long) : Payment
    data class Declined(val reason: String) : Payment
}

fun charge(cents: Long, balance: Long): Payment =
    if (cents <= balance) Payment.Charged(cents) else Payment.Declined("insufficient funds")

fun Payment.assertDeclined(reason: String) {
    assertIs<Payment.Declined>(this)
    assertEquals(reason, this.reason)
}

class PaymentTest {
    @Test
    fun `declines a charge above the balance`() {
        // When
        val payment = charge(cents = 5000, balance = 1000)

        // Then
        payment.assertDeclined("insufficient funds")
    }
}
```

`assertNotNull` returns the value as non-null. Use it instead of `!!`, whose failure says nothing.

## In-Memory Fakes over Mocks

A fake implements the interface with real, simple behaviour. It also works in common tests, where JVM mocking
libraries such as MockK and Mockito do not run.

```kotlin
class InMemoryOrderRepo : OrderRepo {
    private val orders = mutableListOf<Order>()

    override fun save(order: Order) {
        orders += order
    }

    override fun findByCustomer(customerId: String) = orders.filter { it.customerId == customerId }
}
```

- For a fire-and-forget collaborator, use a recording fake with a readable list (`val sent = mutableListOf<Email>()`)
  and assert on the list.
- Pass time and randomness in, as a parameter or a `fun interface`, and give tests a fixed one.
- Do not make a production class `open` only for a test. Extract the interface.

## Several Cases, One Behaviour

`kotlin.test` has no parameterized tests. Each case is its own named test that calls one checking function, so a
failure names its case:

```kotlin
import kotlin.test.Test
import kotlin.test.assertFalse

fun isEmail(text: String): Boolean = Regex("[^@\\s]+@[^@\\s.]+(\\.[^@\\s.]+)+").matches(text)

class EmailValidationTest {
    @Test fun `rejects an address with no at sign`() = assertRejected("alice.example.com")
    @Test fun `rejects an address with no local part`() = assertRejected("@example.com")
    @Test fun `rejects an address with two at signs`() = assertRejected("alice@@example.com")

    private fun assertRejected(address: String) {
        // When
        val accepted = isEmail(address)

        // Then
        assertFalse(accepted, "'$address' was accepted")
    }
}
```

- Never loop over cases in a test body: the first failure hides the rest.
- A test in JVM sources that already runs on JUnit Jupiter may use `@ParameterizedTest`. See
  [`fluent-tests/references/java/jupiter.md`](../../fluent-tests/references/java/jupiter.md).
- When cases lead to different outcomes, they are different behaviours. Write separate tests.

## Coroutines: `runTest`, Never a Sleep

`runTest` from `kotlinx-coroutines-test` runs the body on virtual time: a `delay` in the code under test takes no
real time.

```kotlin
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.time.Duration.Companion.seconds
import kotlinx.coroutines.delay
import kotlinx.coroutines.test.runTest

suspend fun <T : Any> pollUntilPresent(attempts: Int, read: suspend () -> T?): T? {
    repeat(attempts - 1) {
        read()?.let { return it }
        delay(30.seconds)
    }
    return read()
}

class PollingTest {
    @Test
    fun `returns the value once it is present`() = runTest {
        // Given
        val job = SlowJob(result = "done", readyAfterReads = 2)

        // When
        val result = pollUntilPresent(attempts = 3) { job.read() }

        // Then
        assertEquals("done", result)
    }
}

class SlowJob(private val result: String, private var readyAfterReads: Int) {
    fun read(): String? = if (readyAfterReads-- > 0) null else result
}
```

- **Always return `runTest`**, as the expression body above does. On JS it is a promise: a test that drops it passes
  before its assertions run.
- `runBlocking` does not exist on JS, and `Thread.sleep` or a real `delay` makes a test slow and flaky.
- Virtual time covers only dispatchers that share the test's scheduler. Inject the dispatcher; a hard-coded
  `Dispatchers.IO` runs on real time.
- Start a collector that never ends in `backgroundScope`, so that `runTest` can finish. Use `runCurrent()` or
  `advanceUntilIdle()` to let started work run.

## Common or Platform Tests

| The behaviour | The test goes in |
| --- | --- |
| is the same on every platform | common sources, run on **every** target |
| is an `actual` with its own result | that platform's sources, one test per platform |
| needs a platform API (files, reflection, JUnit extensions) | that platform's sources |

- Test an `expect` declaration through its contract in common code. Test only the difference in platform code.
- Never branch on the platform in a common test. That is two tests.
- A green JVM run does not prove JS. Differences that show up in tests:
  - `27.0.toString()` is `"27"` on JS and `"27.0"` on JVM. Compare numbers, not their text.
  - Compare `Double`s with `assertEquals(expected, actual, absoluteTolerance = 0.001)`, on every platform.
  - Hash-based order is not a contract anywhere. Sort first, or compare sets.

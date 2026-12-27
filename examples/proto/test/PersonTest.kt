package example.proto

fun main() {
    val ada = person {
        name = "Ada"
        emails += listOf("ada@example.com", "ada@example.org")
        address = address { city = "London" }
    }

    val received = Person.parseFrom(ada.toByteArray())

    check(received == ada) { "expected $ada, got $received" }
    check(received.address.city == "London") { "city is ${received.address.city}" }
    check(received.copy { name = "Grace" }.name == "Grace")
}

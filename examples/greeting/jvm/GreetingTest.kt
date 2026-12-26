package example

fun main() {
    val actual = greeting()
    check(actual == "Hello from Kotlin/JVM") { "unexpected greeting: $actual" }
}

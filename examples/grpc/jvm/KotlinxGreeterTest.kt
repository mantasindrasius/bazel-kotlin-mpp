package example.grpc.kotlinx

import kotlinx.coroutines.runBlocking

fun main() {
    val greetings = runBlocking { greetings("Ada", "Grace") }

    check(greetings == listOf("Hello, Ada", "Hello, Ada", "Hello, Grace")) { "$greetings" }
}

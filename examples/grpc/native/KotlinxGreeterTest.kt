package example.grpc.kotlinx

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlinx.coroutines.runBlocking

class KotlinxGreeterTest {
    @Test
    fun `a client gets greetings from a server`() = runBlocking {
        val greetings = greetings("Ada", "Grace")

        assertEquals(listOf("Hello, Ada", "Hello, Ada", "Hello, Grace"), greetings)
    }
}

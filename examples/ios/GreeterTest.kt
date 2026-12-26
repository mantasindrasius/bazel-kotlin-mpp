package example.greeter

import kotlin.test.Test
import kotlin.test.assertEquals

class GreeterTest {
    @Test
    fun `greets from iOS`() {
        // When
        val greeting = greet("Kotlin")

        // Then
        assertEquals("Hello Kotlin from Kotlin/Native on iOS", greeting)
    }
}

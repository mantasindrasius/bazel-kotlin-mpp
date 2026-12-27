package example.embeddedjs

import kotlin.test.Test
import kotlin.test.assertEquals

class EmbeddedJsTest {
    @Test
    fun `runs the Kotlin code compiled to JavaScript`() {
        // When
        val greeting = greetFromJs("Kotlin")

        // Then
        assertEquals("Hello Kotlin from Kotlin/JS, run by Kotlin/Native on ios", greeting)
    }

    @Test
    fun `runs the same code compiled to machine code`() {
        // When
        val greeting = greeting("Kotlin", host = "iOS")

        // Then
        assertEquals("Hello Kotlin from Kotlin/Native, run by iOS", greeting)
    }
}

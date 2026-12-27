package example.webview

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNotNull
import kotlin.time.Duration.Companion.seconds
import kotlin.time.TimeSource

class WebPageTest {
    @Test
    fun `calls the page that asks the app before it answers`() {
        // Given
        val questions = mutableListOf<String>()
        val answer = { question: String -> "Kotlin/Native".also { questions += question } }

        // When
        lateinit var page: WebPage
        val greeting = await { done -> page = WebPage(answer) { it.greet("\"Kotlin\"", done) } }
        page.close()

        // Then
        assertEquals("Hello \"Kotlin\" from Kotlin/JS, shown by Kotlin/Native", greeting.getOrThrow())
        assertEquals(listOf("host"), questions)
    }
}

/** Handles events, which bring the messages, until [start] has called back. */
private fun <T : Any> await(start: ((T) -> Unit) -> Unit): T {
    var result: T? = null
    start { result = it }
    val started = TimeSource.Monotonic.markNow()
    while (result == null && started.elapsedNow() < 30.seconds) handleEvents()
    return assertNotNull(result, "no answer in time")
}

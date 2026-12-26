@file:OptIn(kotlinx.cinterop.ExperimentalForeignApi::class)

package example.words

import kotlin.test.Test
import kotlin.test.assertEquals

class WordsTest {
    @Test
    fun `counts a repeated word once whatever its case`() {
        // When
        val count = count_distinct_words("To be or not to be")

        // Then
        assertEquals(4, count)
    }

    @Test
    fun `links the C source chosen for the target OS`() {
        // When
        val separator = path_separator().toInt().toChar()

        // Then
        assertEquals('/', separator)
    }
}

@file:OptIn(kotlinx.cinterop.ExperimentalForeignApi::class)

package example.rust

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
}

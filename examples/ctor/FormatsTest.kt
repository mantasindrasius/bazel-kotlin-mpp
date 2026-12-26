package example.formats

import kotlin.test.Test
import kotlin.test.assertEquals

class FormatsTest {
    @Test
    fun `finds the formats that registered themselves before main`() {
        // When
        val formats = formats()

        // Then
        assertEquals(setOf("json", "text"), formats)
    }
}

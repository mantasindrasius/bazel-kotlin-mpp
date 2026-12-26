package example.system

import kotlin.test.Test
import kotlin.test.assertEquals

class SystemInfoTest {
    @Test
    fun `joins paths with a slash on Linux`() {
        // When
        val separator = pathSeparator()

        // Then
        assertEquals('/', separator)
    }
}

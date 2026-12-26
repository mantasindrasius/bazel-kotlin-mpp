@file:OptIn(kotlin.experimental.ExperimentalNativeApi::class)

package example.system

import kotlin.native.OsFamily
import kotlin.native.Platform
import kotlin.test.Test
import kotlin.test.assertEquals

class SystemInfoTest {
    @Test
    fun `separates paths as the target OS does`() {
        // When
        val separator = pathSeparator()

        // Then
        assertEquals(if (Platform.osFamily == OsFamily.WINDOWS) '\\' else '/', separator)
    }
}

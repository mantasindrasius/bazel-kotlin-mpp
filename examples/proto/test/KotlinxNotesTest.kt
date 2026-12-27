package example.note.kotlinx

import kotlin.test.Test
import kotlin.test.assertEquals

class KotlinxNotesTest {
    @Test
    fun `a note is the same after it was sent`() {
        val received = sent(note)

        assertEquals(note, received)
    }
}

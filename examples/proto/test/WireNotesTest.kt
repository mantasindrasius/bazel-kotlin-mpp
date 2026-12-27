package example.note.wire

import kotlin.test.Test
import kotlin.test.assertEquals

class WireNotesTest {
    @Test
    fun `a note is the same after it was sent`() {
        val received = sent(note)

        assertEquals(note, received)
    }
}

package example.note.wire

import com.squareup.wire.ofEpochSecond
import example.note.Author
import example.note.Note

val note = Note(
    text = "Žinutė",
    tags = listOf("bazel", "kotlin"),
    author = Author(name = "Ada"),
    written_at = ofEpochSecond(1_700_000_000, 5),
)

fun sent(note: Note): Note = Note.ADAPTER.decode(Note.ADAPTER.encode(note))

fun main() {
    val received = sent(note)

    check(received == note) { "sent $note, received $received" }
    println("received ${received.text} by ${received.author?.name}")
}

@file:OptIn(ExperimentalRpcApi::class)

package example.note.kotlinx

import com.google.protobuf.kotlin.Timestamp
import com.google.protobuf.kotlin.invoke
import example.note.Author
import example.note.Note
import example.note.invoke
import kotlinx.rpc.grpc.marshaller.grpcMarshallerOf
import kotlinx.rpc.internal.utils.ExperimentalRpcApi

val note = Note {
    text = "Žinutė"
    tags = listOf("bazel", "kotlin")
    author = Author { name = "Ada" }
    writtenAt = Timestamp { seconds = 1_700_000_000; nanos = 5 }
}

private val marshaller = grpcMarshallerOf<Note>()

fun sent(note: Note): Note = marshaller.decode(marshaller.encode(note))

fun main() {
    val received = sent(note)

    check(received == note) { "sent $note, received $received" }
}

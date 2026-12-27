package example.grpc

import io.grpc.Status
import io.grpc.StatusException
import io.grpc.netty.shaded.io.grpc.netty.NettyChannelBuilder
import kotlinx.coroutines.flow.flowOf
import kotlinx.coroutines.flow.toList
import kotlinx.coroutines.runBlocking

fun main() {
    val server = startGreeter()
    val channel = NettyChannelBuilder.forAddress("127.0.0.1", server.port).usePlaintext().build()
    val greeter = GreeterGrpcKt.GreeterCoroutineStub(channel)
    try {
        runBlocking {
            val reply = greeter.greet(greetRequest { name = "Ada" })
            check(reply.text == "Hello, Ada") { "$reply" }

            val replies = greeter.greetEach(flowOf(greetRequest { name = "Ada" }, greetRequest { name = "Grace" })).toList()
            check(replies.map { it.text } == listOf("Hello, Ada", "Hello, Grace")) { "$replies" }

            val failure = runCatching { greeter.greet(greetRequest { }) }.exceptionOrNull()
            check(failure is StatusException && failure.status.code == Status.Code.INVALID_ARGUMENT) { "$failure" }
        }
    } finally {
        channel.shutdownNow()
        server.shutdownNow()
    }
}

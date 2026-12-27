package example.grpc.wire

import com.squareup.wire.GrpcClient
import com.squareup.wire.GrpcException
import com.squareup.wire.GrpcStatus
import example.grpc.GreetRequest
import example.grpc.GrpcGreeterClient
import kotlinx.coroutines.runBlocking
import okhttp3.OkHttpClient
import okhttp3.Protocol

fun main() {
    // In a process of its own: its messages have the same class names as those of Wire.
    val server = ProcessBuilder("examples/grpc/greeter_server_main").redirectError(ProcessBuilder.Redirect.INHERIT).start()
    val port = server.inputStream.bufferedReader().readLine()
    val http = OkHttpClient.Builder().protocols(listOf(Protocol.H2_PRIOR_KNOWLEDGE)).build()
    val client = GrpcClient.Builder().client(http).baseUrl("http://127.0.0.1:$port").build()
    try {
        runBlocking {
            val greeting = greeting(client, "Ada")
            check(greeting == "Hello, Ada") { greeting }

            val (requests, replies) = GrpcGreeterClient(client).GreetEach().executeIn(this)
            requests.send(GreetRequest(name = "Ada"))
            check(replies.receive().text == "Hello, Ada")
            requests.send(GreetRequest(name = "Grace"))
            check(replies.receive().text == "Hello, Grace")
            requests.close()

            val failure = runCatching { greeting(client, "") }.exceptionOrNull()
            check(failure is GrpcException && failure.grpcStatus == GrpcStatus.INVALID_ARGUMENT) { "$failure" }
        }
    } finally {
        server.outputStream.close()
        http.dispatcher.executorService.shutdown()
        http.connectionPool.evictAll()
    }
}

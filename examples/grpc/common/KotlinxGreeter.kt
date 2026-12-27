package example.grpc.kotlinx

import example.grpc.GreetReply
import example.grpc.GreetRequest
import example.grpc.Greeter
import example.grpc.invoke
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.flowOf
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.flow.toList
import kotlinx.rpc.grpc.client.GrpcClient
import kotlinx.rpc.grpc.server.GrpcServer
import kotlinx.rpc.registerService
import kotlinx.rpc.withService

class GreeterService : Greeter {
    override suspend fun greet(message: GreetRequest): GreetReply = GreetReply { text = "Hello, ${message.name}" }

    override fun greetEach(message: Flow<GreetRequest>): Flow<GreetReply> = message.map { greet(it) }
}

/** Starts a server on a free port, and returns the greetings that a client gets from it over the network. */
suspend fun greetings(vararg names: String): List<String> {
    val server = GrpcServer(0) { services { registerService<Greeter> { GreeterService() } } }.start()
    val client = GrpcClient("127.0.0.1", server.port) { credentials = plaintext() }
    try {
        val greeter = client.withService<Greeter>()
        val one = greeter.greet(GreetRequest { name = names.first() }).text
        val requests = flowOf(*names).map { GreetRequest { name = it } }
        return listOf(one) + greeter.greetEach(requests).map { it.text }.toList()
    } finally {
        client.shutdownNow()
        client.awaitTermination()
        server.shutdownNow()
        server.awaitTermination()
    }
}

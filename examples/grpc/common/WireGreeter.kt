package example.grpc.wire

import com.squareup.wire.GrpcClient
import example.grpc.GreetRequest
import example.grpc.GrpcGreeterClient

/** The greeting for [name] from the server that [client] calls. */
suspend fun greeting(client: GrpcClient, name: String): String {
    val greeter = GrpcGreeterClient(client)
    return greeter.Greet().execute(GreetRequest(name = name)).text
}

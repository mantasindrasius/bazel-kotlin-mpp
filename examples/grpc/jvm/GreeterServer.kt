package example.grpc

import io.grpc.Server
import io.grpc.netty.shaded.io.grpc.netty.NettyServerBuilder
import io.grpc.Status
import io.grpc.StatusException
import java.net.InetSocketAddress
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.map

class GreeterService : GreeterGrpcKt.GreeterCoroutineImplBase() {
    override suspend fun greet(request: GreetRequest): GreetReply {
        if (request.name.isEmpty()) throw StatusException(Status.INVALID_ARGUMENT.withDescription("no name"))
        return greetReply { text = "Hello, ${request.name}" }
    }

    override fun greetEach(requests: Flow<GreetRequest>): Flow<GreetReply> = requests.map { greet(it) }
}

/** Serves on a free port of this machine only. */
fun startGreeter(): Server =
    NettyServerBuilder.forAddress(InetSocketAddress("127.0.0.1", 0)).addService(GreeterService()).build().start()

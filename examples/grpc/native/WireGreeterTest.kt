package example.grpc.wire

import com.squareup.wire.GrpcCall
import com.squareup.wire.GrpcClient
import com.squareup.wire.GrpcClientStreamingCall
import com.squareup.wire.GrpcMethod
import com.squareup.wire.GrpcServerStreamingCall
import com.squareup.wire.GrpcStreamingCall
import example.grpc.GreetReply
import example.grpc.GreetRequest
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlinx.coroutines.runBlocking
import okio.ByteString
import okio.Timeout

class WireGreeterTest {
    @Test
    fun `common code greets through the client it is given`() = runBlocking {
        val client = InMemoryClient { path, request ->
            assertEquals("/example.grpc.Greeter/Greet", path)
            val name = GreetRequest.ADAPTER.decode(request).name
            GreetReply.ADAPTER.encodeByteString(GreetReply(text = "Hello, $name"))
        }

        val greeting = greeting(client, "Ada")

        assertEquals("Hello, Ada", greeting)
    }
}

/** Wire has no network client on Native. This one gives the encoded request to [server]. */
private class InMemoryClient(private val server: (path: String, request: ByteString) -> ByteString) : GrpcClient() {
    override fun <S : Any, R : Any> newCall(method: GrpcMethod<S, R>): GrpcCall<S, R> = InMemoryCall(method, server)

    override fun <S : Any, R : Any> newStreamingCall(method: GrpcMethod<S, R>): GrpcStreamingCall<S, R> = noStreams()

    override fun <S : Any, R : Any> newClientStreamingCall(method: GrpcMethod<S, R>): GrpcClientStreamingCall<S, R> =
        noStreams()

    override fun <S : Any, R : Any> newServerStreamingCall(method: GrpcMethod<S, R>): GrpcServerStreamingCall<S, R> =
        noStreams()

    private fun noStreams(): Nothing = throw UnsupportedOperationException("no streams in memory")
}

private class InMemoryCall<S : Any, R : Any>(
    override val method: GrpcMethod<S, R>,
    private val server: (path: String, request: ByteString) -> ByteString,
) : GrpcCall<S, R> {
    private var executed = false
    override val timeout: Timeout = Timeout.NONE
    override var requestMetadata: Map<String, String> = emptyMap()
    override val responseMetadata: Map<String, String>? = null

    override suspend fun execute(request: S): R = executeBlocking(request)

    override fun executeBlocking(request: S): R {
        executed = true
        return method.responseAdapter.decode(server(method.path, method.requestAdapter.encodeByteString(request)))
    }

    override fun enqueue(request: S, callback: GrpcCall.Callback<S, R>) =
        callback.onSuccess(this, executeBlocking(request))

    override fun cancel() = Unit

    override fun isCanceled(): Boolean = false

    override fun isExecuted(): Boolean = executed

    override fun clone(): GrpcCall<S, R> = InMemoryCall(method, server)
}

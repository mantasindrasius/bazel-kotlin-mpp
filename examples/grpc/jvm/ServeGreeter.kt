package example.grpc

/** Serves until its standard input closes. Prints the port first. */
fun main() {
    val server = startGreeter()
    println(server.port)
    while (System.`in`.read() != -1) Unit
    server.shutdownNow()
}

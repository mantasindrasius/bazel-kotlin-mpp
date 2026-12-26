package example.greeter

fun main(args: Array<String>) {
    val os = args.single()
    val actual = greet("JVM")
    check(actual == "Hello JVM from Kotlin/Native on $os") { "unexpected greeting: $actual" }
    println("PASSED: $actual")
}

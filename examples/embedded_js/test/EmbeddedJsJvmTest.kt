package example.embeddedjs

fun main(args: Array<String>) {
    val os = args.single()
    val actual = greetFromJs("JVM")
    check(actual == "Hello JVM from Kotlin/JS, run by Kotlin/Native on $os") { "unexpected greeting: $actual" }

    // The same common code, without JavaScript.
    val direct = greeting("JVM", host = "the JVM")
    check(direct == "Hello JVM from Kotlin/JVM, run by the JVM") { "unexpected greeting: $direct" }
    println("PASSED: $actual")
}

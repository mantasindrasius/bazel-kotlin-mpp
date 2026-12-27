package example.srcjar

fun main() {
    val painted = colors.map(::paint)

    check(painted == listOf("red on JVM", "green on JVM")) { "$painted" }
}

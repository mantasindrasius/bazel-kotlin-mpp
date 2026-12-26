package example

expect fun platformName(): String

fun greeting(): String = "Hello from Kotlin/${platformName()}"

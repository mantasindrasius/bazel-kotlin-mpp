package example.system

expect fun osName(): String

expect fun pathSeparator(): Char

fun describe(): String = "${osName()} separates paths with '${pathSeparator()}'"

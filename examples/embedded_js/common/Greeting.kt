package example.embeddedjs

/** What this code was compiled with. */
expect fun compiler(): String

/** The same code for every platform. [host] is what runs it. */
fun greeting(name: String, host: String): String = "Hello $name from ${compiler()}, run by $host"

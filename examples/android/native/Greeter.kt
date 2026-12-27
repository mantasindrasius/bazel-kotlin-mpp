package example.greeter

@OptIn(kotlin.experimental.ExperimentalNativeApi::class)
actual fun greet(name: String): String = "Hello $name from Kotlin/Native on ${Platform.osFamily.name.lowercase()}"

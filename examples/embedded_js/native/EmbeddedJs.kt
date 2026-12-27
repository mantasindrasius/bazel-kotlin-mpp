@file:OptIn(kotlin.experimental.ExperimentalNativeApi::class)

package example.embeddedjs

actual fun greetFromJs(name: String): String {
    val context = JsContext()
    try {
        context.load(GREETING_SCRIPT)
        val host = "Kotlin/Native on ${Platform.osFamily.name.lowercase()}"
        return context.call("greeting_js.example.embeddedjs.greet", name, host)
    } finally {
        context.close()
    }
}

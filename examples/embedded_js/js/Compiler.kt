@file:OptIn(kotlin.js.ExperimentalJsExport::class)

package example.embeddedjs

actual fun compiler(): String = "Kotlin/JS"

/** What Kotlin/Native calls: only exported functions keep their names in the JavaScript. */
@JsExport
fun greet(name: String, host: String): String = greeting(name, host)

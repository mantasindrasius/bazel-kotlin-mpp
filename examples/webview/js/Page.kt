@file:OptIn(kotlin.js.ExperimentalJsExport::class)

package example.webview

import kotlin.js.Promise

/** The app. A message to it returns a promise of the reply. */
private fun askApp(question: String): Promise<String> =
    js("window.webkit.messageHandlers.app.postMessage(question)").unsafeCast<Promise<String>>()

/** What the app calls. It asks the app something before it answers. */
@JsExport
fun greet(name: String): Promise<String> = askApp("host").then { host -> "Hello $name from Kotlin/JS, shown by $host" }

package example.embeddedjs

actual fun greetFromJs(name: String): String = NativeCode.greetFromJs(name)

/** The Kotlin/Native side, which holds the JavaScript engine and the script. */
internal object NativeCode {
    init {
        System.loadLibrary("embedded_js")
    }

    external fun greetFromJs(name: String): String
}

package example.embeddedjs

import platform.JavaScriptCore.JSContext

/** A JavaScript context of JavaScriptCore, which is part of iOS. */
internal class JsContext {
    private val context = JSContext()

    fun load(script: String) {
        context.evaluateScript(script)
        throwOnError()
    }

    fun call(function: String, vararg arguments: String): String {
        val result = context.evaluateScript(function)?.callWithArguments(arguments.toList())
        throwOnError()
        return checkNotNull(result?.toString_()) { "$function returned nothing" }
    }

    fun close() = Unit

    private fun throwOnError() {
        context.exception?.let { error("JavaScript failed: $it") }
    }
}

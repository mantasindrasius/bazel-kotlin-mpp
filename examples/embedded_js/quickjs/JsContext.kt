@file:OptIn(kotlinx.cinterop.ExperimentalForeignApi::class)

package example.embeddedjs

import example.quickjs.js_call
import example.quickjs.js_close
import example.quickjs.js_error
import example.quickjs.js_free_string
import example.quickjs.js_load
import example.quickjs.js_open
import kotlinx.cinterop.memScoped
import kotlinx.cinterop.toCStringArray
import kotlinx.cinterop.toKString

/** A JavaScript context of QuickJS, for systems without an engine that native code can use, such as Android. */
internal class JsContext {
    private val context = checkNotNull(js_open()) { "QuickJS did not start" }

    fun load(script: String) {
        check(js_load(context, script)) { failure() }
    }

    fun call(function: String, vararg arguments: String): String = memScoped {
        val result = js_call(context, function, arguments.size, arguments.toList().toCStringArray(this))
        checkNotNull(result) { failure() }.toKString().also { js_free_string(context, result) }
    }

    fun close() = js_close(context)

    private fun failure() = "JavaScript failed: ${js_error(context)?.toKString()}"
}

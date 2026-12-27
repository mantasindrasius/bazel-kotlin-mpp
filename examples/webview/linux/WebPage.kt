@file:OptIn(kotlinx.cinterop.ExperimentalForeignApi::class)

package example.webview

import example.webkitgtk.web_page_call
import example.webkitgtk.web_page_close
import example.webkitgtk.web_page_error
import example.webkitgtk.web_page_handle_events
import example.webkitgtk.web_page_open
import example.webkitgtk.web_question_reply
import kotlinx.cinterop.StableRef
import kotlinx.cinterop.asStableRef
import kotlinx.cinterop.staticCFunction
import kotlinx.cinterop.toKString
import platform.posix.usleep

/**
 * A page in the web view of GTK, with the Kotlin/JS code in it. The page runs in a process of its own, so every call is
 * a message, and its result comes later, from [handleEvents]. Use it on one thread only.
 *
 * [answer] replies to the questions of the page.
 */
class WebPage(private val answer: (question: String) -> String, private val onReady: (WebPage) -> Unit) {
    private val self = StableRef.create(this)

    private val page = web_page_open(
        PAGE_SCRIPT,
        ready = staticCFunction { data -> data!!.asStableRef<WebPage>().get().run { onReady(this) } },
        asks = staticCFunction { data, text, question ->
            web_question_reply(question, data!!.asStableRef<WebPage>().get().answer(text!!.toKString()))
        },
        data = self.asCPointer(),
    ) ?: run {
        self.dispose()
        error("No web view: ${web_page_error()?.toKString()}")
    }

    /** Calls the function `greet` of the page. */
    fun greet(name: String, onResult: (Result<String>) -> Unit) {
        web_page_call(
            page,
            // The name is an argument, not a part of the script, so it needs no escaping.
            body = "return await page_js.example.webview.greet(name)",
            parameter = "name",
            argument = name,
            result = staticCFunction { data, result, error ->
                val callback = data!!.asStableRef<(Result<String>) -> Unit>()
                callback.get()(
                    if (result != null) Result.success(result.toKString())
                    else Result.failure(IllegalStateException("The page failed: ${error?.toKString()}")),
                )
                callback.dispose()
            },
            data = StableRef.create(onResult).asCPointer(),
        )
    }

    /** Call it after the last result has come. */
    fun close() {
        web_page_close(page)
        self.dispose()
    }
}

/** Handles the events that bring the messages, for a moment. An app with windows runs the main loop of GTK instead. */
fun handleEvents() {
    web_page_handle_events()
    usleep(10_000u)
}

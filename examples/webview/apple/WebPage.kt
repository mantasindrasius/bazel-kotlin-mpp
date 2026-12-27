@file:OptIn(kotlinx.cinterop.ExperimentalForeignApi::class)

package example.webview

import platform.CoreGraphics.CGRectMake
import platform.Foundation.NSDate
import platform.Foundation.NSDefaultRunLoopMode
import platform.Foundation.NSError
import platform.Foundation.NSRunLoop
import platform.Foundation.dateWithTimeIntervalSinceNow
import platform.Foundation.runMode
import platform.WebKit.WKContentWorld
import platform.WebKit.WKNavigation
import platform.WebKit.WKNavigationDelegateProtocol
import platform.WebKit.WKScriptMessage
import platform.WebKit.WKScriptMessageHandlerWithReplyProtocol
import platform.WebKit.WKUserContentController
import platform.WebKit.WKUserScript
import platform.WebKit.WKUserScriptInjectionTime
import platform.WebKit.WKWebView
import platform.WebKit.WKWebViewConfiguration
import platform.darwin.NSObject

/**
 * A page in the web view of the system, with the Kotlin/JS code in it. The page runs in a process of its own, so every
 * call is a message, and its result comes later, on the main thread. Use it on the main thread only.
 *
 * [answer] replies to the questions of the page.
 */
class WebPage(answer: (question: String) -> String, private val onReady: (WebPage) -> Unit) {
    // The web view does not keep its delegate alive.
    private val bridge = Bridge(answer) { onReady(this) }

    /** Add it to a window to show the page. It works without one too. */
    val view: WKWebView

    init {
        val configuration = WKWebViewConfiguration()
        configuration.userContentController.apply {
            addScriptMessageHandlerWithReply(bridge, contentWorld = WKContentWorld.pageWorld, name = "app")
            addUserScript(
                WKUserScript(
                    source = PAGE_SCRIPT,
                    injectionTime = WKUserScriptInjectionTime.WKUserScriptInjectionTimeAtDocumentEnd,
                    forMainFrameOnly = true,
                ),
            )
        }
        view = WKWebView(frame = CGRectMake(0.0, 0.0, 320.0, 240.0), configuration = configuration)
        view.navigationDelegate = bridge
        view.loadHTMLString("<!DOCTYPE html><title>Kotlin</title>", baseURL = null)
    }

    fun close() = view.configuration.userContentController.removeAllScriptMessageHandlers()

    /** Calls the function `greet` of the page. */
    fun greet(name: String, onResult: (Result<String>) -> Unit) {
        view.callAsyncJavaScript(
            // The name is an argument, not a part of the script, so it needs no escaping.
            functionBody = "return await page_js.example.webview.greet(name)",
            arguments = mapOf<Any?, Any?>("name" to name),
            inFrame = null,
            inContentWorld = WKContentWorld.pageWorld,
        ) { result: Any?, error: NSError? ->
            onResult(
                if (error == null) Result.success(result as String)
                else Result.failure(IllegalStateException("The page failed: $error")),
            )
        }
    }
}

/** Handles the events that bring the messages, for a moment. An app has a main loop that does this. */
fun handleEvents() {
    NSRunLoop.currentRunLoop.runMode(NSDefaultRunLoopMode, beforeDate = NSDate.dateWithTimeIntervalSinceNow(0.1))
}

private class Bridge(private val answer: (String) -> String, private val onLoaded: () -> Unit) :
    NSObject(), WKScriptMessageHandlerWithReplyProtocol, WKNavigationDelegateProtocol {

    override fun userContentController(
        userContentController: WKUserContentController,
        didReceiveScriptMessage: WKScriptMessage,
        replyHandler: (Any?, String?) -> Unit,
    ) = replyHandler(answer(didReceiveScriptMessage.body as String), null)

    override fun webView(webView: WKWebView, didFinishNavigation: WKNavigation?) = onLoaded()
}

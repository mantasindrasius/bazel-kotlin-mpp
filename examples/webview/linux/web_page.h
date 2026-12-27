#ifndef EXAMPLES_WEBVIEW_LINUX_WEB_PAGE_H_
#define EXAMPLES_WEBVIEW_LINUX_WEB_PAGE_H_

/* The little of WebKitGTK that this example needs. The library is loaded when the first page opens, so building needs
 * no GTK. Use everything on one thread, and call web_page_handle_events() on it: that is what runs the callbacks. */

typedef struct web_page web_page;
typedef struct web_question web_question;

typedef void (*web_page_ready)(void *data);
/* The page waits for web_question_reply(), which must be called before this returns. */
typedef void (*web_page_asks)(void *data, const char *text, web_question *question);
/* One of result and error is NULL. */
typedef void (*web_page_result)(void *data, const char *result, const char *error);

/* Opens an empty page that runs the script. NULL when it fails: web_page_error() then has the reason. */
web_page *web_page_open(const char *script, web_page_ready ready, web_page_asks asks, void *data);
void web_page_close(web_page *page);
const char *web_page_error(void);

void web_question_reply(web_question *question, const char *text);

/* Runs the body of an async function in the page. It has one parameter, a string. */
void web_page_call(web_page *page, const char *body, const char *parameter, const char *argument,
                   web_page_result result, void *data);

/* Handles the events that are waiting. */
void web_page_handle_events(void);

#endif

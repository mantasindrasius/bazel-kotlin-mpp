#include "examples/webview/linux/web_page.h"

#include <dlfcn.h>
#include <stddef.h>
#include <stdlib.h>

/* The functions of GTK, GLib and WebKitGTK that are used, with every object as a void *. */
#define FUNCTIONS(F)                                                                                               \
  F(int, gtk_init_check, (int *, char ***))                                                                        \
  F(void, gtk_widget_destroy, (void *))                                                                            \
  F(int, g_main_context_iteration, (void *, int))                                                                  \
  F(void *, g_object_ref_sink, (void *))                                                                           \
  F(void, g_object_unref, (void *))                                                                                \
  F(unsigned long, g_signal_connect_data, (void *, const char *, void (*)(void), void *, void *, int))             \
  F(void *, g_variant_new_parsed, (const char *, ...))                                                             \
  F(void, g_error_free, (g_error *))                                                                               \
  F(void, g_free, (void *))                                                                                        \
  F(void *, jsc_value_get_context, (void *))                                                                       \
  F(void *, jsc_value_new_string, (void *, const char *))                                                          \
  F(char *, jsc_value_to_string, (void *))                                                                         \
  F(void, webkit_script_message_reply_return_value, (void *, void *))                                              \
  F(void *, webkit_user_content_manager_new, (void))                                                               \
  F(void, webkit_user_content_manager_add_script, (void *, void *))                                                \
  F(int, webkit_user_content_manager_register_script_message_handler_with_reply, (void *, const char *, const char *)) \
  F(void *, webkit_user_script_new, (const char *, int, int, const char *const *, const char *const *))            \
  F(void, webkit_user_script_unref, (void *))                                                                      \
  F(void *, webkit_web_view_new_with_user_content_manager, (void *))                                               \
  F(void, webkit_web_view_load_html, (void *, const char *, const char *))                                         \
  F(void, webkit_web_view_call_async_javascript_function,                                                          \
    (void *, const char *, ptrdiff_t, void *, const char *, const char *, void *, async_ready, void *))            \
  F(void *, webkit_web_view_call_async_javascript_function_finish, (void *, void *, g_error **))

typedef struct {
  unsigned domain;
  int code;
  char *message;
} g_error;
typedef void (*async_ready)(void *source, void *result, void *data);

#define DECLARE(type, name, parameters) static type(*name) parameters;
FUNCTIONS(DECLARE)

enum { TOP_FRAME = 1, AT_DOCUMENT_END = 1, LOAD_FINISHED = 3 };

struct web_page {
  void *view;
  web_page_ready ready;
  web_page_asks asks;
  void *data;
};

struct web_question {
  void *context;
  void *reply;
};

typedef struct {
  web_page_result result;
  void *data;
} call;

static const char *error;

const char *web_page_error(void) { return error; }

static int load_webkit(void) {
  static int loaded;
  if (loaded) return 1;
  void *library = dlopen("libwebkit2gtk-4.1.so.0", RTLD_NOW | RTLD_LOCAL);
  if (!library) {
    error = dlerror();
    return 0;
  }
  /* This finds the functions of GTK and GLib too, which WebKitGTK depends on. */
#define LOAD(type, name, parameters)                    \
  if (!(*(void **)&name = dlsym(library, #name))) {     \
    error = dlerror();                                  \
    return 0;                                           \
  }
  FUNCTIONS(LOAD)
  if (!gtk_init_check(NULL, NULL)) {
    error = "GTK did not start: is there a display?";
    return 0;
  }
  return loaded = 1;
}

static void on_load_changed(void *view, int event, web_page *page) {
  (void)view;
  if (event == LOAD_FINISHED) page->ready(page->data);
}

static int on_message(void *manager, void *message, void *reply, web_page *page) {
  (void)manager;
  web_question question = {jsc_value_get_context(message), reply};
  char *text = jsc_value_to_string(message);
  page->asks(page->data, text, &question);
  g_free(text);
  return 1;
}

void web_question_reply(web_question *question, const char *text) {
  void *value = jsc_value_new_string(question->context, text);
  webkit_script_message_reply_return_value(question->reply, value);
  g_object_unref(value);
}

static void connect(void *object, const char *signal, void (*handler)(void), web_page *page) {
  g_signal_connect_data(object, signal, handler, page, NULL, 0);
}

web_page *web_page_open(const char *script, web_page_ready ready, web_page_asks asks, void *data) {
  if (!load_webkit()) return NULL;
  web_page *page = calloc(1, sizeof(*page));
  if (!page) {
    error = "out of memory";
    return NULL;
  }
  page->ready = ready;
  page->asks = asks;
  page->data = data;

  void *manager = webkit_user_content_manager_new();
  connect(manager, "script-message-with-reply-received::app", (void (*)(void))on_message, page);
  webkit_user_content_manager_register_script_message_handler_with_reply(manager, "app", NULL);
  void *user_script = webkit_user_script_new(script, TOP_FRAME, AT_DOCUMENT_END, NULL, NULL);
  webkit_user_content_manager_add_script(manager, user_script);
  webkit_user_script_unref(user_script);

  page->view = g_object_ref_sink(webkit_web_view_new_with_user_content_manager(manager));
  g_object_unref(manager);
  connect(page->view, "load-changed", (void (*)(void))on_load_changed, page);
  webkit_web_view_load_html(page->view, "<!DOCTYPE html><title>Kotlin</title>", NULL);
  return page;
}

void web_page_close(web_page *page) {
  gtk_widget_destroy(page->view);
  g_object_unref(page->view);
  free(page);
}

static void on_called(void *view, void *async_result, void *data) {
  call *finished = data;
  g_error *failure = NULL;
  void *value = webkit_web_view_call_async_javascript_function_finish(view, async_result, &failure);
  if (value) {
    char *text = jsc_value_to_string(value);
    finished->result(finished->data, text, NULL);
    g_free(text);
    g_object_unref(value);
  } else {
    finished->result(finished->data, NULL, failure->message);
    g_error_free(failure);
  }
  free(finished);
}

void web_page_call(web_page *page, const char *body, const char *parameter, const char *argument,
                   web_page_result result, void *data) {
  call *started = malloc(sizeof(*started));
  if (!started) {
    result(data, NULL, "out of memory");
    return;
  }
  started->result = result;
  started->data = data;
  void *arguments = g_variant_new_parsed("{%s: <%s>}", parameter, argument);
  webkit_web_view_call_async_javascript_function(page->view, body, -1, arguments, NULL, NULL, NULL, on_called, started);
}

void web_page_handle_events(void) {
  while (g_main_context_iteration(NULL, 0)) {
  }
}

#include "examples/embedded_js/quickjs/engine.h"

#include <stdlib.h>
#include <string.h>

#include "quickjs.h"

struct js_context {
  JSRuntime *runtime;
  JSContext *context;
  const char *error;
};

static void clear_error(js_context *js) {
  if (js->error) JS_FreeCString(js->context, js->error);
  js->error = NULL;
}

static void keep_error(js_context *js) {
  JSValue exception = JS_GetException(js->context);
  js->error = JS_ToCString(js->context, exception);
  JS_FreeValue(js->context, exception);
}

js_context *js_open(void) {
  js_context *js = calloc(1, sizeof(*js));
  if (!js) return NULL;
  js->runtime = JS_NewRuntime();
  if (js->runtime) js->context = JS_NewContext(js->runtime);
  if (!js->context) {
    js_close(js);
    return NULL;
  }
  return js;
}

void js_close(js_context *js) {
  if (js->context) {
    clear_error(js);
    JS_FreeContext(js->context);
  }
  if (js->runtime) JS_FreeRuntime(js->runtime);
  free(js);
}

static JSValue evaluate(js_context *js, const char *script) {
  clear_error(js);
  return JS_Eval(js->context, script, strlen(script), "<embedded>", JS_EVAL_TYPE_GLOBAL);
}

bool js_load(js_context *js, const char *script) {
  JSValue result = evaluate(js, script);
  bool ok = !JS_IsException(result);
  if (!ok) keep_error(js);
  JS_FreeValue(js->context, result);
  return ok;
}

const char *js_call(js_context *js, const char *function, int count, char **arguments) {
  const char *string = NULL;
  JSValue result = JS_EXCEPTION;
  JSValue callee = evaluate(js, function);
  JSValue *values = calloc(count ? count : 1, sizeof(*values));
  if (!values) {
    JS_ThrowOutOfMemory(js->context);
  } else if (!JS_IsException(callee)) {
    for (int i = 0; i < count; i++) values[i] = JS_NewString(js->context, arguments[i]);
    result = JS_Call(js->context, callee, JS_UNDEFINED, count, values);
    for (int i = 0; i < count; i++) JS_FreeValue(js->context, values[i]);
  }
  if (!JS_IsException(result)) string = JS_ToCString(js->context, result);
  if (!string) keep_error(js);
  free(values);
  JS_FreeValue(js->context, result);
  JS_FreeValue(js->context, callee);
  return string;
}

void js_free_string(js_context *js, const char *string) { JS_FreeCString(js->context, string); }

const char *js_error(js_context *js) { return js->error; }

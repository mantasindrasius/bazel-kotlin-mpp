#ifndef EXAMPLES_EMBEDDED_JS_QUICKJS_ENGINE_H_
#define EXAMPLES_EMBEDDED_JS_QUICKJS_ENGINE_H_

/* The little of QuickJS that this example needs. Its own header has macros and inline functions, which are awkward to
 * call from Kotlin. Use a context only on the thread that opened it. */

#include <stdbool.h>

typedef struct js_context js_context;

/* NULL when out of memory. */
js_context *js_open(void);
void js_close(js_context *js);

/* Runs a script. When it returns false, js_error() has the reason. */
bool js_load(js_context *js, const char *script);

/* Calls a function, given as an expression, with strings. Returns its result as a string to free with
 * js_free_string(), or NULL when it threw: js_error() then has the reason. */
const char *js_call(js_context *js, const char *function, int count, char **arguments);
void js_free_string(js_context *js, const char *string);

/* The last error. Valid until the next call. */
const char *js_error(js_context *js);

#endif

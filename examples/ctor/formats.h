#ifndef EXAMPLES_CTOR_FORMATS_H_
#define EXAMPLES_CTOR_FORMATS_H_

/* The file formats that registered themselves before main(). */

#ifdef __cplusplus
extern "C" {
#endif

int format_count(void);

/* The name of a format, from 0 to format_count() - 1, in no particular order. */
const char *format_name(int index);

#ifdef __cplusplus
}
#endif

#endif

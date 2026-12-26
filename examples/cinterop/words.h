#ifndef EXAMPLES_CINTEROP_WORDS_H_
#define EXAMPLES_CINTEROP_WORDS_H_

#ifdef __cplusplus
extern "C" {
#endif

/* The number of different words in a text, ignoring case. */
int count_distinct_words(const char *text);

/* The separator between directories on the OS this library was built for. */
char path_separator(void);

#ifdef __cplusplus
}
#endif

#endif

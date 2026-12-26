#include "examples/cinterop/lowercase.h"

#include <ctype.h>

char lowercase(char c) { return (char)tolower((unsigned char)c); }

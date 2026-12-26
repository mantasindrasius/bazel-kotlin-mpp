#ifndef EXAMPLES_CTOR_REGISTRY_H_
#define EXAMPLES_CTOR_REGISTRY_H_

// Registers a format when it is constructed. Declare a global one for each format.
struct Format {
  explicit Format(const char *name);
};

#endif

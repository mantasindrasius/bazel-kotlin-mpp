#include "examples/ctor/formats.h"

#include <vector>

#include "examples/ctor/registry.h"

// Constructors of different files run in no fixed order, so the first one to need the list creates it.
static std::vector<const char *> &formats() {
  static std::vector<const char *> list;
  return list;
}

Format::Format(const char *name) { formats().push_back(name); }

int format_count(void) { return static_cast<int>(formats().size()); }

const char *format_name(int index) { return formats().at(index); }

static const Format text("text");

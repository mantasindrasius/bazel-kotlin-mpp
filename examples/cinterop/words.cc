#include "examples/cinterop/words.h"

#include <set>
#include <sstream>
#include <string>

#include "examples/cinterop/lowercase.h"

int count_distinct_words(const char *text) {
  std::istringstream words(text);
  std::set<std::string> distinct;
  for (std::string word; words >> word;) {
    for (char &c : word) c = lowercase(c);
    distinct.insert(word);
  }
  return static_cast<int>(distinct.size());
}

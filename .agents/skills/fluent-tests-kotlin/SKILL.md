---
name: fluent-tests-kotlin
description: "How to write readable Kotlin tests for multiplatform code: three acts in a kotlin.test @Test, backticked names that read as sentences, builders as functions with default arguments, assertion extension functions, exception and sealed-result helpers, in-memory fakes, named cases instead of loops, runTest instead of sleeps, and which tests belong in common or platform sources. Use whenever you write, rewrite or review a Kotlin test."
---

# Fluent tests in Kotlin

A reader who has never seen the code should learn from a test's name and its last block what the code promises.

Before you write a test, read [references/kotlin-test.md](references/kotlin-test.md): the patterns, with examples
that compile for JVM and JS. `AGENTS.md` § _Kotlin tests_ says what this repository can run today.

After you write one, check that:

1. the name states a behaviour and its condition;
2. setup, action and checks are separate blocks, with one action;
3. the body has no `if`, loop, `try` / `catch` or sleep;
4. the setup names only the values that the test is about;
5. a failure message says what was expected and what happened.

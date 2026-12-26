---
name: fluent-tests-kotlin
description: "The Kotlin reference of the fluent test style, for multiplatform code: three acts in a kotlin.test @Test, backticked names that read as sentences, builders as functions with default arguments, assertion extension functions, exception and sealed-result helpers, in-memory fakes, named cases instead of loops, runTest instead of sleeps, and which tests belong in common or platform sources. Use with the fluent-tests skill whenever you write, rewrite, score or migrate a Kotlin test."
---

# Fluent tests in Kotlin

The installed [`fluent-tests`](../fluent-tests/SKILL.md) skill is the language-neutral _how_; it has no
Kotlin reference. This skill is that reference. Load both before writing the first Kotlin test.

| Read | For |
| --- | --- |
| [references/kotlin-test.md](references/kotlin-test.md) | the patterns, with examples that compile for JVM and JS |
| [`.agents/profile/tooling.md`](../../profile/tooling.md) § _Kotlin tests under Bazel_ | what this repository can run today, and where a test lives |
| [`testing/references/fluent-style.md`](../testing/references/fluent-style.md) | the contract: when the style applies and the 10-check score |

This skill belongs to this repository; no pack or `aicm` install updates it. Repository rules go into the
profile, not into the reference.

# bazel-kotlin-mpp

Bazel rules for Kotlin Multiplatform (`rules_kotlin_mpp`), written in Starlark with Bzlmod. `README.md` says what is
implemented.

## Layout

- `kotlin_mpp/` — the public API: `defs.bzl` (rules) and `extensions.bzl` (the module extension).
- `kotlin_mpp/private/` — the rule implementations, providers and compiler wrappers.
- `examples/` — example targets that also serve as the tests.
- `.agents/skills/` — agent skills; `.claude/skills` links here.

## Checks

CI (`.github/workflows/ci.yml`) runs these on every pull request that is not a draft. Run them before you push:

- `bazel run //:buildifier.check` — `bazel run //:buildifier` fixes formatting.
- `bazel build //...`
- `bazel test //...`

After a change to `MODULE.bazel` or a module extension, run `bazel mod deps` and commit `MODULE.bazel.lock`. CI fails
when it is out of date.

## Kotlin tests

Use the `fluent-tests-kotlin` skill. The rules have no test support yet, so not all of it applies:

- `kotlin.test`, JUnit and `kotlinx-coroutines-test` are not wired in. A test is a `kt_mpp_library` with
  `testonly = True` and `platforms = ["jvm"]`, run by a `java_test` with `use_testrunner = False`
  (`examples/greeting/BUILD.bazel`).
- Until that changes, a test file is a `main()` that throws on failure. Keep one behaviour per target, and assert with
  `check(actual == expected) { "…$actual" }`.
- No test runs on JS. Check a change that affects JS by running the linked example with `node` (`README.md`).

## Worktrees

Remove a git worktree with `tools/worktrees/remove.sh <worktree>`: it also deletes that worktree's Bazel output base,
which `git worktree remove` leaves behind.

# Commands

Bazel rules for Kotlin Multiplatform, written in Starlark. Everything runs through Bazel.

## Install dependencies

None beyond Bazelisk as `bazel`. The first build downloads the Kotlin compiler and the Java toolchain.

## Build a package

`bazel build //<package>/...`, e.g. `bazel build //examples/greeting/...` (everything: `bazel build //...`).

## Run one test file

A test is a Bazel target: `bazel test //<package>:<target>`, e.g. `bazel test //examples/greeting:greeting_test`.

## Test tiers

One tier: the example targets, which exercise the rules end to end. `bazel test //...`.

There are no Starlark unit or analysis tests yet.

## Type check

None separate. `bazel build --nobuild //...` checks that the Starlark loads and analyses;
`bazel build //...` also compiles the Kotlin.

## Lint changed files

Lint covers every Bazel file, not only the changed ones, and takes a second: `bazel run //:buildifier.check`.
Fix formatting, and the warnings that can be fixed automatically, with `bazel run //:buildifier`.

There is no Kotlin linter.

## Run a command in one package

`bazel run //<package>:<target>`, e.g. `bazel run //examples/greeting:app_jvm`.

## Agents shape check

None — the repository has no shape check.

## PR readiness checks

CI (`.github/workflows/ci.yml`, the check **Lint and test**) runs these on Linux on every pull request that is not a
draft; run them locally before pushing. All must pass:

- `bazel run //:buildifier.check`
- `bazel build //...`
- `bazel test //...`

CI fails when `MODULE.bazel.lock` is out of date. After a change to `MODULE.bazel` or a module extension, run
`bazel mod deps` and commit the lock file.

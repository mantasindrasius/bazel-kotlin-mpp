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

None — no linter or formatter is set up.

## Run a command in one package

`bazel run //<package>:<target>`, e.g. `bazel run //examples/greeting:app_jvm`.

## Agents shape check

None — the repository has no shape check.

## PR readiness checks

There is no CI. Run locally; both must pass:

- `bazel build //...`
- `bazel test //...`

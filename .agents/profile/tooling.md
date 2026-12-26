# Tooling

## Code analysis

None — skip the step that would run it, and say so in the report.

## Restructure

None — restructure by hand.

## Stack epic

None — a stack is tracked by its registered `gh stack` and the PRs' changesets.

## CI build tracing

CI is one GitHub Actions workflow, `.github/workflows/ci.yml`, with one job, **Lint and test**. Find the failing run
with `gh pr checks <N>`, read it with `gh run view <run-id> --log-failed`, and reproduce it locally with the same
command. A job that fails within seconds and has no log did not start: `gh run view <run-id>` shows the reason.

## Implementation offload

None by default — implement in session. The `cursor-subagent` skill applies only when the user asks for it with
one of its tags.

## Remote workspaces

None by default — work locally. TODO(bazel-kotlin-mpp): no Coder workspace is chosen for the `coder-remote` skill.

## Coder deployment

TODO(bazel-kotlin-mpp): not set.

## Plan sources

None.

## Tech stack

`README.md`: the Kotlin and Bazel versions. Starlark rules, Bzlmod only.

## Test style

The `fluent-tests` skill for the principles, and its Kotlin reference, the `fluent-tests-kotlin` skill
(`.agents/skills/fluent-tests-kotlin/SKILL.md`). There is no Starlark reference.

## Kotlin tests under Bazel

Where a Kotlin test lives and how it runs today.

- The rules have no test support yet, and `kotlin.test`, JUnit and `kotlinx-coroutines-test` are not wired in. A
  test is a `kt_mpp_library` with `testonly = True` and `platforms = ["jvm"]`, run by a `java_test` with
  `use_testrunner = False` (`examples/greeting/BUILD.bazel`).
- Until that changes, a test file is a `main()` that throws on failure. Keep the three acts and one behaviour per
  target, name the target for the behaviour, and use `check(actual == expected) { "…$actual" }` for the
  assertion: the exception to the reference's rule against `check`.
- No test runs on JS. Say so in the report when a change affects JS; check it by running the linked example with
  `node` (`README.md`).

## Rust case tables

None — no Rust here.

## Rust tests under Bazel

None — no Rust here.

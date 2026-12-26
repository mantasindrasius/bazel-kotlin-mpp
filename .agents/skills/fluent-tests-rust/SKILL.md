---
name: fluent-tests-rust
description: "The Rust reference of the fluent test style for this Bazel-only repository: three acts in a #[test], names that read as sentences, builders with owned self, assertion extension traits, Result and error helpers, in-memory fakes, named cases instead of loops over a case table, async tests without sleeps, and where Rust tests live under Bazel. Use with the fluent-tests skill whenever you write, rewrite, score or migrate a Rust test."
---

# Fluent tests in Rust

The installed [`fluent-tests`](../fluent-tests/SKILL.md) skill is the language-neutral _how_; it has
no Rust reference. This skill is that reference. Load both before writing the first Rust test.

| Read | For |
| --- | --- |
| [references/std-test.md](references/std-test.md) | the patterns: three acts, behaviour names, builders, assertion traits, collections, errors and panics, fakes over mocks, parameterised cases, fixtures, async, keeping tests fast |
| [references/test-names.md](references/test-names.md) | names of tests and of test files: no workflow, phase or PR in a name; which markers stay |
| [`.agents/profile/tooling.md`](../../profile/tooling.md) § _Rust case tables_ | the repository's rule for a behaviour checked over a table of cases |
| [`.agents/profile/tooling.md`](../../profile/tooling.md) § _Rust tests under Bazel_ | where a unit test, a boundary test and its helpers live, and how each runs |
| [`testing/references/fluent-style.md`](../testing/references/fluent-style.md) | the repository's contract: when the style applies, the 10-check score, and how Wrap and refactor PRs migrate the suites they touch |

## Where it comes from

`references/` is vendored from the `tddy-coder` repository
([`.agents/vendored-skills.lock.json`](../../vendored-skills.lock.json) has the repository, commit and
file hashes). The local edits replace cargo commands with the Bazel ones, since no cargo command is a
check here (`AGENTS.md`), and say that `rstest` is not a dependency yet; each edit ends with a
`(Local edit — …)` pointer and is listed in
[`.agents/profile/local-edits.md`](../../profile/local-edits.md). This `SKILL.md` belongs to this
repository.

Repository rules never go into the vendored files or into `fluent-tests`: they go into the profile or
into `testing/references/fluent-style.md`.

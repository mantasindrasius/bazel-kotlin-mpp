# Layout

## Briefing file

`AGENTS.md` at the root (`CLAUDE.md` imports it).

## Docs areas

TODO(bazel-kotlin-mpp): not decided. There is no `docs/` directory yet.

## Package docs

None yet. `README.md` covers the whole repository.

## Deferred-work records

TODO(bazel-kotlin-mpp): not decided.

## Package groups

- `kotlin_mpp/` — the public API: `defs.bzl` (rules) and `extensions.bzl` (the module extension).
- `kotlin_mpp/platforms/` — the Kotlin/Native target platforms, and conditions for `select()`.
- `kotlin_mpp/toolchains/` — the Kotlin/Native toolchain type and its registered toolchains.
- `kotlin_mpp/private/` — the rule implementations, providers and compiler wrappers. `native/targets.bzl` holds the
  Kotlin/Native archives and targets; update it together with the Kotlin version.
- `examples/` — example targets that also serve as the tests.

## Sibling repos

None recorded.

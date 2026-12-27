# Changeset: compiler plugins, and kotlinx-rpc messages

**Date**: 2026-12-27
**Status**: 🚧 In Progress
**Type**: Feature
**Behaviour**: adds
**Complexity**: 5 — compiler plugins on every platform, a pre-release dependency
**Streak**: `#proto-workers` · n6 · stack `a`

## Workflow

- [wf 1] ✅ 2026-12-27 `/plan-red` Plan — changeset, initial discovery · this file; PRD: none, `README.md` is the user documentation
- [wf 2] ✅ 2026-12-27 `/plan-red` Red — acceptance tests, committed · `plugins` and `generator = "kotlinx_rpc"` do not exist
- [wf 3] ⬜ `/green` Green — implement until every red test passes ·
- [wf 4] ⬜ `/pr-wrap` Wrap — validate, clean up, verification, docs ·
  - [ ] Verification executed — result recorded
  - [ ] `README.md` — document what this PR adds
  - [ ] Lint, build and tests pass

## Initial Discovery

[2026-12-27-proto-workers-n6-initial-discovery.md](./2026-12-27-proto-workers-n6-initial-discovery.md).

## Prerequisites

None. The repository has no deferred-work records.

## Concurrent PRs

Checked 2026-12-27: no other PR is open. Both stacks change `kotlin_mpp/private/library.bzl`; the one that lands second is rebased.

## Summary

Support Kotlin compiler plugins in the compile rules, and add kotlinx-rpc as a second generator of messages for common code.

## Technical Changes

**State A:** The rules cannot pass a compiler plugin. Wire is the only generator.

**State B:** `kt_mpp_library(plugins = [...])` on every platform, and `kt_mpp_proto_library(generator = "kotlinx_rpc")` with build 0.11.0-grpc-191, made for Kotlin 2.5.0.

**Risk:** A pre-release with no promise of stability, from JetBrains' own repository.

## Verification

**Method:** V1, fail→pass
**Command:** `bazel test //examples/proto:kotlinx_rpc_jvm_test //examples/proto:kotlinx_rpc_native_test`
**Before:** fails: the rule or attribute does not exist
**After:** A message made in common code survives a round trip on JVM and Native. A JS or Windows target fails with a clear message.

## Inherited Dependencies — do not implement here

- n3 (stack a) owns `kt_mpp_proto_library` and multiplatform dependencies. Use it from the base branch.

**Greenable independently?** no — blocked by n3 (stack a).

## Stack Context

**Streak**: `#proto-workers` — node **n6 (stack a)** of 8 · [#24](https://github.com/mantasindrasius/bazel-kotlin-mpp/pull/24)
**Stack**: `a` — n1 · n3 · n4 · **n6** · n7 · n8 (position 4 of 6)
**Branch**: `pr-6-proto-workers` · **Base**: `pr-4-proto-workers`
**Successor**: `pr-7-proto-workers`
**Epic**: none — this repository has no epic tool
**Kind**: Feature · behaviour-adds
**Workflow**: preset `feature`

### Owned API surface

- `plugins` and the rule that declares one
- `generator = "kotlinx_rpc"`

### Green wave

**Wave:** 3 of 4 — waits on n3 (stack a): `kt_mpp_proto_library` and multiplatform dependencies
**Concurrent with:** n7 (stack a)
**Blocks:** n8 (stack a) (compiler plugins and kotlinx-rpc messages)

    stack a: n1 → n3, n4      n3 → n6, n7      n6 → n8          stack b: n2 → n5

### Greenable independently?

**no** — waits on n3 (stack a): `kt_mpp_proto_library` and multiplatform dependencies.

### Trunk-merge safety

Existing targets build and behave as before when this PR merges alone. There is no local or production data.

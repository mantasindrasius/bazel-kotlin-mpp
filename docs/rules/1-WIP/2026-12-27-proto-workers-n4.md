# Changeset: gRPC clients and servers

**Date**: 2026-12-27
**Status**: 🚧 In Progress
**Type**: Feature
**Behaviour**: adds
**Complexity**: 4 — a contract between two generators, network in tests
**Streak**: `#proto-workers` · n4 · stack `a`

## Workflow

- [wf 1] ✅ 2026-12-27 `/plan-red` Plan — changeset, initial discovery · this file; PRD: none, `README.md` is the user documentation
- [wf 2] ✅ 2026-12-27 `/plan-red` Red — acceptance tests, committed · `kt_jvm_grpc_library` does not exist
- [wf 3] ⬜ `/green` Green — implement until every red test passes ·
- [wf 4] ⬜ `/pr-wrap` Wrap — validate, clean up, verification, docs ·
  - [ ] Verification executed — result recorded
  - [ ] `README.md` — document what this PR adds
  - [ ] Lint, build and tests pass

## Initial Discovery

[2026-12-27-proto-workers-n4-initial-discovery.md](./2026-12-27-proto-workers-n4-initial-discovery.md).

## Prerequisites

None. The repository has no deferred-work records.

## Concurrent PRs

Checked 2026-12-27: no other PR is open. Both stacks change `kotlin_mpp/private/library.bzl`; the one that lands second is rebased.

## Summary

Add `kt_jvm_grpc_library`: coroutine clients and servers on the JVM, as in `grpc-kotlin`.

## Technical Changes

**State A:** No gRPC rule.

**State B:** `kt_jvm_grpc_library(srcs = [<proto_library>], deps = [<kt_jvm_proto_library>])`.

**Risk:** The versions of grpc-java, grpc-kotlin and protobuf must fit each other.

## Verification

**Method:** V1, fail→pass
**Command:** `bazel test //examples/grpc:jvm_test`
**Before:** fails: the rule or attribute does not exist
**After:** A client calls a server in the same process, for a unary and a streaming method.

## Inherited Dependencies — do not implement here

- n1 (stack a) owns its JVM messages and `.srcjar` sources. Use it from the base branch.

**Greenable independently?** no — blocked by n1 (stack a).

## Stack Context

**Streak**: `#proto-workers` — node **n4 (stack a)** of 8 · [#21](https://github.com/mantasindrasius/bazel-kotlin-mpp/pull/21)
**Stack**: `a` — n1 · n3 · **n4** · n6 · n7 · n8 (position 3 of 6)
**Branch**: `pr-4-proto-workers` · **Base**: `pr-3-proto-workers`
**Successor**: `pr-6-proto-workers`
**Epic**: none — this repository has no epic tool
**Kind**: Feature · behaviour-adds
**Workflow**: preset `feature`

### Owned API surface

- `kt_jvm_grpc_library`

### Green wave

**Wave:** 2 of 4 — waits on n1 (stack a): its JVM messages and `.srcjar` sources
**Concurrent with:** n3 (stack a), n5 (stack b)
**Blocks:** nothing

    stack a: n1 → n3, n4      n3 → n6, n7      n6 → n8          stack b: n2 → n5

### Greenable independently?

**no** — waits on n1 (stack a): its JVM messages and `.srcjar` sources.

### Trunk-merge safety

Existing targets build and behave as before when this PR merges alone. There is no local or production data.

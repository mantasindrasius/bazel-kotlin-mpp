# Changeset: gRPC clients in common code with Wire

**Date**: 2026-12-27
**Status**: 🚧 In Progress
**Type**: Feature
**Behaviour**: adds
**Complexity**: 3 — one rule, integration tests
**Streak**: `#proto-workers` · n7 · stack `a`

## Workflow

- [wf 1] ✅ 2026-12-27 `/plan-red` Plan — changeset, initial discovery · this file; PRD: none, `README.md` is the user documentation
- [wf 2] ⬜ `/plan-red` Red — acceptance tests, committed ·
- [wf 3] ⬜ `/green` Green — implement until every red test passes ·
- [wf 4] ⬜ `/pr-wrap` Wrap — validate, clean up, verification, docs ·
  - [ ] Verification executed — result recorded
  - [ ] `README.md` — document what this PR adds
  - [ ] Lint, build and tests pass

## Initial Discovery

[2026-12-27-proto-workers-n7-initial-discovery.md](./2026-12-27-proto-workers-n7-initial-discovery.md).

## Prerequisites

None. The repository has no deferred-work records.

## Concurrent PRs

Checked 2026-12-27: no other PR is open. Both stacks change `kotlin_mpp/private/library.bzl`; the one that lands second is rebased.

## Summary

Generate Wire gRPC clients for common code. The JVM has a network client; on JS and Native the user supplies one.

## Technical Changes

**State A:** `kt_mpp_proto_library` generates messages only.

**State B:** It also generates service clients when asked to.

**Risk:** Wire has no network client outside the JVM. The README must say so plainly.

## Verification

**Method:** V1, fail→pass
**Command:** `bazel test //examples/grpc:wire_jvm_test //examples/grpc:wire_native_test`
**Before:** fails: the rule or attribute does not exist
**After:** The JVM client calls a real server. The Native client runs against a `GrpcClient` in memory.

## Inherited Dependencies — do not implement here

- n3 (stack a) owns Wire messages in common code. Use it from the base branch.

**Greenable independently?** no — blocked by n3 (stack a).

## Stack Context

**Streak**: `#proto-workers` — node **n7 (stack a)** of 8 · #pending
**Stack**: `a` — n1 · n3 · n4 · n6 · **n7** · n8 (position 5 of 6)
**Branch**: `pr-7-proto-workers` · **Base**: `pr-6-proto-workers`
**Successor**: `pr-8-proto-workers`
**Epic**: none — this repository has no epic tool
**Kind**: Feature · behaviour-adds
**Workflow**: preset `feature`

### Owned API surface

- the gRPC option of `kt_mpp_proto_library` for Wire

### Green wave

**Wave:** 3 of 4 — waits on n3 (stack a): Wire messages in common code
**Concurrent with:** n6 (stack a)
**Blocks:** nothing

    stack a: n1 → n3, n4      n3 → n6, n7      n6 → n8          stack b: n2 → n5

### Greenable independently?

**no** — waits on n3 (stack a): Wire messages in common code.

### Trunk-merge safety

Existing targets build and behave as before when this PR merges alone. There is no local or production data.

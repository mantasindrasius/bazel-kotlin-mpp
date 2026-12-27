# Changeset: gRPC in common code with kotlinx-rpc

**Date**: 2026-12-27
**Status**: 🚧 In Progress
**Type**: Feature
**Behaviour**: adds
**Complexity**: 5 — native network code, a pre-release dependency, linking on Apple
**Streak**: `#proto-workers` · n8 · stack `a`

## Workflow

- [wf 1] ✅ 2026-12-27 `/plan-red` Plan — changeset, initial discovery · this file; PRD: none, `README.md` is the user documentation
- [wf 2] ⬜ `/plan-red` Red — acceptance tests, committed ·
- [wf 3] ⬜ `/green` Green — implement until every red test passes ·
- [wf 4] ⬜ `/pr-wrap` Wrap — validate, clean up, verification, docs ·
  - [ ] Verification executed — result recorded
  - [ ] `README.md` — document what this PR adds
  - [ ] Lint, build and tests pass

## Initial Discovery

[2026-12-27-proto-workers-n8-initial-discovery.md](./2026-12-27-proto-workers-n8-initial-discovery.md).

## Prerequisites

None. The repository has no deferred-work records.

## Concurrent PRs

Checked 2026-12-27: no other PR is open. Both stacks change `kotlin_mpp/private/library.bzl`; the one that lands second is rebased.

## Summary

Generate kotlinx-rpc gRPC clients and servers for common code, with real calls on JVM and Native.

## Technical Changes

**State A:** kotlinx-rpc generates messages only.

**State B:** It also generates services, for the platforms that the build is published for.

**Risk:** iOS may need Swift libraries at link time. If it does, iOS is left out and the README says so.

## Verification

**Method:** V1, fail→pass
**Command:** `bazel test //examples/grpc:kotlinx_rpc_jvm_test //examples/grpc:kotlinx_rpc_native_test`
**Before:** fails: the rule or attribute does not exist
**After:** A client in common code calls a real server on the JVM and on Linux.

## Inherited Dependencies — do not implement here

- n6 (stack a) owns compiler plugins and kotlinx-rpc messages. Use it from the base branch.

**Greenable independently?** no — blocked by n6 (stack a).

## Stack Context

**Streak**: `#proto-workers` — node **n8 (stack a)** of 8 · #pending
**Stack**: `a` — n1 · n3 · n4 · n6 · n7 · **n8** (position 6 of 6)
**Branch**: `pr-8-proto-workers` · **Base**: `pr-7-proto-workers`
**Successor**: none — top of stack a
**Epic**: none — this repository has no epic tool
**Kind**: Feature · behaviour-adds
**Workflow**: preset `feature`

### Owned API surface

- the gRPC option of `kt_mpp_proto_library` for kotlinx-rpc

### Green wave

**Wave:** 4 of 4 — waits on n6 (stack a): compiler plugins and kotlinx-rpc messages
**Concurrent with:** none
**Blocks:** nothing

    stack a: n1 → n3, n4      n3 → n6, n7      n6 → n8          stack b: n2 → n5

### Greenable independently?

**no** — waits on n6 (stack a): compiler plugins and kotlinx-rpc messages.

### Trunk-merge safety

Existing targets build and behave as before when this PR merges alone. There is no local or production data.

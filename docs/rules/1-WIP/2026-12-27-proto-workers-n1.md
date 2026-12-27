# Changeset: compile srcjars and add kt_jvm_proto_library

**Date**: 2026-12-27
**Status**: 🚧 In Progress
**Type**: Feature
**Behaviour**: adds
**Complexity**: 3 — one package, integration tests, a protoc seam
**Streak**: `#proto-workers` · n1 · stack `a`

## Workflow

- [wf 1] ✅ 2026-12-27 `/plan-red` Plan — changeset, initial discovery · this file; PRD: none, `README.md` is the user documentation
- [wf 2] ✅ 2026-12-27 `/plan-red` Red — acceptance tests, committed · `srcjar_test` fails: the rule rejects `.srcjar`; `kt_jvm_proto_test` fails: `proto.bzl` does not exist
- [wf 3] ⬜ `/green` Green — implement until every red test passes ·
- [wf 4] ⬜ `/pr-wrap` Wrap — validate, clean up, verification, docs ·
  - [ ] Verification executed — result recorded
  - [ ] `README.md` — document what this PR adds
  - [ ] Lint, build and tests pass

## Initial Discovery

[2026-12-27-proto-workers-n1-initial-discovery.md](./2026-12-27-proto-workers-n1-initial-discovery.md).

## Prerequisites

None. The repository has no deferred-work records.

## Concurrent PRs

Checked 2026-12-27: no other PR is open. Both stacks change `kotlin_mpp/private/library.bzl`; the one that lands second is rebased.

## Summary

Accept `.srcjar` files as sources of `kt_mpp_library`, and add `kt_jvm_proto_library`: Kotlin builders for protobuf messages on the JVM, as `grpc-kotlin` offers to users of `rules_kotlin`.

## Technical Changes

**State A:** Every `*_srcs` attribute takes `.kt` files only. There is no protobuf rule.

**State B:** `*_srcs` also take `.srcjar`. `//kotlin_mpp:proto.bzl` has `kt_jvm_proto_library(deps = [<proto_library>])`; the target exports the Java messages.

**Risk:** `defs.bzl` must not load protobuf, so that users without protos do not build protoc.

## Verification

**Method:** V1, fail→pass
**Command:** `bazel test //examples/proto:kt_jvm_proto_test //examples/srcjar:srcjar_test`
**Before:** fails: the rule or attribute does not exist
**After:** Both tests pass: a message built with the Kotlin builder survives a round trip through bytes, and a class from a `.srcjar` is callable.

## Stack Context

**Streak**: `#proto-workers` — node **n1 (stack a)** of 8 · [#17](https://github.com/mantasindrasius/bazel-kotlin-mpp/pull/17)
**Stack**: `a` — **n1** · n3 · n4 · n6 · n7 · n8 (position 1 of 6)
**Branch**: `pr-1-proto-workers` · **Base**: `master`
**Successor**: `pr-3-proto-workers`
**Epic**: none — this repository has no epic tool
**Kind**: Feature · behaviour-adds
**Workflow**: preset `feature`

### Owned API surface

- `.srcjar` in `common_srcs`, `jvm_srcs`, `js_srcs`, `native_srcs`
- `//kotlin_mpp:proto.bzl`: `kt_jvm_proto_library`
- `exports` for the JVM

### Green wave

**Wave:** 1 of 4 — startable now
**Concurrent with:** n2 (stack b)
**Blocks:** n3 (stack a) (compiles generated `.srcjar` sources), n4 (stack a) (its JVM messages and `.srcjar` sources)

    stack a: n1 → n3, n4      n3 → n6, n7      n6 → n8          stack b: n2 → n5

### Greenable independently?

**yes** — it owns everything its tests drive.

### Trunk-merge safety

Existing targets build and behave as before when this PR merges alone. There is no local or production data.

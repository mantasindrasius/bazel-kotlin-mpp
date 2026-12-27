# Changeset: protobuf messages in common code with Wire

**Date**: 2026-12-27
**Status**: 🚧 In Progress
**Type**: Feature
**Behaviour**: adds
**Complexity**: 5 — new rule, published multiplatform libraries, three platforms
**Streak**: `#proto-workers` · n3 · stack `a`

## Workflow

- [wf 1] ✅ 2026-12-27 `/plan-red` Plan — changeset, initial discovery · this file; PRD: none, `README.md` is the user documentation
- [wf 2] ✅ 2026-12-27 `/plan-red` Red — acceptance tests, committed · `kt_mpp_proto_library` does not exist
- [wf 3] ⬜ `/green` Green — implement until every red test passes ·
- [wf 4] ⬜ `/pr-wrap` Wrap — validate, clean up, verification, docs ·
  - [ ] Verification executed — result recorded
  - [ ] `README.md` — document what this PR adds
  - [ ] Lint, build and tests pass

## Initial Discovery

[2026-12-27-proto-workers-n3-initial-discovery.md](./2026-12-27-proto-workers-n3-initial-discovery.md).

## Prerequisites

None. The repository has no deferred-work records.

## Concurrent PRs

Checked 2026-12-27: no other PR is open. Both stacks change `kotlin_mpp/private/library.bzl`; the one that lands second is rebased.

## Summary

Add `kt_mpp_proto_library`, which generates messages with Square Wire 7.2.2 for common code on JVM, JS and Native, and let `kt_mpp_library` use published multiplatform libraries.

## Technical Changes

**State A:** Published klibs can be imported for Native only. No generated message works in common code.

**State B:** `kt_mpp_proto_library(generator = "wire")`. The module extension imports a published library for JVM, JS and Native under one label.

**Risk:** Wire has no Android native or Linux arm32 artifacts; the error must say so.

## Verification

**Method:** V1, fail→pass
**Command:** `bazel test //examples/proto:wire_jvm_test //examples/proto:wire_native_test`
**Before:** fails: the rule or attribute does not exist
**After:** A message made in common code survives a round trip on JVM and Native. The JS example does the same in Node.

## Inherited Dependencies — do not implement here

- n1 (stack a) owns compiles generated `.srcjar` sources. Use it from the base branch.

**Greenable independently?** no — blocked by n1 (stack a).

## Stack Context

**Streak**: `#proto-workers` — node **n3 (stack a)** of 8 · [#19](https://github.com/mantasindrasius/bazel-kotlin-mpp/pull/19)
**Stack**: `a` — n1 · **n3** · n4 · n6 · n7 · n8 (position 2 of 6)
**Branch**: `pr-3-proto-workers` · **Base**: `pr-1-proto-workers`
**Successor**: `pr-4-proto-workers`
**Epic**: none — this repository has no epic tool
**Kind**: Feature · behaviour-adds
**Workflow**: preset `feature`

### Owned API surface

- `kt_mpp_proto_library` and its `generator` attribute
- the import of published multiplatform libraries

### Green wave

**Wave:** 2 of 4 — waits on n1 (stack a): compiles generated `.srcjar` sources
**Concurrent with:** n4 (stack a), n5 (stack b)
**Blocks:** n6 (stack a) (`kt_mpp_proto_library` and multiplatform dependencies), n7 (stack a) (Wire messages in common code)

    stack a: n1 → n3, n4      n3 → n6, n7      n6 → n8          stack b: n2 → n5

### Greenable independently?

**no** — waits on n1 (stack a): compiles generated `.srcjar` sources.

### Trunk-merge safety

Existing targets build and behave as before when this PR merges alone. There is no local or production data.

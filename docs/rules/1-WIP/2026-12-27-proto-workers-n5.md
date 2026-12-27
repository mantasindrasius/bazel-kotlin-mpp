# Changeset: compile libraries on persistent workers

**Date**: 2026-12-27
**Status**: 🚧 In Progress
**Type**: Infra
**Behaviour**: preserves
**Complexity**: 4 — a long-lived compiler that sets process-wide state
**Streak**: `#proto-workers` · n5 · stack `b`

## Workflow

- [wf 1] ✅ 2026-12-27 `/plan-ft-dev` Plan — changeset with a V3 verification · this file
- [wf 2] ⬜ `/green` Implement — the recorded command produces the planned output ·
- [wf 3] ⬜ `/pr-wrap` Wrap — validate, clean up, verification, docs ·
  - [ ] Verification executed — result recorded
  - [ ] `README.md` — document what this PR adds
  - [ ] Lint, build and tests pass

## Initial Discovery

[2026-12-27-proto-workers-n5-initial-discovery.md](./2026-12-27-proto-workers-n5-initial-discovery.md).

## Prerequisites

None. The repository has no deferred-work records.

## Concurrent PRs

Checked 2026-12-27: no other PR is open. Both stacks change `kotlin_mpp/private/library.bzl`; the one that lands second is rebased.

## Summary

Run Kotlin/Native library compiles on persistent workers. Linking and cinterop stay separate processes.

## Technical Changes

**State A:** `KotlinNativeCompile` starts a Java process per library.

**State B:** It runs on a worker. `KotlinNativeLink` and `KotlinNativeCinterop` do not change.

**Risk:** The launcher sets system properties and a temporary data folder for each process.

## Verification

**Method:** V3
**Command:** `bazel build //examples/native/... --strategy=KotlinNativeCompile=worker`
**Before:** the build passes with no worker: the actions do not support one
**After:** The build passes on workers, with klibs equal to those of a build without workers. Timings of both are recorded.

## Inherited Dependencies — do not implement here

- n2 (stack b) owns its worker process and argument handling. Use it from the base branch.

**Greenable independently?** no — blocked by n2 (stack b).

## Stack Context

**Streak**: `#proto-workers` — node **n5 (stack b)** of 8 · #pending
**Stack**: `b` — n2 · **n5** (position 2 of 2)
**Branch**: `pr-5-proto-workers` · **Base**: `pr-2-proto-workers`
**Successor**: none — top of stack b
**Epic**: none — this repository has no epic tool
**Kind**: Infra · behaviour-preserves
**Workflow**: preset `infra`

### Owned API surface

- the worker mode of the Kotlin/Native launcher

### Green wave

**Wave:** 2 of 4 — waits on n2 (stack b): its worker process and argument handling
**Concurrent with:** n3 (stack a), n4 (stack a)
**Blocks:** nothing

    stack a: n1 → n3, n4      n3 → n6, n7      n6 → n8          stack b: n2 → n5

### Greenable independently?

**no** — waits on n2 (stack b): its worker process and argument handling.

### Trunk-merge safety

Existing targets build and behave as before when this PR merges alone. There is no local or production data.

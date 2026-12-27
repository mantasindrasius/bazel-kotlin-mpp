# Changeset: compile on persistent workers

**Date**: 2026-12-27
**Status**: 🚧 In Progress
**Type**: Infra
**Behaviour**: preserves
**Complexity**: 4 — concurrency and the worker protocol
**Streak**: `#proto-workers` · n2 · stack `b`

## Workflow

- [wf 1] ✅ 2026-12-27 `/plan-ft-dev` Plan — changeset with a V3 verification · this file
- [wf 2] ⬜ `/green` Implement — the recorded command produces the planned output ·
- [wf 3] ⬜ `/pr-wrap` Wrap — validate, clean up, verification, docs ·
  - [ ] Verification executed — result recorded
  - [ ] `README.md` — document what this PR adds
  - [ ] Lint, build and tests pass

## Initial Discovery

[2026-12-27-proto-workers-n2-initial-discovery.md](./2026-12-27-proto-workers-n2-initial-discovery.md).

## Prerequisites

None. The repository has no deferred-work records.

## Concurrent PRs

Checked 2026-12-27: no other PR is open. Both stacks change `kotlin_mpp/private/library.bzl`; the one that lands second is rebased.

## Summary

Run the JVM and JS compilers, and the JS linker, as Bazel persistent workers.

## Technical Changes

**State A:** Each compile and link starts a Java process of its own.

**State B:** The same actions declare `supports-workers`. A worker answers WorkRequests, and the same program still runs once without a worker.

**Risk:** State that the compiler keeps between requests could leak from one compile to the next. Outputs are compared, and a failed compile is followed by a good one.

## Verification

**Method:** V3
**Command:** `bazel build //examples/greeting/... --strategy=KotlinMppJvm=worker --strategy=KotlinMppJs=worker --strategy=KotlinMppJsLink=worker`
**Before:** the build passes with no worker: the actions do not support one
**After:** The build passes on workers, with outputs byte for byte equal to those of a build without workers. Timings of both are recorded. A compile error is reported and the worker survives it.

## Stack Context

**Streak**: `#proto-workers` — node **n2 (stack b)** of 8 · #pending
**Stack**: `b` — **n2** · n5 (position 1 of 2)
**Branch**: `pr-2-proto-workers` · **Base**: `master`
**Successor**: `pr-5-proto-workers`
**Epic**: none — this repository has no epic tool
**Kind**: Infra · behaviour-preserves
**Workflow**: preset `infra`

### Owned API surface

- the worker program
- `execution_requirements` of `KotlinMppJvm`, `KotlinMppJs` and `KotlinMppJsLink`

### Green wave

**Wave:** 1 of 4 — startable now
**Concurrent with:** n1 (stack a)
**Blocks:** n5 (stack b) (its worker process and argument handling)

    stack a: n1 → n3, n4      n3 → n6, n7      n6 → n8          stack b: n2 → n5

### Greenable independently?

**yes** — it owns everything its tests drive.

### Trunk-merge safety

Existing targets build and behave as before when this PR merges alone. There is no local or production data.

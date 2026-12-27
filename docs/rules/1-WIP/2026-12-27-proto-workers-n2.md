# Changeset: compile on persistent workers

**Date**: 2026-12-27
**Status**: 🚧 In Progress
**Type**: Infra
**Behaviour**: preserves
**Complexity**: 4 — concurrency and the worker protocol
**Streak**: `#proto-workers` · n2 · stack `b`

## Workflow

- [wf 1] ✅ 2026-12-27 `/plan-ft-dev` Plan — changeset with a V3 verification · this file
- [wf 2] ✅ 2026-12-27 `/green` Implement — the recorded command produces the planned output · 15 Kotlin actions of `examples/greeting` and `examples/embedded_js` ran on 9 workers; outputs match a build without workers; `kotlinc_worker_test` passes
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

**Results** (2026-12-27, this branch; the Bazel version is 9.4.0):

- **Before:** `bazel build //examples/greeting/...` on this branch's base, before the change, passed: 36 actions, no Kotlin action on a worker.
- **1. Build on workers:** `bazel build //examples/greeting/... //examples/embedded_js/...` with the three `--strategy` flags and `--worker_verbose`, in a fresh `--output_base` under the scratchpad, `--disk_cache=`: passed, 125 actions. Nine singleplex Kotlin workers were created: 3 for `KotlinMppJvm`, 2 for `KotlinMppJs`, 4 for `KotlinMppJsLink`. The 6 JVM compiles ran on those 3 workers, and the 5 JS compiles on 2. Each of the 4 links got a worker of its own.
- **Default strategy:** with no `--strategy` flag, Bazel 9.4.0 already runs these 15 actions on workers (11 workers: 3 JVM, 4 JS, 4 link), so `.bazelrc` is unchanged.
- **2. Outputs with and without workers:** `--strategy=<mnemonic>=local` with `--disk_cache=`, first in a fresh `--output_base`, then in the worker build's own output base after `bazel clean`, so both ran at the same execroot path.
  - Same path (after `bazel clean`): 21 of the 23 Kotlin outputs of the two packages are byte-identical by sha256. That includes every JVM jar, every JS klib, and the linked `app_js.js` and `greeting_js.js`. The two that differ are Kotlin/Native klibs (`embedded_js.linux_x64.klib`, `greeting.linux_x64.klib`). Both builds ran the same sandboxed Kotlin/Native actions; I did not investigate the difference.
  - Fresh output base: the jars and the linked JS are identical. The JS klibs differ: the klib embeds the absolute execroot path in its IR string table, and the two output bases have different paths (checked with `strings`).
- **3. Worker test:** `bazel test //kotlin_mpp/private:kotlinc_worker_test` drives `kotlinc_jvm --persistent_worker` over stdin and stdout, one process: a file with an error gives exit 1 and `Broken.kt:1:…: error: return type mismatch`, the next good compile gives exit 0 and `next()` returns 42, a removed source file and a removed symbol each fail in a later request, a sandboxed request is refused, and closing stdin makes the process exit 0. It passes in 4.4 s. Two faults were injected to check that it fails: errors reported as exit 0, and a stray line on stdout. Both failed the test.
  - Manual, for the JS worker (not in the test): a file with an error gave exit 1 with the same kind of message, then the next good file gave exit 0 and its klib. `node bazel-bin/examples/greeting/app_js/app_js.js` prints `Hello from Kotlin/JS`.
  - Manual, a compiler class that cannot be loaded: exit 2 with `ClassNotFoundException`, and the next request is still answered.
- **4. Timings:** 5 JVM compiles, 5 JS compiles and 5 JS links of `examples/greeting`, using the argument files Bazel wrote, through one persistent worker per compiler and through a process per compile. Wall time for the whole set: 73.8 s.

  | Action | Without workers, mean | With workers, first request | With workers, next four, mean |
  | --- | --- | --- | --- |
  | `KotlinMppJvm` | 2.96 s | 3.05 s | 0.26 s |
  | `KotlinMppJs` | 2.53 s | 2.51 s | 0.17 s |
  | `KotlinMppJsLink` | 5.43 s | 5.44 s | 1.56 s |

  The 15 compiles of each mode add up to 54.6 s without workers and 19.0 s with them. These times leave out Bazel's own cost per action. The outputs of the two modes are byte-identical.
- **Run-style use:** `bazel run //kotlin_mpp/private:kotlinc_jvm -- -version` prints `kotlinc-jvm 2.5.0`; a compile and a failing compile through `bazel run` exit 0 and 1.
- **Found while doing this:** `new_args` is shared with the Kotlin/Native actions in `native/compile.bzl`. Making its param file always-on broke the Android link of `embedded_js` (`-Wl,-z,defs -Wl,-z,max-page-size=16384` reached the linker as one argument), so the always-on param file is now only for the worker actions.
- **Not checked:** `--worker_sandboxing` (a sandboxed request is refused, but no Bazel build with it was run); multiplex workers (not claimed); Windows and macOS; the JS worker path in the automated test (only by hand, above); Kotlin/Native, which is not on workers; the `--config=ci` run that CI does.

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

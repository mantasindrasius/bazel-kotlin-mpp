# Changeset: Kotlin/Native rules

**Date**: 2026-12-26
**Status**: 🚧 In Progress
**Type**: Feature
**Behaviour**: adds
**Complexity**: 3 — one package, a compiler toolchain seam, tests that run the compiler

## Workflow

- [wf 1] ✅ 2026-12-26 `/plan-red` Plan — PRD, changeset, initial discovery · this file
- [wf 2] ➖ `/plan-red` Red — acceptance and failing lower-tier tests, committed · the code existed before the stack was planned; its tests come with it
- [wf 3] ✅ 2026-12-26 `/green` Green — implement until every test passes · 3/3 tests, build and lint green — commit 2
  - [x] Native rules, toolchains, platforms and `native_klib`
  - [x] `//examples/native` builds and its tests pass
- [wf 4] ⬜ `/pr-wrap` Wrap — validate, clean up, verification, docs ·
  - [ ] Verification executed — result recorded
  - [ ] `README.md` and `.agents/profile/layout.md` describe the rules

## Initial Discovery

[initial-discovery.md](./2026-12-26-native-rules-initial-discovery.md) · PRD: [prd.md](./2026-12-26-native-rules-prd.md)

## Concurrent PRs

Checked 2026-12-26: no other open PR.

## Summary

Adds the `kt_native_*` rules, one registered toolchain for each target, target platforms, and `native_klib`.

## Technical Changes

- **State A:** `kt_mpp_library` compiles for JVM and JS. There is no Native support.
- **State B:** a Kotlin/Native toolchain type with declared inputs, resolved by target platform; the rules above; a
  transition behind `platform`; `KtNativeInfo`; `kt_mpp_library(platforms = ["native"])`.

## Verification

**V1** — `bazel test //...` runs `//examples/native:system_test_linux_x64` and `…_linux_arm64` (QEMU);
`bazel build //...` links the example for four targets.

## Stack Context

**Stack**: Kotlin/Native · slug **`#kotlin-native`** — this PR is **1 of 2** · [#5](https://github.com/mantasindrasius/bazel-kotlin-mpp/pull/5)
**Branch**: `pr-1-kotlin-native` · **Base**: `master`
**Epic**: none (`.agents/profile/tooling.md` § _Stack epic_)
**Successor**: `pr-2-kotlin-native`
**Kind**: Feature · behaviour-adds
**Workflow**: preset `feature`; the Red row is ➖

### Owned API surface

`kt_native_{library,binary,test,import}`, `KtNativeInfo`, the `kotlin_mpp.native_klib` tag, `//kotlin_mpp/platforms`,
`//kotlin_mpp/toolchains`.

### Green wave

**Wave:** 1 of 2 · **Node:** n1 · **Concurrent with:** none · **Blocks:** n2 (C interop builds on the rules)

    n1 → n2

### Greenable independently?

**yes**

### Trunk-merge safety

Additive. JVM and JS targets do not fetch the Kotlin/Native archives.

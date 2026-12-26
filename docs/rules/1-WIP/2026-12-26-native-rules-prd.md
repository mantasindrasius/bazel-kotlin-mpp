# PRD: Kotlin/Native rules

**Goal:** build, link and test Kotlin/Native code with Bazel, for operating systems other than the build machine's.

**Requirements**

- R1: `kt_native_library`, `kt_native_binary`, `kt_native_test` and `kt_native_import` follow the contract of
  `rules_kotlin`'s `kt_jvm_*` rules (`srcs`, `deps`, `associates`, `data`, `module_name`).
- R2: the target is Bazel's target platform, or the `platform` attribute of one binary or test.
- R3: dependencies may differ by OS (`select()`); a published library names one klib for each target, and a missing one
  is an error.
- R4: `kt_mpp_library` compiles `expect`/`actual` code for Native.
- R5: compile and link actions use no network.

**Out of scope here:** C interop, transitive library lookup, shared options and plugins, Mac hosts (the later PRs of
this stack).

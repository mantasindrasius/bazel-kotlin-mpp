# Initial discovery: Kotlin/Native rules

- `home-automation` (`build/kotlin.bzl`) maps one dependency label to a klib for each target. A missing target drops the
  dependency silently, targets are strings, and the compiler downloads its toolchain inside actions.
- `rules_kotlin` 2.5.0 has no Native support. Its `kt_jvm_*` attributes are the contract to follow.
- The Kotlin/Native 2.5.0 compiler for a Linux x64 host links for Linux x64, arm64 and arm32 and for Windows x64. For
  Apple targets it compiles libraries only. `konan.properties` names the archives each target needs.
- With the archives in place and `airplaneMode=true`, compiling and linking work without a network.
- The arm32 QEMU that JetBrains ships crashes even on a C program, so arm32 has no tests.

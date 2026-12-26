# rules_kotlin_mpp

Bazel rules for Kotlin Multiplatform, using Kotlin 2.5.0 and Bazel 9.4.0.

> **Status:** initial scaffold. The example builds for JVM and JS; only JVM has a test.

| Platform | Compile | Link / run |
| --- | --- | --- |
| JVM | `kt_mpp_library` | any `java_binary` / `java_test` |
| JS | `kt_mpp_library` | `kt_mpp_js_binary` |
| Native | not implemented | not implemented |

`rules_kotlin` 2.5.0 has no multiplatform, JS or Native rules, so this repo calls the Kotlin
compiler directly. JVM outputs provide `JavaInfo`, so `java_*` targets can depend on them.

## Usage

```starlark
load("@rules_kotlin_mpp//kotlin_mpp:defs.bzl", "kt_mpp_js_binary", "kt_mpp_library")

kt_mpp_library(
    name = "greeting",
    common_srcs = ["common/Greeting.kt"],  # expect fun platformName(): String
    js_srcs = ["js/Platform.kt"],          # actual fun platformName() = "JS"
    jvm_srcs = ["jvm/Platform.kt"],        # actual fun platformName() = "JVM"
)
```

- `platforms` defaults to `["jvm", "js"]`. A library's `deps` must cover all of its platforms.
- `--output_groups=jvm` or `--output_groups=js` builds a single platform.

See [`examples/greeting`](examples/greeting) for a complete example.

## Build and test

The first build downloads the Kotlin compiler (91 MB) and the Java toolchain.

```sh
bazel build //...
bazel test //...
bazel run //examples/greeting:app_jvm
node bazel-bin/examples/greeting/app_js/app_js.js
```

CI (`.github/workflows/ci.yml`) runs the build, the tests and `bazel run //:buildifier.check` on every pull request
that is not a draft. `bazel run //:buildifier` fixes formatting.

After a change to `MODULE.bazel`, run `bazel mod deps` and commit `MODULE.bazel.lock`; CI fails when it is out of date.

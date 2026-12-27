# rules_kotlin_mpp

Bazel rules for Kotlin Multiplatform, using Kotlin 2.5.0 and Bazel 9.4.0.

> **Status:** early. The examples build for JVM, JS and Native; JVM and Native have tests, JS has none.

| Platform | Compile | Link / run |
| --- | --- | --- |
| JVM | `kt_mpp_library` | any `java_binary` / `java_test` |
| JS | `kt_mpp_library` | `kt_mpp_js_binary` |
| Native | `kt_mpp_library`, `kt_native_library`, `kt_native_import`, `kt_native_cinterop`, `kt_native_rust_interop` | `kt_native_binary`, `kt_native_shared_library`, `kt_native_framework`, `kt_android_aar`, `kt_native_test` |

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

- `platforms` defaults to `["jvm", "js"]`; add `"native"` for Kotlin/Native. A library's `deps` must cover all of its platforms.
- `--output_groups=jvm`, `js` or `native` builds a single platform.
- All source attributes take `.srcjar` files too, so a code generator's output can be compiled.

See [`examples/greeting`](examples/greeting) for a complete example.

## Native and cross-compilation

The `kt_native_*` rules follow the `kt_jvm_*` rules of `rules_kotlin`: `srcs`, `deps`, `associates` (access to
`internal` declarations), `data`, `module_name`, `kotlinc_opts`. They build for Bazel's target platform. Choose it for
a whole build with `--platforms`, or for one binary or test and everything below it with `platform`:

```starlark
kt_native_binary(
    name = "app_windows",
    srcs = ["Main.kt"],
    platform = "@rules_kotlin_mpp//kotlin_mpp/platforms:mingw_x64",
    deps = [":system"],
)
```

Native targets build on the machines that JetBrains publishes the compiler for: Linux x64, a Mac with Apple silicon,
and Windows x64. Each compiles libraries for every platform. Programs and tests depend on the machine:

| Platform | On Linux x64 | On a Mac | On Windows x64 |
| --- | --- | --- | --- |
| `android_arm64`, `android_x64`, `android_arm32`, `android_x86` | programs | programs | programs |
| `ios_arm64` (iPhone) | no | programs | no |
| `ios_simulator_arm64` | no | programs, tests in the simulator | no |
| `linux_x64` | programs, tests | programs | programs |
| `linux_arm64` | programs, tests under QEMU | programs | programs |
| `linux_arm32_hfp` (deprecated by Kotlin) | programs | programs | programs |
| `macos_arm64` | no | programs, tests | no |
| `mingw_x64` (Windows) | programs | programs | programs, tests |

Linking for macOS and iOS uses the Xcode of the Mac, version 15.4 or later.

"Programs" includes shared libraries (`kt_native_shared_library`) and, for Apple platforms, frameworks
(`kt_native_framework`).

### Dependencies that differ by OS

Use `select()` on the OS, or on `@rules_kotlin_mpp//kotlin_mpp/platforms:is_<platform>` for one exact platform:

```starlark
kt_mpp_library(
    name = "system",
    common_srcs = ["common/SystemInfo.kt"],
    native_deps = [":shared"] + select({
        "@platforms//os:windows": [":paths_windows"],
        "//conditions:default": [":paths_posix"],
    }),
    native_srcs = ["native/SystemInfo.kt"],
    platforms = ["native"],
)
```

`srcs` and `native_srcs` accept `select()` too. For a published library, list the platforms you need in `MODULE.bazel`.
`deps = ["@kotlinx_io_bytestring"]` then uses the klib of the platform being built, and building for a platform that is
not listed is an error:

```starlark
kotlin_mpp = use_extension("@rules_kotlin_mpp//kotlin_mpp:extensions.bzl", "kotlin_mpp")
kotlin_mpp.native_klib(
    name = "kotlinx_io_bytestring",
    artifact = "org.jetbrains.kotlinx:kotlinx-io-bytestring:0.9.3",
    sha256 = {
        "linux_x64": "c7b187351665fb2bf6aa955e3ddb0e8dbea6f63ceebc2fac552056354f013900",
        "mingw_x64": "5be378d80b1979bf1d011c9f4bcd3aff6384ed21680f7c1a04d4dd9f0cb726e2",
    },
)
use_repo(kotlin_mpp, "kotlinx_io_bytestring")
```

A library's own dependencies are not resolved: declare each with `native_klib` and list it in `deps`.

See [`examples/native`](examples/native) for a complete example.

### Android: calling Kotlin/Native from Kotlin/JVM

A JVM, on Android or on a desktop machine, calls Kotlin/Native through JNI:

```starlark
kt_mpp_library(
    name = "greeter",
    common_srcs = ["common/Greeter.kt"],  # expect fun greet(name: String): String
    jvm_srcs = ["jvm/Greeter.kt"],        # calls an external fun, after System.loadLibrary("greeter")
    native_deps = ["@rules_kotlin_mpp//kotlin_mpp/jni"],
    native_srcs = ["native/Greeter.kt"],  # @CName("Java_example_greeter_NativeGreeter_greet") fun ...
    platforms = ["jvm", "native"],
)

kt_native_shared_library(
    name = "greeter_native",
    library_name = "greeter",
    deps = [":greeter"],
)

kt_android_aar(
    name = "greeter_android",
    library = ":greeter",
    native_libs = [":greeter_native"],
    package_name = "example.greeter",
)
```

- `kt_android_aar` builds the native library for each Android platform in `platforms`, by default `android_arm64` and
  `android_x64`, and packages it with the classes. It needs no Android SDK or NDK. Use the AAR in Gradle, or with
  `aar_import` of `rules_android`. The app must depend on the Kotlin standard library.
- `//kotlin_mpp/jni` has the JNI types in the package `platform.android`, where Kotlin/Native has them on Android. The
  same code then also runs on a desktop JVM, so a `java_test` can cover it without a device. Building it for a desktop
  machine needs a C++ toolchain.
- The Kotlin/JVM code cannot use the Android SDK or Android resources.

See [`examples/android`](examples/android) for a complete example. Its `run_on_device.sh` runs the test on an Android
device or emulator.

### iOS: calling Kotlin from Swift

`kt_native_framework` links a framework, which Swift imports by its name:

```starlark
kt_native_framework(
    name = "greeter_simulator",
    framework_name = "Greeter",  # import Greeter
    platform = "@rules_kotlin_mpp//kotlin_mpp/platforms:ios_simulator_arm64",
    deps = [":greeter"],
)
```

The framework is static unless you set `static = False`. Make one for `ios_arm64` and one for `ios_simulator_arm64`;
there is no rule yet that joins them in an XCFramework. A `kt_native_test` for `ios_simulator_arm64` runs in the first
iPhone simulator of the Mac. Libraries for iOS compile on every build machine, but linking needs a Mac.

See [`examples/ios`](examples/ios) for a complete example. Its `run_swift.sh` calls the framework from a Swift program
in the simulator.

### Kotlin/JS inside an app

[`examples/embedded_js`](examples/embedded_js) runs Kotlin/JS inside a mobile app, called from Kotlin/Native. The script
is a constant in the native library. No rule is specific to this: the example combines the ones above and below.

- Android: Kotlin/JVM calls Kotlin/Native through JNI, which runs the script in
  [QuickJS](https://github.com/quickjs-ng/quickjs). A `java_test` takes the same path on a desktop JVM.
- iOS: Swift calls Kotlin/Native, which runs the script in JavaScriptCore, a part of iOS.

### Kotlin/JS in the web view of the system

[`examples/webview`](examples/webview) runs Kotlin/JS in a page of the web view of the system, as Tauri does: WKWebView on
macOS and iOS, and WebKitGTK on Linux, which it loads when it starts, so that building needs no GTK. Kotlin/Native calls a function of the page, and the page asks Kotlin/Native a question before it answers. The page runs
in another process, so both are messages, and their results come later. Choose this to show a web page; to run only
code, an engine inside the app, as above, is simpler. The web views of Windows and Android are not covered.

The test needs a Mac, or `libwebkit2gtk-4.1-0` and `xvfb` on Linux:
`bazel test --run_under="xvfb-run -a" //examples/webview:webview_test`.

### Calling C and C++

`kt_native_cinterop` makes a `cc_library` callable from Kotlin. Bazel builds the library, and all it depends on, for the
platform the Kotlin program is for, and embeds it in the klib:

```starlark
cc_library(
    name = "words",
    srcs = ["words.cc"],
    hdrs = ["words.h"],  # C++ needs an extern "C" header
)

kt_native_cinterop(
    name = "words_kt",
    library = ":words",
    package_name = "example.words",
)
```

List `:words_kt` in the `deps` of a `kt_native_*` target, or in `native_deps`. By default the bindings cover the `hdrs`
of `library`, not what those include; name other headers with `hdrs`.

Your workspace needs a C++ toolchain for each target platform. For C++ code it must use libstdc++, as Kotlin/Native
does, so zig works for C only. Turn off zig's checks for undefined behavior (`-fno-sanitize=undefined`): Kotlin/Native
has no library for them. [`examples/cinterop`](examples/cinterop) gets its toolchains from
[`bazel_cc_hermetic`](https://github.com/mantasindrasius/bazel-cc-hermetic), set up in [`MODULE.bazel`](MODULE.bazel)
with the clang and system libraries that Kotlin/Native itself uses. It has no compiler
that runs on Windows. The bindings for `macos_arm64` can be generated only on a Mac.

A shared library, such as the one in an AAR, needs C and C++ code compiled with `-fPIC`. Set it in the toolchain's flags
if the toolchain does not tell Bazel that it supports it (`supports_pic`), as `bazel_cc_hermetic` does not.

### Calling Rust

`kt_native_rust_interop` does the same for a `rust_static_library` of `rules_rust`. Kotlin calls the library's
`extern "C"` functions, which a C header declares:

```starlark
rust_static_library(
    name = "words",
    srcs = ["words.rs"],  # #[unsafe(no_mangle)] pub unsafe extern "C" fn count_distinct_words(...)
)

kt_native_rust_interop(
    name = "words_kt",
    hdrs = ["words.h"],
    library = ":words",
    package_name = "example.words",
)
```

Nothing checks that the header matches the Rust code, so keep them together or generate the header with cbindgen.

Your workspace needs a Rust toolchain for each target platform (`extra_target_triples`), and the C++ toolchains above.
For Windows use `x86_64-pc-windows-gnu`, not `msvc`. See [`examples/rust`](examples/rust) for a complete example, set
up in [`MODULE.bazel`](MODULE.bazel).

### Code that runs before main

Global C++ objects with a constructor, and Rust functions marked with the [`ctor`](https://crates.io/crates/ctor) crate,
run before Kotlin's `main`. [`examples/ctor`](examples/ctor) uses both for file formats that register themselves.

A linker leaves out code that nothing refers to, also when that code registers itself:

- C++: set `alwayslink = True` on the `cc_library`.
- Rust: keep the `ctor` function in the crate of the `rust_static_library`. A crate that only registers itself is left
  out, unless the main crate calls a function of it that is marked `#[inline(never)]`.

## Protobuf

### Messages on the JVM

`kt_jvm_proto_library` generates Kotlin builders for the messages of a `proto_library`, for use on the JVM:

```starlark
load("@rules_kotlin_mpp//kotlin_mpp:proto.bzl", "kt_jvm_proto_library")

kt_jvm_proto_library(
    name = "person_kt_proto",
    deps = [":person_proto"],  # a proto_library
)
```

- Depend on it through `jvm_deps`. It brings the Java messages with it, so `person { name = "Ada" }` makes a `Person`.
- The builders cover the `.proto` files of `deps` only. Add a target for each `proto_library` whose builders you use.
- The runtime is built from the sources of your `protobuf` module, so the two always have the same version.

protobuf compiles `protoc` from source unless `.bazelrc` has this line:

```
common --@protobuf//bazel/toolchains:prefer_prebuilt_protoc
```

It needs `bazel_dep(name = "protobuf", ...)` in your `MODULE.bazel`, as `proto_library` does.

### gRPC on the JVM

`kt_jvm_grpc_library` generates coroutine clients and servers, as [grpc-kotlin](https://github.com/grpc/grpc-kotlin) does:

```starlark
load("@rules_kotlin_mpp//kotlin_mpp:proto.bzl", "kt_jvm_grpc_library", "kt_jvm_proto_library")

kt_jvm_proto_library(
    name = "greeter_kt_proto",
    deps = [":greeter_proto"],
)

kt_jvm_grpc_library(
    name = "greeter_kt_grpc",
    srcs = [":greeter_proto"],
    deps = [":greeter_kt_proto"],
)
```

- It brings grpc-java 1.86.0, grpc-kotlin 1.5.0 and coroutines. In a workspace that has its own, name them in `runtime`,
  so that a program does not get two versions.
- It brings no network transport. Add `@rules_kotlin_mpp//kotlin_mpp/grpc:netty` to `jvm_deps`, or use another one.

See [`examples/grpc`](examples/grpc).

### Messages in common code

`kt_mpp_proto_library` generates messages for common code. `generator` picks the library that does it:

| | `wire`: [Square Wire](https://square.github.io/wire/) 7.2.2 | `kotlinx_rpc`: [kotlinx-rpc](https://kotlin.github.io/kotlinx-rpc/) 0.11.0-grpc-191 |
| --- | --- | --- |
| Platforms | JVM, JS, iOS, macOS, Linux, Windows | JVM, iOS, macOS, Linux |
| Reads | `proto2`, `proto3` | `proto2`, `proto3`, editions |
| Status | stable | a pre-release, from JetBrains' own Maven repository |

Neither has libraries for Android native and 32-bit Linux. An Android app can use both on the JVM.

```starlark
load("@rules_kotlin_mpp//kotlin_mpp:proto.bzl", "kt_mpp_proto_library")

kt_mpp_proto_library(
    name = "note_wire",
    srcs = [":note_proto"],      # a proto_library
    generator = "wire",
    platforms = ["jvm", "js", "native"],
    deps = [":author_wire"],     # the same for the proto_library that note_proto depends on
)
```

- Depend on it through `deps`. Each target generates the `.proto` files of `srcs` only. The well-known types, such as
  `Timestamp`, need no target.
- With Wire, `Note.ADAPTER` encodes and decodes a `Note`.
- With kotlinx-rpc, `grpcMarshallerOf<Note>()` does. A target that calls it needs
  `plugins = ["@rules_kotlin_mpp//kotlin_mpp/plugins:kotlinx_rpc"]`.

A Kotlin/JVM program should not mix messages of kotlinx-rpc with those of `kt_jvm_proto_library`: each brings its own
version of protobuf's Java classes.

See [`examples/proto`](examples/proto).

### gRPC in common code

`grpc = True` on `kt_mpp_proto_library` also generates code for the services:

| | `wire` | `kotlinx_rpc` |
| --- | --- | --- |
| Generates | clients | clients and servers |
| Calls over the network | JVM | JVM, iOS, macOS, Linux |

- With Wire, `GrpcClient.Builder()` makes a network client, on the JVM only. On JS and Native, extend `GrpcClient` and pass
  your own. There is no library for Linux arm64.
- With kotlinx-rpc, a target that calls `GrpcClient` or `GrpcServer` needs
  `plugins = ["@rules_kotlin_mpp//kotlin_mpp/plugins:kotlinx_rpc"]`, and `kotlinx_rpc_client` or `kotlinx_rpc_server` of
  `@rules_kotlin_mpp//kotlin_mpp/grpc` in `deps`. A program on the JVM also needs a transport, such as
  `@rules_kotlin_mpp//kotlin_mpp/grpc:netty`.

See [`examples/grpc`](examples/grpc).

## Compiler plugins

`plugins` takes plugins of the Kotlin compiler, for all platforms of a target:

```starlark
load("@rules_kotlin_mpp//kotlin_mpp:defs.bzl", "kt_compiler_plugin", "kt_mpp_library")

kt_compiler_plugin(
    name = "my_plugin",
    jars = ["@my_plugin//file"],              # built for the Kotlin version of these rules
    options = ["com.example.plugin:key=value"],
)

kt_mpp_library(
    name = "lib",
    common_srcs = ["Lib.kt"],
    plugins = [":my_plugin"],
)
```

## Published multiplatform libraries

`kotlin_mpp.library` imports a library from a Maven repository, for all platforms under one label:

```starlark
kotlin_mpp.library(
    name = "okio",
    artifact = "com.squareup.okio:okio:3.18.2",
    sha256 = {
        "js": "1f2e6a182c8623ea15943f5c92a4ccc9ae7a8ff398a41c5bfca84118c38ac043",
        "jvm": "681fed549d1d2c63710f42c9eab433d642c71af778babd67035c50f8c425aaff",
        "linux_x64": "887cf8fdf4c69077524eec2adbec5e29325f862e6c1ac48157249b07d93ad90f",
        "linux_x64:cinterop-linux": "9dc85712bfef87829b53fdba3d6272a72595083b1d7ea39db9df2473c80e7f66",
    },
)
use_repo(kotlin_mpp, "okio")
```

Then `deps = ["@okio"]` works in `kt_mpp_library`. The library targets the platforms that `sha256` lists. Declare its own
dependencies the same way, and list them in `deps`.

## Build and test

The first build downloads the Kotlin compiler (91 MB) and the Java toolchain. Native targets also download Kotlin/Native
(222 MB), LLVM (190 MB) and the system libraries of each target platform. Compile and link actions use no network.

```sh
bazel build //...
bazel test //...
bazel run //examples/greeting:app_jvm
node bazel-bin/examples/greeting/app_js/app_js.js
node bazel-bin/examples/proto/wire_js/wire_js.js
```

The compilers for JVM, JS and Native, and the Kotlin/JS linker, run as Bazel persistent workers: Bazel keeps their
processes and sends each action to one of them, instead of starting a Java process for every action. A worker runs one
request at a time, with a new compiler instance. Linking Kotlin/Native and generating C bindings do not use workers. To
turn workers off, pass `--strategy=<mnemonic>=sandboxed` to Bazel, or `local` on Windows, for `KotlinMppJvm`,
`KotlinMppJs`, `KotlinMppJsLink` and `KotlinNativeCompile`.

CI (`.github/workflows/ci.yml`) runs the build, the tests and `bazel run //:buildifier.check` on every pull request
that is not a draft. `bazel run //:buildifier` fixes formatting.

After a change to `MODULE.bazel`, run `bazel mod deps` and commit `MODULE.bazel.lock`; CI fails when it is out of date.

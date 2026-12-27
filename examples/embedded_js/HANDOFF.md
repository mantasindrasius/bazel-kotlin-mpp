# Hand-off: embedded JavaScript example

Delete this file before the PR (#15, draft, based on `native-ios`, #13) is ready for review.

**State:** all sources are written; nothing has been built or run, not even analysed. The first machine was too slow to
download the toolchains. Expect compile errors.

## Design

- `:greeting` is common code for JVM, JS and Native. `:greeting_js` links it as one plain script, and
  `:greeting_script` (a `genrule`) turns that into the Kotlin constant `GREETING_SCRIPT`.
- `:embedded_js` has `greetFromJs()`. Its `JsContext` class has two versions, chosen by `select()`:
  `apple/` (JavaScriptCore, part of iOS) and `quickjs/` (Android and desktop, through the C wrapper `engine.h`).
- On Android, Kotlin/JVM calls it through JNI. The desktop `:jvm_test` takes the same path without a device.
- QuickJS, because Android has no JavaScript engine that native code can use without a WebView.
- `:quickjs_engine` lists the parts of `@quickjs-ng//:quickjs`, which itself links `-lpthread`; Android has no such library.

## Next steps, in order

1. `bazel mod deps`, and commit `MODULE.bazel.lock`.
2. `bazel build //examples/embedded_js:greeting_js //examples/embedded_js:greeting_script`. Assumptions to check: the
   file is `greeting_js.js`, the global is `greeting_js`, and the function is `greeting_js.example.embeddedjs.greet`
   (used in `native/EmbeddedJs.kt`). Check the dollar escaping of the `genrule` too.
3. `bazel test //examples/embedded_js:jvm_test` on Linux x64. On a Mac add `--repo_env=BAZEL_DO_NOT_DETECT_CPP_TOOLCHAIN=0`.
4. Add Android C++ toolchains to `MODULE.bazel` (`cc.archive`, `cc.target`), then build `:embedded_js_android`. Until
   then `bazel build //...` fails. Try the archive `target-sysroot-1-android_ndk`, whose sha256 is in
   `kotlin_mpp/private/native/targets.bzl`. A partial listing shows `android-<api>/arch-<arch>/usr`; no headers were
   seen in that part. `kt_android_aar` builds for arm64 and x64 by default.
5. Give `examples/android/run_on_device.sh` parameters, and run `:device_test` with it on an emulator.
6. Needs a Mac, or the macOS CI job: build `:embedded_js_device` and `:embedded_js_simulator`, run `:ios_test`, and give
   `examples/ios/run_swift.sh` parameters so that it runs `test/main.swift`.
7. Add the example to CI and `README.md`, and run `bazel run //:buildifier`.

"""Module extension that fetches the Kotlin toolchain."""

load("@bazel_tools//tools/build_defs/repo:http.bzl", "http_archive")

KOTLIN_VERSION = "2.5.0"
_COMPILER_SHA256 = "eed3e0c994d7588d27f74e80c5623a97118006d78ed2c5bb756af97903815a27"

def _kotlin_mpp_impl(module_ctx):
    http_archive(
        name = "kotlin_mpp_compiler",
        build_file = Label("//kotlin_mpp/private:kotlinc.BUILD.bazel"),
        sha256 = _COMPILER_SHA256,
        strip_prefix = "kotlinc",
        urls = ["https://github.com/JetBrains/kotlin/releases/download/v{v}/kotlin-compiler-{v}.zip".format(v = KOTLIN_VERSION)],
    )
    return module_ctx.extension_metadata(reproducible = True)

kotlin_mpp = module_extension(implementation = _kotlin_mpp_impl)

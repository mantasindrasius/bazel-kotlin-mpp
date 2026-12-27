"""The kt_android_aar rule."""

load("@rules_java//java/common:java_info.bzl", "JavaInfo")
load("//kotlin_mpp/private/native:targets.bzl", "ANDROID_ABIS")
load(":providers.bzl", "KtNativeSharedLibraryInfo")

_JAVA_TOOLCHAIN_TYPE = "@bazel_tools//tools/jdk:toolchain_type"

_MANIFEST = """<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android" package="{package}">
    <uses-sdk android:minSdkVersion="{min_sdk}" />
</manifest>
"""

def _android_transition_impl(_settings, attr):
    return {str(p): {"//command_line_option:platforms": [p]} for p in attr.platforms}

_android_transition = transition(
    implementation = _android_transition_impl,
    inputs = [],
    outputs = ["//command_line_option:platforms"],
)

def _classes_jar(ctx):
    """Merges the library and its dependencies, except the Kotlin standard library, which the app brings."""
    stdlib = ctx.attr._stdlib_jvm[JavaInfo].transitive_runtime_jars.to_list()
    jars = [j for j in ctx.attr.library[JavaInfo].transitive_runtime_jars.to_list() if j not in stdlib]
    output = ctx.actions.declare_file(ctx.label.name + ".classes.jar")
    args = ctx.actions.args()
    args.add_all(["--normalize", "--compression", "--exclude_build_data"])
    args.add("--output", output)
    args.add_all("--sources", jars)
    ctx.actions.run(
        executable = ctx.toolchains[_JAVA_TOOLCHAIN_TYPE].java.single_jar,
        arguments = [args],
        inputs = jars,
        outputs = [output],
        mnemonic = "AndroidAarClasses",
        progress_message = "Merging classes of %{label}",
        toolchain = _JAVA_TOOLCHAIN_TYPE,
    )
    return output

def _kt_android_aar_impl(ctx):
    manifest = ctx.actions.declare_file(ctx.label.name + ".AndroidManifest.xml")
    ctx.actions.write(manifest, _MANIFEST.format(min_sdk = ctx.attr.min_sdk_version, package = ctx.attr.package_name))
    entries = {"AndroidManifest.xml": manifest, "classes.jar": _classes_jar(ctx)}
    for native_lib in ctx.attr.native_libs:
        info = native_lib[KtNativeSharedLibraryInfo]
        if info.target not in ANDROID_ABIS:
            fail("%s: %s is built for %s, which is not an Android platform" % (ctx.label, native_lib.label, info.target))
        path = "jni/%s/%s" % (ANDROID_ABIS[info.target], info.library.basename)
        if path in entries:
            fail("%s: two native_libs are both %s" % (ctx.label, path))
        entries[path] = info.library

    aar = ctx.actions.declare_file(ctx.label.name + ".aar")
    args = ctx.actions.args()
    args.add("cC", aar)
    for path, file in entries.items():
        args.add(file, format = path + "=%s")
    ctx.actions.run(
        executable = ctx.executable._zipper,
        arguments = [args],
        inputs = entries.values(),
        outputs = [aar],
        mnemonic = "AndroidAar",
        progress_message = "Packaging %{label}",
    )
    return [DefaultInfo(files = depset([aar]))]

kt_android_aar = rule(
    implementation = _kt_android_aar_impl,
    doc = """Packages Kotlin/JVM code and the Kotlin/Native libraries it calls as an Android library (AAR).

`native_libs` are built once for every Android platform in `platforms`. The AAR holds the classes of `library` and of
its dependencies. The Kotlin standard library is not among them: the app must depend on it. The code cannot use the
Android SDK or resources.""",
    attrs = {
        "library": attr.label(mandatory = True, providers = [JavaInfo], doc = "The Kotlin/JVM library."),
        "min_sdk_version": attr.int(default = 21, doc = "The lowest Android API level that can use the library."),
        "native_libs": attr.label_list(
            cfg = _android_transition,
            doc = "`kt_native_shared_library` targets.",
            providers = [KtNativeSharedLibraryInfo],
        ),
        "package_name": attr.string(mandatory = True, doc = "The Android package (namespace) of the library."),
        "platforms": attr.label_list(
            default = [
                "//kotlin_mpp/platforms:android_arm64",
                "//kotlin_mpp/platforms:android_x64",
            ],
            doc = "The Android platforms to build `native_libs` for.",
        ),
        "_stdlib_jvm": attr.label(default = "@kotlin_mpp_compiler//:stdlib_jvm", providers = [JavaInfo]),
        "_zipper": attr.label(cfg = "exec", default = "@bazel_tools//tools/zip:zipper", executable = True),
    },
    toolchains = [_JAVA_TOOLCHAIN_TYPE],
)

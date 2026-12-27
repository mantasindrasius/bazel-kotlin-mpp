"""The kt_mpp_import rule, for published multiplatform libraries."""

load("@rules_java//java/common:java_info.bzl", "JavaInfo")
load(":providers.bzl", "KtMppInfo", "KtNativeInfo")

def _kt_mpp_import_impl(ctx):
    deps = ctx.attr.deps
    jar = ctx.file.jvm_jar
    js_klib = ctx.file.js_klib
    native_klibs = ctx.files.native_klibs
    providers = []
    platforms = []

    if jar:
        platforms.append("jvm")
        providers.append(JavaInfo(
            output_jar = jar,
            compile_jar = jar,
            deps = [d[JavaInfo] for d in deps + ctx.attr.jvm_deps if JavaInfo in d] + [ctx.attr._stdlib_jvm[JavaInfo]],
        ))
    if js_klib:
        platforms.append("js")
    if native_klibs:
        platforms.append("native")
        providers.append(KtNativeInfo(
            klib = native_klibs[0],
            target = None,
            transitive_klibs = depset(
                native_klibs,
                transitive = [d[KtNativeInfo].transitive_klibs for d in deps if KtNativeInfo in d],
            ),
        ))

    return providers + [
        DefaultInfo(files = depset([f for f in [jar, js_klib] if f] + native_klibs)),
        KtMppInfo(
            platforms = platforms,
            js_klib = js_klib,
            transitive_js_klibs = depset(
                [js_klib] if js_klib else [],
                transitive = [d[KtMppInfo].transitive_js_klibs for d in deps],
            ),
        ),
    ]

kt_mpp_import = rule(
    implementation = _kt_mpp_import_impl,
    doc = "Makes a published multiplatform library available to `kt_mpp_library`. It targets the platforms that have a file.",
    attrs = {
        "deps": attr.label_list(providers = [KtMppInfo]),
        "js_klib": attr.label(allow_single_file = [".klib"]),
        "jvm_deps": attr.label_list(doc = "Java libraries that the jar needs.", providers = [JavaInfo]),
        "jvm_jar": attr.label(allow_single_file = [".jar"]),
        "native_klibs": attr.label_list(
            allow_files = [".klib"],
            doc = "The library's klib, then those of its C interop. Use `select()` to support several targets.",
        ),
        "_stdlib_jvm": attr.label(default = "@kotlin_mpp_compiler//:stdlib_jvm", providers = [JavaInfo]),
    },
    provides = [KtMppInfo],
)

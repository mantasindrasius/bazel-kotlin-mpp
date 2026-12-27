"""The kt_mpp_library rule."""

load("@rules_java//java/common:java_info.bzl", "JavaInfo")
load("//kotlin_mpp/private/native:compile.bzl", "KONAN_LAUNCHER_ATTR", "NATIVE_TOOLCHAIN_TYPE", "compile_native")
load(":common.bzl", "RELATIVE_PATHS", "SOURCE_FILES", "SRCJAR_ATTR", "WORKER_REQUIREMENTS", "add_sources", "module_name", "new_args", "unpack_srcjars")
load(":plugin.bzl", "PLUGIN_ATTR", "add_plugins")
load(":providers.bzl", "KtMppInfo", "KtNativeInfo")

_PLATFORMS = ["jvm", "js", "native"]
_DEFAULT_PLATFORMS = ["jvm", "js"]

def _compile_jvm(ctx, common_srcs):
    srcs = unpack_srcjars(ctx, ctx.files.jvm_srcs, "jvm")
    exports = [d[JavaInfo] for d in ctx.attr.jvm_exports]
    deps = [d[JavaInfo] for d in ctx.attr.deps + ctx.attr.jvm_deps + [ctx.attr._stdlib_jvm]] + exports
    classpath = depset(transitive = [d.transitive_compile_time_jars for d in deps])
    jar = ctx.actions.declare_file(ctx.label.name + ".jar")

    args = new_args(ctx, use_always = True)
    args.add("-no-stdlib")
    args.add("-no-reflect")
    args.add("-jvm-target", ctx.attr.jvm_target)
    args.add("-module-name", module_name(ctx))
    args.add_joined("-classpath", classpath, join_with = ctx.configuration.host_path_separator)
    args.add("-d", jar)
    args.add_all(ctx.attr.kotlinc_opts)
    plugins = add_plugins(ctx, args)
    add_sources(args, "jvm", common_srcs, srcs)

    ctx.actions.run(
        executable = ctx.executable._kotlinc_jvm,
        arguments = [args],
        inputs = depset(common_srcs + srcs, transitive = [classpath]),
        outputs = [jar],
        mnemonic = "KotlinMppJvm",
        progress_message = "Compiling Kotlin/JVM %{label}",
        tools = [plugins],
        execution_requirements = WORKER_REQUIREMENTS,
    )
    return jar, JavaInfo(
        output_jar = jar,
        # Not an ijar: ijar strips the bodies of Kotlin inline functions.
        compile_jar = jar,
        deps = deps,
        exports = exports,
    )

def _compile_js(ctx, common_srcs, dep_klibs):
    srcs = unpack_srcjars(ctx, ctx.files.js_srcs, "js")
    klib = ctx.actions.declare_file(ctx.label.name + ".js.klib")

    args = new_args(ctx, use_always = True)
    args.add("-Xir-produce-klib-file")
    args.add("-ir-output-dir", klib.dirname)
    args.add("-ir-output-name", klib.basename[:-len(".klib")])
    args.add("-Xir-module-name=" + module_name(ctx))
    args.add_joined("-libraries", dep_klibs, join_with = ctx.configuration.host_path_separator)
    args.add_all(ctx.attr.kotlinc_opts)
    plugins = add_plugins(ctx, args)
    add_sources(args, "js", common_srcs, srcs)

    ctx.actions.run(
        executable = ctx.executable._kotlinc_js,
        arguments = [RELATIVE_PATHS, args],
        inputs = depset(common_srcs + srcs, transitive = [dep_klibs]),
        outputs = [klib],
        mnemonic = "KotlinMppJs",
        progress_message = "Compiling Kotlin/JS %{label}",
        tools = [plugins],
        execution_requirements = WORKER_REQUIREMENTS,
    )
    return klib

def _kt_mpp_library_impl(ctx):
    platforms = ctx.attr.platforms
    if not platforms:
        fail("platforms must not be empty")
    for p in platforms:
        if p not in _PLATFORMS:
            fail("unknown platform %r, expected one of %s" % (p, _PLATFORMS))
        for d in ctx.attr.deps:
            if p not in d[KtMppInfo].platforms:
                scope = ", or not for this target platform" if p == "native" else ""
                fail("%s targets %s but its dependency %s does not%s" % (ctx.label, p, d.label, scope))
    for p, srcs in {"js": ctx.files.js_srcs, "jvm": ctx.files.jvm_srcs, "native": ctx.files.native_srcs}.items():
        if srcs and p not in platforms:
            fail("%s_srcs is set but platforms does not include %r" % (p, p))
        if p in platforms and not srcs and not ctx.files.common_srcs:
            fail("no sources for platform %r" % p)

    common_srcs = unpack_srcjars(ctx, ctx.files.common_srcs, "common")
    providers = []
    groups = {}
    js_klib = None
    js_klibs = depset()

    if "jvm" in platforms:
        jar, java_info = _compile_jvm(ctx, common_srcs)
        providers.append(java_info)
        groups["jvm"] = depset([jar])
    if "js" in platforms:
        dep_klibs = depset(
            ctx.files._stdlib_js,
            transitive = [d[KtMppInfo].transitive_js_klibs for d in ctx.attr.deps],
        )
        js_klib = _compile_js(ctx, common_srcs, dep_klibs)
        js_klibs = depset([js_klib], transitive = [dep_klibs])
        groups["js"] = depset([js_klib])
    if "native" in platforms:
        native_info = compile_native(
            ctx,
            srcs = unpack_srcjars(ctx, ctx.files.native_srcs, "native"),
            deps = [d[KtNativeInfo] for d in ctx.attr.deps + ctx.attr.native_deps],
            common_srcs = common_srcs,
        )
        providers.append(native_info)
        groups["native"] = depset([native_info.klib])

    return providers + [
        DefaultInfo(files = depset(transitive = groups.values())),
        KtMppInfo(platforms = platforms, js_klib = js_klib, transitive_js_klibs = js_klibs),
        OutputGroupInfo(**groups),
    ]

kt_mpp_library = rule(
    implementation = _kt_mpp_library_impl,
    doc = """A Kotlin library compiled once per platform from shared and platform sources.

`expect` declarations in `common_srcs` are matched with `actual` declarations in `<platform>_srcs`.
Targets including `jvm` provide JavaInfo, so java_* and rules_kotlin targets can depend on them.
Targets including `native` are compiled for the build's target platform and provide KtNativeInfo, so kt_native_*
targets can depend on them.
Build a single platform with `--output_groups=jvm`, `--output_groups=js` or `--output_groups=native`.""",
    attrs = KONAN_LAUNCHER_ATTR | PLUGIN_ATTR | SRCJAR_ATTR | {
        "common_srcs": attr.label_list(allow_files = SOURCE_FILES),
        "deps": attr.label_list(providers = [KtMppInfo], doc = "Multiplatform dependencies."),
        "js_srcs": attr.label_list(allow_files = SOURCE_FILES),
        "jvm_deps": attr.label_list(providers = [JavaInfo], doc = "JVM-only dependencies."),
        "jvm_exports": attr.label_list(
            doc = "JVM-only dependencies that targets depending on this one can use too.",
            providers = [JavaInfo],
        ),
        "jvm_srcs": attr.label_list(allow_files = SOURCE_FILES),
        "jvm_target": attr.string(default = "17"),
        "kotlinc_opts": attr.string_list(doc = "Extra flags for every platform's compiler."),
        "module_name": attr.string(doc = "The module name. Derived from the label by default."),
        "native_deps": attr.label_list(
            doc = "Native-only dependencies. Use `select()` for dependencies that differ by OS.",
            providers = [KtNativeInfo],
        ),
        "native_srcs": attr.label_list(allow_files = SOURCE_FILES),
        "platforms": attr.string_list(default = _DEFAULT_PLATFORMS, doc = "Any of `jvm`, `js` and `native`."),
        "_kotlinc_js": attr.label(default = ":kotlinc_js", executable = True, cfg = "exec"),
        "_kotlinc_jvm": attr.label(default = ":kotlinc_jvm", executable = True, cfg = "exec"),
        "_stdlib_js": attr.label(default = "@kotlin_mpp_compiler//:stdlib_js"),
        "_stdlib_jvm": attr.label(default = "@kotlin_mpp_compiler//:stdlib_jvm", providers = [JavaInfo]),
    },
    fragments = ["java"],
    toolchains = [config_common.toolchain_type(NATIVE_TOOLCHAIN_TYPE, mandatory = False)],
)

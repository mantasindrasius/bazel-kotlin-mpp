"""The Kotlin/Native toolchain rule."""

load("@rules_java//java/common:java_common.bzl", "java_common")
load(":targets.bzl", "KONAN_DEPS", "KONAN_TARGETS")

def _kt_native_toolchain_impl(ctx):
    java = ctx.attr._java_runtime[java_common.JavaRuntimeInfo]
    dirs = {name: "%s/%s" % (dep.label.workspace_root, name) for dep, name in ctx.attr.deps.items()}
    return [platform_common.ToolchainInfo(
        can_link = ctx.attr.can_link,
        can_run = ctx.attr.can_run,
        compile_files = depset(ctx.files.compiler + ctx.files.platform_klibs, transitive = [java.files]),
        emulator = ctx.file.emulator,
        java = java.java_executable_exec_path,
        konan_home = ctx.attr.compiler.label.workspace_root,
        link_dirs = dirs,
        link_files = depset(ctx.files.cache + ctx.files.deps),
        sysroot_files = depset(ctx.files.sysroot),
        sysroot_path = ctx.attr.sysroot_path,
        target = ctx.attr.target,
    )]

kt_native_toolchain = rule(
    implementation = _kt_native_toolchain_impl,
    doc = "A Kotlin/Native compiler for one target.",
    attrs = {
        "cache": attr.label(mandatory = True),
        "can_link": attr.bool(mandatory = True, doc = "Whether this host can link programs for the target."),
        "can_run": attr.bool(mandatory = True, doc = "Whether this host can run programs of the target, if need be with `emulator`."),
        "compiler": attr.label(mandatory = True),
        "deps": attr.label_keyed_string_dict(doc = "Archives needed to link, with the directory name the compiler looks for."),
        "emulator": attr.label(allow_single_file = True, doc = "Runs the target's programs on the host."),
        "platform_klibs": attr.label(mandatory = True),
        "sysroot": attr.label(doc = "The target's system libraries, for the emulator."),
        "sysroot_path": attr.string(doc = "The sysroot's path in the runfiles tree."),
        "target": attr.string(mandatory = True, doc = "The compiler's name of the target."),
        "_java_runtime": attr.label(
            cfg = "exec",
            default = "@bazel_tools//tools/jdk:current_java_runtime",
            providers = [java_common.JavaRuntimeInfo],
        ),
    },
)

def kt_native_toolchains(name):
    """Declares a toolchain for every target. Its archives are fetched only when it is used.

    Args:
        name: prefix of the toolchain names, which are `<name>_<target>`.
    """
    dist = "@kotlin_native_dist//:"
    for target, info in KONAN_TARGETS.items():
        gcc = "gcc_" + target
        emulator = info.emulator
        kt_native_toolchain(
            name = "%s_%s" % (name, target),
            cache = dist + "cache_" + target,
            can_link = info.can_link,
            can_run = info.can_run,
            compiler = dist + "compiler",
            emulator = "@kotlin_native_%s//:%s/%s" % (emulator[0], KONAN_DEPS[emulator[0]].dir, emulator[1]) if emulator else None,
            platform_klibs = dist + "platform_" + target,
            sysroot = "@kotlin_native_%s//:sysroot" % gcc if emulator else None,
            sysroot_path = "%s/%s" % (KONAN_DEPS[gcc].dir, info.sysroot) if emulator else "",
            tags = ["manual"],
            target = target,
            visibility = ["//visibility:public"],
            deps = {"@kotlin_native_%s//:files" % d: KONAN_DEPS[d].dir for d in info.deps},
        )

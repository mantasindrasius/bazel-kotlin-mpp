"""The Kotlin/Native compile and link actions."""

load("//kotlin_mpp/private:common.bzl", "add_sources", "module_name", "new_args")
load("//kotlin_mpp/private:providers.bzl", "KtNativeInfo")

NATIVE_TOOLCHAIN_TYPE = str(Label("//kotlin_mpp/toolchains:native_toolchain_type"))

KONANC_ATTR = {
    "_konanc": attr.label(
        allow_single_file = True,
        cfg = "exec",
        default = "//kotlin_mpp/private/native:konanc.sh",
        executable = True,
    ),
}

def _run(ctx, toolchain, args, inputs, output, link, mnemonic, message):
    wrapper = ctx.actions.args()
    wrapper.add(toolchain.java)
    wrapper.add(toolchain.konan_home)
    if link:
        wrapper.add_all(["%s=%s" % item for item in toolchain.link_dirs.items()])
    wrapper.add("--")
    ctx.actions.run(
        executable = ctx.executable._konanc,
        arguments = [wrapper, args],
        inputs = depset(transitive = [inputs, toolchain.compile_files] + ([toolchain.link_files] if link else [])),
        outputs = [output],
        mnemonic = mnemonic,
        progress_message = message,
        toolchain = NATIVE_TOOLCHAIN_TYPE,
    )

def native_toolchain(ctx):
    toolchain = ctx.toolchains[NATIVE_TOOLCHAIN_TYPE]
    if not toolchain:
        fail("%s targets native, but no Kotlin/Native toolchain builds for this target platform on this host" % ctx.label)
    return toolchain

def compile_native(ctx, srcs, deps, common_srcs = [], associates = []):
    """Compiles sources to a klib for the target platform.

    Args:
        ctx: the rule context.
        srcs: platform source files.
        deps: list of KtNativeInfo.
        common_srcs: source files shared with other platforms.
        associates: list of KtNativeInfo whose internal declarations are visible.

    Returns:
        The KtNativeInfo of the new klib.
    """
    toolchain = native_toolchain(ctx)
    klib = ctx.actions.declare_file("%s.%s.klib" % (ctx.label.name, toolchain.target))
    dep_klibs = depset(transitive = [d.transitive_klibs for d in associates + deps])

    args = new_args(ctx)
    args.add("-target", toolchain.target)
    args.add("-produce", "library")
    args.add("-module-name", module_name(ctx))
    args.add("-output", klib)
    args.add_all(dep_klibs, before_each = "-library")
    args.add_joined("-friend-modules", [a.klib for a in associates], join_with = ctx.configuration.host_path_separator)
    args.add_all(ctx.attr.kotlinc_opts)
    add_sources(args, "native", common_srcs, srcs)

    _run(
        ctx,
        toolchain,
        args,
        inputs = depset(common_srcs + srcs, transitive = [dep_klibs]),
        output = klib,
        link = False,
        mnemonic = "KotlinNativeCompile",
        message = "Compiling Kotlin/Native (%s) %%{label}" % toolchain.target,
    )
    return KtNativeInfo(
        klib = klib,
        target = toolchain.target,
        transitive_klibs = depset([klib], transitive = [dep_klibs]),
    )

def link_native(ctx, info, name, extra_args = []):
    """Links a klib and its dependencies into a program for the target platform.

    Args:
        ctx: the rule context.
        info: KtNativeInfo of the klib that holds main() or the tests.
        name: the program's file name, without extension.
        extra_args: more compiler flags.

    Returns:
        The program's File.
    """
    toolchain = native_toolchain(ctx)
    if not toolchain.can_link:
        fail("%s: this host can compile libraries for %s but cannot link programs for it" % (ctx.label, toolchain.target))
    program = ctx.actions.declare_file(name + (".exe" if toolchain.target.startswith("mingw") else ".kexe"))

    args = new_args(ctx)
    args.add("-target", toolchain.target)
    args.add("-produce", "program")
    args.add("-output", program)
    args.add("-Xinclude=" + info.klib.path)
    args.add_all(info.transitive_klibs, before_each = "-library")
    mode = ctx.var["COMPILATION_MODE"]
    if mode == "opt":
        args.add("-opt")
    elif mode == "dbg":
        args.add("-g")
    args.add_all(extra_args)

    _run(
        ctx,
        toolchain,
        args,
        inputs = info.transitive_klibs,
        output = program,
        link = True,
        mnemonic = "KotlinNativeLink",
        message = "Linking Kotlin/Native (%s) %%{label}" % toolchain.target,
    )
    return program

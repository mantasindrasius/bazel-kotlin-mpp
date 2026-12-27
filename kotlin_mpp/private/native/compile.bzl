"""The Kotlin/Native compile and link actions."""

load("@rules_java//java/common:java_info.bzl", "JavaInfo")
load("//kotlin_mpp/private:common.bzl", "RELATIVE_PATHS", "WORKER_REQUIREMENTS", "add_sources", "module_name", "new_args")
load("//kotlin_mpp/private:plugin.bzl", "add_plugins")
load("//kotlin_mpp/private:providers.bzl", "KtNativeInfo")

NATIVE_TOOLCHAIN_TYPE = str(Label("//kotlin_mpp/toolchains:native_toolchain_type"))

KONAN_LAUNCHER_ATTR = {
    "_konan_launcher": attr.label(
        cfg = "exec",
        default = "//kotlin_mpp/private/native:konan_launcher",
        providers = [JavaInfo],
    ),
}

def _run(ctx, toolchain, args, inputs, outputs, link, mnemonic, message, tool = "konanc", plugins = depset(), worker = False):
    launcher = ctx.attr._konan_launcher[JavaInfo].transitive_runtime_jars
    compiler = toolchain.konan_home + "/konan/lib/kotlin-native-compiler-embeddable.jar"

    # The same JVM options as run_konan of the distribution.
    wrapper = ctx.actions.args()
    wrapper.add_all(["-ea", "-Xmx3G", "-XX:TieredStopAtLevel=1", "-Dfile.encoding=UTF-8"])
    wrapper.add("-cp")
    wrapper.add_joined([compiler] + launcher.to_list(), join_with = ctx.configuration.host_path_separator)
    wrapper.add("KonanLauncher")
    wrapper.add(tool)
    wrapper.add(toolchain.konan_home)
    if link:
        wrapper.add_all(["%s=%s" % item for item in toolchain.link_dirs.items()])
    wrapper.add("--")
    if worker:
        wrapper.add(RELATIVE_PATHS)
    ctx.actions.run(
        executable = toolchain.java,
        arguments = [wrapper, args],
        inputs = depset(transitive = [inputs] + ([toolchain.link_files] if link else [])),
        # Bazel uses a worker only for an action that says which files are its tools.
        tools = [launcher, toolchain.compile_files, plugins],
        outputs = outputs,
        env = {"LIBCLANG_DISABLE_CRASH_RECOVERY": "1"},
        execution_requirements = WORKER_REQUIREMENTS if worker else {},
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

    args = new_args(ctx, use_always = True)
    args.add("-target", toolchain.target)
    args.add("-produce", "library")
    args.add("-module-name", module_name(ctx))
    args.add("-output", klib)
    args.add_all(dep_klibs, before_each = "-library")
    args.add_joined("-friend-modules", [a.klib for a in associates], join_with = ctx.configuration.host_path_separator)
    args.add_all(ctx.attr.kotlinc_opts)
    plugins = add_plugins(ctx, args)
    add_sources(args, "native", common_srcs, srcs)

    _run(
        ctx,
        toolchain,
        args,
        inputs = depset(common_srcs + srcs, transitive = [dep_klibs]),
        outputs = [klib],
        link = False,
        mnemonic = "KotlinNativeCompile",
        message = "Compiling Kotlin/Native (%s) %%{label}" % toolchain.target,
        plugins = plugins,
        worker = True,
    )
    return KtNativeInfo(
        klib = klib,
        target = toolchain.target,
        transitive_klibs = depset([klib], transitive = [dep_klibs]),
    )

def _program_file(target, name):
    return name + (".exe" if target.startswith("mingw") else ".kexe")

def _shared_library_file(target, name):
    if target.startswith("mingw"):
        return name + ".dll"
    return "lib%s.%s" % (name, "dylib" if target.startswith("macos") else "so")

def _link(ctx, info, output, produce, extra_args, extra_outputs = []):
    toolchain = native_toolchain(ctx)
    if not toolchain.can_link:
        fail("%s: this host can compile libraries for %s but cannot link programs for it" % (ctx.label, toolchain.target))

    args = new_args(ctx)
    args.add("-target", toolchain.target)
    args.add("-produce", produce)
    args.add_all("-output", [output], expand_directories = False)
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
        outputs = [output] + extra_outputs,
        link = True,
        mnemonic = "KotlinNativeLink",
        message = "Linking Kotlin/Native (%s) %%{label}" % toolchain.target,
    )
    return output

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
    program = ctx.actions.declare_file(_program_file(native_toolchain(ctx).target, name))
    return _link(ctx, info, program, "program", extra_args)

def link_native_shared(ctx, info, name, extra_args = []):
    """Links a klib and its dependencies into a shared library for the target platform.

    Args:
        ctx: the rule context.
        info: KtNativeInfo of the klib whose public declarations the library exports.
        name: the library's name, as in `System.loadLibrary(name)`.
        extra_args: more compiler flags.

    Returns:
        The library's File and the File of its C header.
    """
    target = native_toolchain(ctx).target
    directory = ctx.label.name + ".shared/"
    library = ctx.actions.declare_file(directory + _shared_library_file(target, name))
    header = ctx.actions.declare_file(directory + library.basename[:-len(library.extension) - 1] + "_api.h")
    if target.startswith("android"):
        # - defs: a missing symbol fails here. Otherwise the app fails, when it loads the library.
        # - Devices with memory pages of 16 KB refuse libraries that are aligned for less.
        extra_args = ["-linker-options", "-Wl,-z,defs -Wl,-z,max-page-size=16384"] + extra_args
    _link(ctx, info, library, "dynamic", extra_args, extra_outputs = [header])
    return library, header

def link_native_framework(ctx, info, name, static, extra_args = []):
    """Links a klib and its dependencies into an Apple framework for the target platform.

    Args:
        ctx: the rule context.
        info: KtNativeInfo of the klib whose public declarations the framework exports.
        name: the framework's name, which Swift imports.
        static: whether the framework holds a static library.
        extra_args: more compiler flags.

    Returns:
        The framework's directory, a File.
    """
    target = native_toolchain(ctx).target
    if not target.startswith(("ios", "macos")):
        fail("%s: a framework needs an Apple platform, not %s" % (ctx.label, target))
    framework = ctx.actions.declare_directory("%s.frameworks/%s.framework" % (ctx.label.name, name))
    if static:
        extra_args = ["-Xstatic-framework"] + extra_args
    return _link(ctx, info, framework, "framework", extra_args)

def generate_cinterop(ctx, headers, compilation_context, static_libraries, linkopts, deps):
    """Generates a klib with Kotlin bindings for C headers.

    Args:
        ctx: the rule context.
        headers: list of the header Files to bind.
        compilation_context: the CcCompilationContext to read the headers with.
        static_libraries: list of archives to embed. They must be in one directory.
        linkopts: linker flags for the programs that use the klib.
        deps: list of KtNativeInfo whose types the headers use.

    Returns:
        The KtNativeInfo of the new klib.
    """
    toolchain = native_toolchain(ctx)
    if not toolchain.can_link:
        fail("%s: this host cannot generate C bindings for %s" % (ctx.label, toolchain.target))
    klib = ctx.actions.declare_file("%s.%s.klib" % (ctx.label.name, toolchain.target))
    dep_klibs = depset(transitive = [d.transitive_klibs for d in deps])

    # The filter keeps declarations of included headers, such as the C library's, out of the bindings.
    definition = ctx.actions.declare_file(ctx.label.name + ".def")
    paths = " ".join([h.path for h in headers])
    lines = ["headers = " + paths, "headerFilter = " + paths, "package = " + ctx.attr.package_name]
    if linkopts:
        # cinterop ignores linker flags on its command line.
        lines.append("linkerOpts = " + " ".join(linkopts))
    ctx.actions.write(definition, "\n".join(lines) + "\n")

    # cinterop reads no parameter files.
    args = ctx.actions.args()
    args.add("-target", toolchain.target)
    args.add("-def", definition)
    args.add("-output", klib)
    args.add("-Xmodule-name", module_name(ctx))
    args.add_all(dep_klibs, before_each = "-library")
    args.add_all(["-I."] + ["-D" + d for d in compilation_context.defines.to_list()] + ctx.attr.copts, before_each = "-compiler-option")
    for flag, dirs in [
        ("-iquote", compilation_context.quote_includes),
        ("-I", compilation_context.includes),
        ("-isystem", compilation_context.system_includes),
        ("-isystem", compilation_context.external_includes),
    ]:
        args.add_all(dirs, before_each = "-compiler-option", format_each = flag + "%s")
    for library in static_libraries:
        args.add("-staticLibrary", library.basename)
    if static_libraries:
        args.add("-libraryPath", static_libraries[0].dirname)

    _run(
        ctx,
        toolchain,
        args,
        inputs = depset([definition] + headers + static_libraries, transitive = [dep_klibs, compilation_context.headers]),
        outputs = [klib],
        link = True,
        mnemonic = "KotlinNativeCinterop",
        message = "Generating C bindings (%s) %%{label}" % toolchain.target,
        tool = "cinterop",
    )
    return KtNativeInfo(
        klib = klib,
        target = toolchain.target,
        transitive_klibs = depset([klib], transitive = [dep_klibs]),
    )

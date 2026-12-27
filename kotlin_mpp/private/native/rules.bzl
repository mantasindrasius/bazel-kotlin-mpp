"""The kt_native_* rules."""

load("//kotlin_mpp/private:common.bzl", "SOURCE_FILES", "SRCJAR_ATTR", "unpack_srcjars")
load("//kotlin_mpp/private:plugin.bzl", "PLUGIN_ATTR")
load("//kotlin_mpp/private:providers.bzl", "KtNativeInfo", "KtNativeSharedLibraryInfo")
load(":compile.bzl", "KONAN_LAUNCHER_ATTR", "NATIVE_TOOLCHAIN_TYPE", "compile_native", "link_native", "link_native_framework", "link_native_shared", "native_toolchain")

_COMMON_ATTRS = KONAN_LAUNCHER_ATTR | PLUGIN_ATTR | SRCJAR_ATTR | {
    "associates": attr.label_list(
        doc = "Dependencies whose `internal` declarations are visible, e.g. the library a test covers.",
        providers = [KtNativeInfo],
    ),
    "data": attr.label_list(allow_files = True, doc = "Files needed at run time."),
    "deps": attr.label_list(
        doc = "Libraries to compile and link against. Use `select()` for dependencies that differ by OS.",
        providers = [KtNativeInfo],
    ),
    "kotlinc_opts": attr.string_list(doc = "Extra flags for compiling the sources."),
    "module_name": attr.string(doc = "The module name. Derived from the label by default."),
    "srcs": attr.label_list(allow_files = SOURCE_FILES),
}

_LINKED_ATTRS = _COMMON_ATTRS | {
    "platform": attr.label(
        doc = "The platform to build for, e.g. `@rules_kotlin_mpp//kotlin_mpp/platforms:mingw_x64`. " +
              "The default is the one of the build (`--platforms`). It applies to all dependencies too.",
    ),
}

_RUNNABLE_ATTRS = _LINKED_ATTRS | {
    "env": attr.string_dict(doc = "Environment variables for `bazel run` and `bazel test`."),
}

def _platform_transition_impl(settings, attr):
    platforms = settings["//command_line_option:platforms"]
    return {"//command_line_option:platforms": [attr.platform] if attr.platform else platforms}

_platform_transition = transition(
    implementation = _platform_transition_impl,
    inputs = ["//command_line_option:platforms"],
    outputs = ["//command_line_option:platforms"],
)

def _infos(targets):
    return [t[KtNativeInfo] for t in targets]

def _runfiles(ctx, files = [], transitive_files = None):
    return ctx.runfiles(files = files + ctx.files.data, transitive_files = transitive_files).merge_all([
        t[DefaultInfo].default_runfiles
        for t in ctx.attr.deps + ctx.attr.associates + ctx.attr.data
    ])

def _kt_native_library_impl(ctx):
    if not ctx.files.srcs and not ctx.files.common_srcs:
        fail("%s has no sources" % ctx.label)
    info = compile_native(
        ctx,
        srcs = unpack_srcjars(ctx, ctx.files.srcs, "srcs"),
        deps = _infos(ctx.attr.deps),
        common_srcs = unpack_srcjars(ctx, ctx.files.common_srcs, "common"),
        associates = _infos(ctx.attr.associates),
    )
    return [info, DefaultInfo(files = depset([info.klib]), runfiles = _runfiles(ctx))]

kt_native_library = rule(
    implementation = _kt_native_library_impl,
    doc = "Compiles Kotlin sources to a klib for the target platform.",
    attrs = _COMMON_ATTRS | {
        "common_srcs": attr.label_list(
            allow_files = SOURCE_FILES,
            doc = "Sources with `expect` declarations, which `srcs` implements.",
        ),
    },
    provides = [KtNativeInfo],
    toolchains = [NATIVE_TOOLCHAIN_TYPE],
)

def _main_info(ctx, holds):
    """Returns the library to link: the one compiled from srcs, or else the only dependency."""
    if ctx.files.srcs:
        return compile_native(
            ctx,
            unpack_srcjars(ctx, ctx.files.srcs, "srcs"),
            _infos(ctx.attr.deps),
            associates = _infos(ctx.attr.associates),
        )
    if len(ctx.attr.deps) != 1:
        fail("%s: without srcs, deps must be the one library that holds %s" % (ctx.label, holds))
    return ctx.attr.deps[0][KtNativeInfo]

def _kt_native_binary_impl(ctx):
    info = _main_info(ctx, "main()")
    entry = ["-entry", ctx.attr.entry_point] if ctx.attr.entry_point else []
    program = link_native(ctx, info, ctx.label.name, entry + ctx.attr.linkopts)
    return [
        DefaultInfo(executable = program, files = depset([program]), runfiles = _runfiles(ctx, [program])),
        RunEnvironmentInfo(environment = ctx.attr.env),
    ]

kt_native_binary = rule(
    implementation = _kt_native_binary_impl,
    doc = "Links a program for the target platform, or for `platform`.",
    attrs = _RUNNABLE_ATTRS | {
        "entry_point": attr.string(doc = "The qualified name of the main function. `main` of the root package by default."),
        "linkopts": attr.string_list(doc = "Extra compiler flags for linking."),
    },
    cfg = _platform_transition,
    executable = True,
    toolchains = [NATIVE_TOOLCHAIN_TYPE],
)

def _kt_native_shared_library_impl(ctx):
    info = _main_info(ctx, "what to export")
    name = ctx.attr.library_name or ctx.label.name
    library, header = link_native_shared(ctx, info, name, ctx.attr.linkopts)
    return [
        DefaultInfo(files = depset([library]), runfiles = _runfiles(ctx, [library])),
        KtNativeSharedLibraryInfo(header = header, library = library, target = native_toolchain(ctx).target),
        OutputGroupInfo(header = depset([header])),
    ]

kt_native_shared_library = rule(
    implementation = _kt_native_shared_library_impl,
    doc = """Links a shared library for the target platform, or for `platform`.

It exports the public declarations of `srcs`, or of the only library in `deps`, to C, and functions marked with
`@CName` under that name. A JVM loads it with `System.loadLibrary`. `--output_groups=header` builds its C header.""",
    attrs = _LINKED_ATTRS | {
        "library_name": attr.string(doc = "The name to load the library by, without `lib` and the extension. The target's name by default."),
        "linkopts": attr.string_list(doc = "Extra compiler flags for linking."),
    },
    cfg = _platform_transition,
    provides = [KtNativeSharedLibraryInfo],
    toolchains = [NATIVE_TOOLCHAIN_TYPE],
)

def _kt_native_framework_impl(ctx):
    info = _main_info(ctx, "what to export")
    name = ctx.attr.framework_name or ctx.label.name
    linkopts = ctx.attr.linkopts
    if ctx.attr.bundle_id:
        linkopts = ["-Xbinary=bundleId=" + ctx.attr.bundle_id] + linkopts
    framework = link_native_framework(ctx, info, name, ctx.attr.static, linkopts)
    return [DefaultInfo(files = depset([framework]), runfiles = _runfiles(ctx, [framework]))]

kt_native_framework = rule(
    implementation = _kt_native_framework_impl,
    doc = """Links an Apple framework for the target platform, or for `platform`. It needs a Mac.

Swift and Objective-C import it and call the public declarations of `srcs`, or of the only library in `deps`.""",
    attrs = _LINKED_ATTRS | {
        "bundle_id": attr.string(doc = "The bundle identifier in the framework's Info.plist. Derived by the compiler by default."),
        "framework_name": attr.string(doc = "The name that Swift imports. The target's name by default."),
        "linkopts": attr.string_list(doc = "Extra compiler flags for linking."),
        "static": attr.bool(
            default = True,
            doc = "Whether to make a static framework, which becomes part of the app. A dynamic one must be embedded in it.",
        ),
    },
    cfg = _platform_transition,
    toolchains = [NATIVE_TOOLCHAIN_TYPE],
)

def _kt_native_test_impl(ctx):
    toolchain = native_toolchain(ctx)
    info = compile_native(ctx, ctx.files.srcs, _infos(ctx.attr.deps), associates = _infos(ctx.attr.associates))
    program = link_native(ctx, info, ctx.label.name, ["-generate-test-runner"])

    command = 'exec "%s"' % program.short_path
    files = [program]
    if toolchain.emulator:
        files.append(toolchain.emulator)
        gcc_root = toolchain.sysroot_files.to_list()[0].short_path.split("/" + toolchain.sysroot_path)[0]
        sysroot = "%s/%s" % (gcc_root, toolchain.sysroot_path)
        words = [toolchain.emulator.short_path, "-L", sysroot]
        command = "exec " + " ".join(['"%s"' % w for w in words + [program.short_path]])
    elif toolchain.simulator:
        files.append(toolchain.simulator)
        command = 'exec "%s" "%s"' % (toolchain.simulator.short_path, program.short_path)
    elif not toolchain.can_run:
        command = 'echo "Cannot run a %s test on this host." >&2 && exit 1 #' % toolchain.target

    # A Windows program runs on a Windows host, which needs no emulator but cannot run a shell script.
    batch = toolchain.can_run and toolchain.target.startswith("mingw")
    launcher = ctx.actions.declare_file(ctx.label.name + (".bat" if batch else ""))
    ctx.actions.expand_template(
        template = ctx.file._batch_launcher if batch else ctx.file._launcher,
        output = launcher,
        substitutions = {"%{command}": command, "%{program}": program.basename},
        is_executable = True,
    )
    providers = [
        DefaultInfo(executable = launcher, runfiles = _runfiles(ctx, files, toolchain.sysroot_files)),
        RunEnvironmentInfo(environment = ctx.attr.env),
    ]
    if toolchain.simulator:
        # The simulator is a service of the Mac, which cannot see into a sandbox.
        providers.append(testing.ExecutionInfo({"no-sandbox": "1"}))
    return providers

kt_native_test = rule(
    implementation = _kt_native_test_impl,
    doc = "Runs the `kotlin.test` tests in `srcs` on the target platform, under an emulator when there is one.",
    attrs = _RUNNABLE_ATTRS | {
        "_batch_launcher": attr.label(
            allow_single_file = True,
            default = "//kotlin_mpp/private/native:test_launcher.bat.tpl",
        ),
        "_launcher": attr.label(
            allow_single_file = True,
            default = "//kotlin_mpp/private/native:test_launcher.sh.tpl",
        ),
    },
    cfg = _platform_transition,
    # Run the test where the toolchain runs, which has the emulator, and not on a machine of the target platform.
    exec_groups = {"test": exec_group(toolchains = [NATIVE_TOOLCHAIN_TYPE])},
    test = True,
    toolchains = [NATIVE_TOOLCHAIN_TYPE],
)

def _kt_native_import_impl(ctx):
    klib = ctx.file.klib
    transitive = depset([klib], transitive = [d.transitive_klibs for d in _infos(ctx.attr.deps)])
    return [
        DefaultInfo(files = depset([klib])),
        KtNativeInfo(klib = klib, target = None, transitive_klibs = transitive),
    ]

kt_native_import = rule(
    implementation = _kt_native_import_impl,
    doc = "Makes a prebuilt klib available as a dependency.",
    attrs = {
        "deps": attr.label_list(providers = [KtNativeInfo]),
        "klib": attr.label(
            allow_single_file = [".klib"],
            doc = "The klib. A klib is built for one target, so use `select()` to support several.",
            mandatory = True,
        ),
    },
    provides = [KtNativeInfo],
)

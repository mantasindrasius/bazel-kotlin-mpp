"""Compiler argument helpers shared by all platforms."""

SOURCE_FILES = [".kt", ".srcjar"]

SRCJAR_ATTR = {
    "_zipper": attr.label(default = "@bazel_tools//tools/zip:zipper", executable = True, cfg = "exec"),
}

def module_name(ctx):
    """The module name: the module_name attribute, or one derived from the label."""
    if getattr(ctx.attr, "module_name", ""):
        return ctx.attr.module_name
    return "_".join([p for p in [ctx.label.package.replace("/", "_"), ctx.label.name] if p])

# A klib names its source files. Without this it has their absolute paths, which differ between machines and sandboxes.
# An argument before the param file, where the launcher of the compiler puts in the directory.
RELATIVE_PATHS = "-Xklib-relative-path-base=%working_directory%"

# Persistent workers read each request's arguments from the param file, so an action on a worker always writes one.
WORKER_REQUIREMENTS = {
    "requires-worker-protocol": "json",
    "supports-workers": "1",
}

def new_args(ctx, use_always = False):
    args = ctx.actions.args()
    args.set_param_file_format("multiline")
    args.use_param_file("@%s", use_always = use_always)
    return args

def unpack_srcjars(ctx, srcs, group):
    """Replaces each .srcjar with a directory of its files, for `add_sources`.

    Args:
        ctx: the rule context. The rule needs `SRCJAR_ATTR`.
        srcs: source files and .srcjar files.
        group: a name for this list of sources, unique in the target.

    Returns:
        The list of files and directories to compile.
    """
    result = []
    for i, src in enumerate(srcs):
        if src.extension != "srcjar":
            result.append(src)
            continue
        directory = ctx.actions.declare_directory("%s.srcjars/%s_%d" % (ctx.label.name, group, i))
        args = ctx.actions.args()
        args.add("x", src)
        args.add_all("-d", [directory], expand_directories = False)
        ctx.actions.run(
            executable = ctx.executable._zipper,
            arguments = [args],
            inputs = [src],
            outputs = [directory],
            mnemonic = "KotlinMppUnpackSrcjar",
            progress_message = "Unpacking %{input}",
        )
        result.append(directory)
    return result

def _kotlin_file(file):
    return file.path if file.extension == "kt" else None

def add_sources(args, platform, common_srcs, platform_srcs):
    """Adds sources, modelling the platform fragment as a refinement of common.

    Args:
        args: the compiler's Args.
        platform: the platform fragment's name, e.g. `jvm`.
        common_srcs: source files shared by all platforms, or directories of them.
        platform_srcs: source files of this platform only, or directories of them.
    """
    if common_srcs:
        args.add("-Xmulti-platform")
        args.add("-Xfragments=common," + platform)
        args.add("-Xfragment-refines=%s:common" % platform)
        args.add_all(common_srcs, map_each = _kotlin_file, format_each = "-Xfragment-sources=common:%s")
        args.add_all(platform_srcs, map_each = _kotlin_file, format_each = "-Xfragment-sources=%s:%%s" % platform)
    args.add_all(common_srcs, map_each = _kotlin_file)
    args.add_all(platform_srcs, map_each = _kotlin_file)

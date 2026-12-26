"""Compiler argument helpers shared by all platforms."""

def module_name(ctx):
    """The module name: the module_name attribute, or one derived from the label."""
    if getattr(ctx.attr, "module_name", ""):
        return ctx.attr.module_name
    return "_".join([p for p in [ctx.label.package.replace("/", "_"), ctx.label.name] if p])

def new_args(ctx):
    args = ctx.actions.args()
    args.set_param_file_format("multiline")
    args.use_param_file("@%s")
    return args

def add_sources(args, platform, common_srcs, platform_srcs):
    """Adds sources, modelling the platform fragment as a refinement of common.

    Args:
        args: the compiler's Args.
        platform: the platform fragment's name, e.g. `jvm`.
        common_srcs: source files shared by all platforms.
        platform_srcs: source files of this platform only.
    """
    if common_srcs:
        args.add("-Xmulti-platform")
        args.add("-Xfragments=common," + platform)
        args.add("-Xfragment-refines=%s:common" % platform)
        args.add_all(common_srcs, format_each = "-Xfragment-sources=common:%s")
        args.add_all(platform_srcs, format_each = "-Xfragment-sources=%s:%%s" % platform)
    args.add_all(common_srcs)
    args.add_all(platform_srcs)

"""Makes a downloaded program usable where Bazel expects an executable target."""

def _prebuilt_tool_impl(ctx):
    program = ctx.actions.declare_file(ctx.label.name + ".exe")
    ctx.actions.symlink(output = program, target_file = ctx.file.src, is_executable = True)
    return [DefaultInfo(executable = program, files = depset([program]))]

prebuilt_tool = rule(
    implementation = _prebuilt_tool_impl,
    attrs = {"src": attr.label(allow_single_file = True, mandatory = True)},
    executable = True,
)

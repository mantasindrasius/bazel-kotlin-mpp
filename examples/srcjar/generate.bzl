"""Stands in for a code generator: puts sources into a .srcjar."""

def _generated_srcjar_impl(ctx):
    srcjar = ctx.actions.declare_file(ctx.label.name + ".srcjar")
    args = ctx.actions.args()
    args.add("c", srcjar)
    args.add_all(ctx.files.srcs)
    ctx.actions.run(
        executable = ctx.executable._zipper,
        arguments = [args],
        inputs = ctx.files.srcs,
        outputs = [srcjar],
        mnemonic = "ExampleSrcjar",
    )
    return [DefaultInfo(files = depset([srcjar]))]

generated_srcjar = rule(
    implementation = _generated_srcjar_impl,
    attrs = {
        "srcs": attr.label_list(allow_files = [".kt"]),
        "_zipper": attr.label(default = "@bazel_tools//tools/zip:zipper", executable = True, cfg = "exec"),
    },
)

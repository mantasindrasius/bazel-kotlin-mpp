"""Generates Kotlin from .proto files with Square Wire."""

load("@protobuf//bazel/common:proto_info.bzl", "ProtoInfo")

def _import_path(file, proto_paths):
    """The path that an `import` statement uses for a .proto file."""
    best = ""
    for root in proto_paths:
        if root != "." and file.path.startswith(root + "/") and len(root) > len(best):
            best = root
    return file.path[len(best) + 1:] if best else file.path

def _wire_srcjar_impl(ctx):
    infos = [src[ProtoInfo] for src in ctx.attr.srcs]
    roots = depset(transitive = [i.transitive_proto_path for i in infos]).to_list()
    protos = depset(transitive = [i.transitive_sources for i in infos])

    # Wire reads every file below a --proto_path, so it gets a directory with only the declared ones.
    directory = ctx.label.name + "_protos"
    inputs = []
    for proto in protos.to_list():
        link = ctx.actions.declare_file("%s/%s" % (directory, _import_path(proto, roots)))
        ctx.actions.symlink(output = link, target_file = proto)
        inputs.append(link)
    proto_path = "/".join([p for p in [ctx.bin_dir.path, ctx.label.workspace_root, ctx.label.package, directory] if p])

    sources = ctx.actions.declare_directory(ctx.label.name + "_kt")
    args = ctx.actions.args()
    args.add(proto_path, format = "--proto_path=%s")
    args.add("--kotlin_rpc_role=" + ("client" if ctx.attr.grpc else "none"))
    args.add_all([sources], format_each = "--kotlin_out=%s", expand_directories = False)
    args.add_all([_import_path(f, roots) for i in infos for f in i.direct_sources])
    ctx.actions.run(
        executable = ctx.executable._wire,
        arguments = [args],
        inputs = inputs,
        outputs = [sources],
        mnemonic = "KotlinMppProtoWire",
        progress_message = "Generating Kotlin with Wire for %{label}",
    )

    srcjar = ctx.actions.declare_file(ctx.label.name + ".srcjar")
    srcjar_args = ctx.actions.args()
    srcjar_args.add("c", srcjar)
    srcjar_args.add_all([sources])
    srcjar_args.use_param_file("@%s")
    srcjar_args.set_param_file_format("multiline")
    ctx.actions.run(
        executable = ctx.executable._zipper,
        arguments = [srcjar_args],
        inputs = [sources],
        outputs = [srcjar],
        mnemonic = "KotlinMppProtoSrcjar",
    )
    return [DefaultInfo(files = depset([srcjar]))]

wire_srcjar = rule(
    implementation = _wire_srcjar_impl,
    attrs = {
        "grpc": attr.bool(doc = "Whether to generate clients for the services too."),
        "srcs": attr.label_list(mandatory = True, providers = [ProtoInfo]),
        "_wire": attr.label(default = ":wire_compiler", executable = True, cfg = "exec"),
        "_zipper": attr.label(default = "@bazel_tools//tools/zip:zipper", executable = True, cfg = "exec"),
    },
)

"""Generates sources from .proto files."""

load("@protobuf//bazel/common:proto_common.bzl", "proto_common")
load("@protobuf//bazel/common:proto_info.bzl", "ProtoInfo")
load("@protobuf//bazel/common:proto_lang_toolchain_info.bzl", "ProtoLangToolchainInfo")

def _proto_srcjar_impl(ctx):
    srcjars = []
    for i, dep in enumerate(ctx.attr.deps):
        srcjar = ctx.actions.declare_file("%s_%d.srcjar" % (ctx.label.name, i))
        proto_common.compile(
            actions = ctx.actions,
            generated_files = [srcjar],
            proto_info = dep[ProtoInfo],
            proto_lang_toolchain_info = ctx.attr.generator[ProtoLangToolchainInfo],
        )
        srcjars.append(srcjar)
    return [DefaultInfo(files = depset(srcjars))]

proto_srcjar = rule(
    implementation = _proto_srcjar_impl,
    doc = "Runs a generator on the .proto files of each dependency, and puts its output into a .srcjar.",
    attrs = {
        "deps": attr.label_list(mandatory = True, providers = [ProtoInfo]),
        "generator": attr.label(mandatory = True, providers = [ProtoLangToolchainInfo]),
    },
)

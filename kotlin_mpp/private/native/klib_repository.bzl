"""Repository rule that picks the klib of the target platform."""

load(":targets.bzl", "KONAN_TARGETS")

def _klib_repository_impl(rctx):
    branches = "".join([
        "        %r: %r,\n" % (str(Label("//kotlin_mpp/platforms:is_" + target)), str(klib))
        for klib, target in rctx.attr.klibs.items()
    ])
    rctx.file("BUILD.bazel", """load({defs}, "kt_native_import")

kt_native_import(
    name = {name},
    klib = select(
        {{
{branches}        }},
        no_match_error = "{artifact} has no klib for this target platform. Add its sha256 to kotlin_mpp.native_klib.",
    ),
    visibility = ["//visibility:public"],
    deps = {deps},
)
""".format(
        artifact = rctx.attr.artifact,
        branches = branches,
        defs = repr(str(Label("//kotlin_mpp:defs.bzl"))),
        deps = repr([str(d) for d in rctx.attr.deps]),
        name = repr(rctx.attr.target_name),
    ))

klib_repository = repository_rule(
    implementation = _klib_repository_impl,
    attrs = {
        "artifact": attr.string(mandatory = True),
        "deps": attr.label_list(),
        "klibs": attr.label_keyed_string_dict(mandatory = True, doc = "The klib file of each target."),
        "target_name": attr.string(mandatory = True),
    },
)

def klib_url_path(artifact, target):
    """The Maven path of a published klib.

    Args:
        artifact: `group:name:version`, or `group:name:version:classifier` for a cinterop klib.
        target: a key of KONAN_TARGETS.

    Returns:
        The path below the Maven repository's URL.
    """
    if target not in KONAN_TARGETS:
        fail("%s: unknown target %r, expected one of %s" % (artifact, target, KONAN_TARGETS.keys()))
    parts = artifact.split(":")
    if len(parts) not in (3, 4):
        fail("%r is not group:name:version or group:name:version:classifier" % artifact)
    group, name, version = parts[:3]

    # Published modules are named after Gradle's targets, which call Android "androidNative".
    module = "%s-%s" % (name, target.replace("android_", "androidnative").replace("_", ""))
    file = "-".join([module, version] + parts[3:])
    return "%s/%s/%s/%s.klib" % (group.replace(".", "/"), module, version, file)

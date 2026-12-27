"""Repositories of published multiplatform libraries."""

load("@bazel_tools//tools/build_defs/repo:http.bzl", "http_file")
load("//kotlin_mpp/private/native:klib_repository.bzl", "klib_url_path")

def _library_repository_impl(rctx):
    native = {}
    for file, key in rctx.attr.native_klibs.items():
        native.setdefault(key.split(":")[0], []).append(str(file))
    branches = "".join([
        "        %r: %r,\n" % (str(Label("//kotlin_mpp/platforms:is_" + target)), klibs)
        for target, klibs in native.items()
    ])
    rctx.file("BUILD.bazel", """load({defs}, "kt_mpp_import")

kt_mpp_import(
    name = {name},
    js_klib = {js},
    jvm_deps = {jvm_deps},
    jvm_jar = {jvm},
    native_klibs = select({{
{branches}        "//conditions:default": [],
    }}),
    visibility = ["//visibility:public"],
    deps = {deps},
)
""".format(
        branches = branches,
        defs = repr(str(Label("//kotlin_mpp:defs.bzl"))),
        deps = repr([str(d) for d in rctx.attr.deps]),
        js = repr(str(rctx.attr.js_klib)) if rctx.attr.js_klib else "None",
        jvm_deps = repr([str(d) for d in rctx.attr.jvm_deps]),
        jvm = repr(str(rctx.attr.jvm_jar)) if rctx.attr.jvm_jar else "None",
        name = repr(rctx.attr.target_name),
    ))

_library_repository = repository_rule(
    implementation = _library_repository_impl,
    attrs = {
        "deps": attr.label_list(),
        "js_klib": attr.label(),
        "jvm_deps": attr.label_list(),
        "jvm_jar": attr.label(),
        "native_klibs": attr.label_keyed_string_dict(doc = "The key of each klib in `sha256`, in order."),
        "target_name": attr.string(mandatory = True),
    },
)

def _path(artifact, key):
    if key in ("jvm", "js"):
        group, name, version = artifact.split(":")
        module = "%s-%s" % (name, key)
        extension = "jar" if key == "jvm" else "klib"
        return "%s/%s/%s/%s-%s.%s" % (group.replace(".", "/"), module, version, module, version, extension)
    target, _, classifier = key.partition(":")
    return klib_url_path(artifact + (":" + classifier if classifier else ""), target)

def published_library(name, artifact, sha256, deps = [], repositories = ["https://repo1.maven.org/maven2"], paths = {}, jvm_deps = []):
    """Declares the repository `@name` of a published library, and one for each of its files.

    Args:
        name: the repository's name.
        artifact: Maven coordinates without the platform: `group:name:version`.
        sha256: the SHA-256 of each file. The keys are `jvm`, `js`, Kotlin/Native targets, and `<target>:<classifier>` for
            the klib of a library's C interop.
        deps: labels of other libraries.
        repositories: URLs of Maven repositories.
        paths: the path in the repository for keys of `sha256` that do not follow the usual naming.
        jvm_deps: labels of Java libraries that the jar needs.
    """
    files = {}
    for key, digest in sha256.items():
        repo = "%s_%s" % (name, key.replace(":", "_").replace("-", "_"))
        path = paths.get(key) or _path(artifact, key)
        http_file(
            name = repo,
            downloaded_file_path = path.split("/")[-1],
            sha256 = digest,
            urls = ["%s/%s" % (r.rstrip("/"), path) for r in repositories],
        )
        files[key] = "@%s//file" % repo
    _library_repository(
        name = name,
        deps = deps,
        js_klib = files.get("js"),
        jvm_deps = jvm_deps,
        jvm_jar = files.get("jvm"),
        native_klibs = {file: key for key, file in files.items() if key not in ("jvm", "js")},
        target_name = name,
    )

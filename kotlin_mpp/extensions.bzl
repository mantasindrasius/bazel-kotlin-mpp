"""Module extension that fetches the Kotlin toolchains and published klibs."""

load("@bazel_tools//tools/build_defs/repo:http.bzl", "http_archive", "http_file")
load("//kotlin_mpp/private:versions.bzl", "KOTLIN_VERSION")
load("//kotlin_mpp/private/native:klib_repository.bzl", "klib_repository", "klib_url_path")
load("//kotlin_mpp/private/native:targets.bzl", "KONAN_DEPS", "KONAN_HOSTS")
load("//kotlin_mpp/private/proto:protobuf_kotlin_repository.bzl", "protobuf_kotlin_repository")

_COMPILER_SHA256 = "eed3e0c994d7588d27f74e80c5623a97118006d78ed2c5bb756af97903815a27"

def _native_klib(tag):
    klibs = {}
    for target, sha256 in tag.sha256.items():
        repo = "%s_%s" % (tag.name, target)
        path = klib_url_path(tag.artifact, target)
        http_file(
            name = repo,
            downloaded_file_path = path.split("/")[-1],
            sha256 = sha256,
            urls = ["%s/%s" % (r.rstrip("/"), path) for r in tag.repositories],
        )
        klibs["@%s//file" % repo] = target
    klib_repository(
        name = tag.name,
        artifact = tag.artifact,
        klibs = klibs,
        target_name = tag.name,
        deps = tag.deps,
    )

def _kotlin_mpp_impl(module_ctx):
    http_archive(
        name = "kotlin_mpp_compiler",
        build_file = Label("//kotlin_mpp/private:kotlinc.BUILD.bazel"),
        sha256 = _COMPILER_SHA256,
        strip_prefix = "kotlinc",
        urls = ["https://github.com/JetBrains/kotlin/releases/download/v{v}/kotlin-compiler-{v}.zip".format(v = KOTLIN_VERSION)],
    )
    protobuf_kotlin_repository(name = "kotlin_mpp_protobuf_kotlin")
    for host, info in KONAN_HOSTS.items():
        http_archive(
            name = "kotlin_native_dist_" + host,
            build_file = Label("//kotlin_mpp/private/native:dist.BUILD.bazel"),
            sha256 = info.dist.sha256,
            strip_prefix = info.dist.dir.format(version = KOTLIN_VERSION),
            urls = [info.dist.url.format(version = KOTLIN_VERSION)],
        )
    for key, dep in KONAN_DEPS.items():
        http_archive(
            name = "kotlin_native_" + key,
            build_file = Label("//kotlin_mpp/private/native:dep.BUILD.bazel"),
            sha256 = dep.sha256,
            urls = [dep.url],
        )

    owners = {}
    for mod in module_ctx.modules:
        for tag in mod.tags.native_klib:
            if tag.name in owners:
                fail("native_klib %r is declared by both %s and %s" % (tag.name, owners[tag.name], mod.name))
            owners[tag.name] = mod.name
            _native_klib(tag)
    return module_ctx.extension_metadata(reproducible = True)

_native_klib_tag = tag_class(
    doc = "A published Kotlin/Native library. The build uses the klib of its target platform and fetches only that one.",
    attrs = {
        "artifact": attr.string(
            doc = "Maven coordinates without the target: `group:name:version`, plus `:classifier` for a cinterop klib.",
            mandatory = True,
        ),
        "deps": attr.label_list(doc = "Other klibs that this one needs."),
        "name": attr.string(doc = "The repository, used as `@name`.", mandatory = True),
        "repositories": attr.string_list(default = ["https://repo1.maven.org/maven2"]),
        "sha256": attr.string_dict(doc = "The klib's SHA-256 for each supported target.", mandatory = True),
    },
)

kotlin_mpp = module_extension(
    implementation = _kotlin_mpp_impl,
    tag_classes = {"native_klib": _native_klib_tag},
)

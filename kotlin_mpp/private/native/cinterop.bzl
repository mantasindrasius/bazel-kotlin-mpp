"""The kt_native_cinterop rule."""

load("@rules_cc//cc/common:cc_info.bzl", "CcInfo")
load("//kotlin_mpp/private:providers.bzl", "KtNativeInfo")
load(":compile.bzl", "KONAN_LAUNCHER_ATTR", "NATIVE_TOOLCHAIN_TYPE", "generate_cinterop")

def _static_libraries(ctx, linker_inputs):
    """Returns the archives and object files to embed, linked under names that cannot clash."""
    files = []
    for linker_input in linker_inputs:
        for library in linker_input.libraries:
            archive = library.pic_static_library or library.static_library
            if not archive:
                fail("%s: %s has no static library to embed" % (ctx.label, linker_input.owner))
            if not library.alwayslink:
                files.append(archive)
                continue

            # A linker takes from an archive only what something refers to, but keeps every object file.
            objects = library.pic_objects or library.objects
            if not objects:
                fail("%s: %s is alwayslink, which needs its object files, but it has only an archive" % (ctx.label, linker_input.owner))
            files.extend(objects)

    # Kotlin/Native hands only files named *.a to the linker, which tells an object file by its content.
    result = []
    for file in files:
        name = file.basename if file.extension == "a" else file.basename + ".a"
        link = ctx.actions.declare_file("%s.libs/%d_%s" % (ctx.label.name, len(result), name))
        ctx.actions.symlink(output = link, target_file = file)
        result.append(link)
    return result

def _kt_native_cinterop_impl(ctx):
    cc_info = ctx.attr.library[CcInfo]
    compilation = cc_info.compilation_context
    headers = ctx.files.hdrs or compilation.direct_public_headers
    if not headers:
        fail("%s: %s has no public headers. Name the headers to bind in hdrs" % (ctx.label, ctx.attr.library.label))
    linker_inputs = cc_info.linking_context.linker_inputs.to_list()
    info = generate_cinterop(
        ctx,
        headers = headers,
        compilation_context = compilation,
        static_libraries = _static_libraries(ctx, linker_inputs),
        linkopts = [flag for i in linker_inputs for flag in i.user_link_flags] + ctx.attr.linkopts,
        deps = [d[KtNativeInfo] for d in ctx.attr.deps],
    )
    return [
        info,
        DefaultInfo(
            files = depset([info.klib]),
            runfiles = ctx.runfiles().merge_all([
                t[DefaultInfo].default_runfiles
                for t in ctx.attr.deps + [ctx.attr.library]
            ]),
        ),
    ]

kt_native_cinterop = rule(
    implementation = _kt_native_cinterop_impl,
    doc = """Makes a C library callable from Kotlin/Native.

Generates Kotlin bindings for the headers of `library`, a `cc_library` or any other target with CcInfo. The library and
everything it depends on are built by the C++ toolchain of the platform the Kotlin program is for, and are embedded in
the klib. C++ code needs an `extern "C"` header, and a toolchain that uses libstdc++, as Kotlin/Native does.""",
    attrs = KONAN_LAUNCHER_ATTR | {
        "copts": attr.string_list(doc = "Extra flags for reading the headers."),
        "deps": attr.label_list(
            doc = "Other bindings whose types the headers use.",
            providers = [KtNativeInfo],
        ),
        "hdrs": attr.label_list(
            allow_files = [".h"],
            doc = "The headers to bind. By default the `hdrs` of `library`; what they include is not bound.",
        ),
        "library": attr.label(mandatory = True, providers = [CcInfo], doc = "The C library."),
        "linkopts": attr.string_list(doc = "Extra linker flags for the programs that use the library."),
        "module_name": attr.string(doc = "The module name. Derived from the label by default."),
        "package_name": attr.string(mandatory = True, doc = "The Kotlin package of the bindings."),
    },
    provides = [KtNativeInfo],
    toolchains = [NATIVE_TOOLCHAIN_TYPE],
)

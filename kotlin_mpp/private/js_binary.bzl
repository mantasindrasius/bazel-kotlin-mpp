"""The kt_mpp_js_binary rule."""

load(":common.bzl", "WORKER_REQUIREMENTS", "new_args")
load(":providers.bzl", "KtMppInfo")

def _kt_mpp_js_binary_impl(ctx):
    info = ctx.attr.library[KtMppInfo]
    if not info.js_klib:
        fail("%s does not target js" % ctx.attr.library.label)
    out = ctx.actions.declare_directory(ctx.label.name)

    args = new_args(ctx, use_always = True)
    args.add("-Xir-produce-js")
    args.add("-Xinclude=" + info.js_klib.path)
    args.add_joined("-libraries", info.transitive_js_klibs, join_with = ctx.configuration.host_path_separator)
    args.add("-ir-output-dir", out.path)
    args.add("-ir-output-name", ctx.label.name)
    args.add("-module-kind", ctx.attr.module_kind)
    args.add("-main", "call" if ctx.attr.call_main else "noCall")

    ctx.actions.run(
        executable = ctx.executable._kotlinc_js,
        arguments = [args],
        inputs = info.transitive_js_klibs,
        outputs = [out],
        mnemonic = "KotlinMppJsLink",
        progress_message = "Linking Kotlin/JS %{label}",
        execution_requirements = WORKER_REQUIREMENTS,
    )
    return [DefaultInfo(files = depset([out]))]

kt_mpp_js_binary = rule(
    implementation = _kt_mpp_js_binary_impl,
    doc = "Links a kt_mpp_library and its dependencies into a directory of JavaScript.",
    attrs = {
        "call_main": attr.bool(default = True, doc = "Whether loading the module runs main()."),
        "library": attr.label(mandatory = True, providers = [KtMppInfo]),
        "module_kind": attr.string(default = "commonjs", values = ["commonjs", "es", "umd", "amd", "plain"]),
        "_kotlinc_js": attr.label(default = ":kotlinc_js", executable = True, cfg = "exec"),
    },
)

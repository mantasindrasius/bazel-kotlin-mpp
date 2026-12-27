"""The kt_compiler_plugin rule."""

KtCompilerPluginInfo = provider(
    doc = "A plugin of the Kotlin compiler.",
    fields = {
        "jars": "depset of the plugin's jars.",
        "options": "List of options, each `<plugin id>:<key>=<value>`.",
    },
)

PLUGIN_ATTR = {
    "plugins": attr.label_list(
        cfg = "exec",
        doc = "Compiler plugins: kt_compiler_plugin targets. They run on every platform of this target.",
        providers = [KtCompilerPluginInfo],
    ),
}

def _kt_compiler_plugin_impl(ctx):
    return [
        DefaultInfo(files = depset(ctx.files.jars)),
        KtCompilerPluginInfo(jars = depset(ctx.files.jars), options = ctx.attr.options),
    ]

kt_compiler_plugin = rule(
    implementation = _kt_compiler_plugin_impl,
    doc = "Makes a plugin of the Kotlin compiler available to the `plugins` of a library.",
    attrs = {
        "jars": attr.label_list(
            allow_files = [".jar"],
            doc = "The plugin and all it needs, built for the Kotlin version of these rules.",
            mandatory = True,
        ),
        "options": attr.string_list(doc = "Options, each `<plugin id>:<key>=<value>`."),
    },
    provides = [KtCompilerPluginInfo],
)

def add_plugins(ctx, args):
    """Adds the target's compiler plugins to the compiler's arguments.

    Args:
        ctx: the rule context. The rule needs `PLUGIN_ATTR`.
        args: the compiler's Args.

    Returns:
        A depset of the plugins' jars. Pass it to the action as `tools`: a worker then restarts when one changes.
    """
    plugins = [p[KtCompilerPluginInfo] for p in ctx.attr.plugins]
    jars = depset(transitive = [p.jars for p in plugins])
    args.add_joined(jars, format_joined = "-Xplugin=%s", join_with = ",")
    for plugin in plugins:
        args.add_all(plugin.options, before_each = "-P", format_each = "plugin:%s")
    return jars

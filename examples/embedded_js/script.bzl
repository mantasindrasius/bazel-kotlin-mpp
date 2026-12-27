"""Puts linked Kotlin/JS code in a Kotlin constant."""

def kt_script_constant(name, script, package_name, constant):
    """Writes a Kotlin file with a constant that holds a script.

    Args:
        name: the target's name. The Kotlin file is `<name>.kt`.
        script: a `kt_mpp_js_binary` of the same package, with `module_kind = "plain"`.
        package_name: the Kotlin package of the constant.
        constant: the constant's name.
    """
    file = script.removeprefix(":")

    # $$$$ makes Kotlin leave shorter runs of dollar signs alone. Each $$ here is one $ for the shell.
    native.genrule(
        name = name,
        srcs = [script],
        outs = [name + ".kt"],
        cmd = """
            script=$(execpath {script})/{file}.js
            if grep -qF -e '$$$$$$$$' -e '\"\"\"' "$$script"; then
                echo "The script cannot be a Kotlin string: it has four dollar signs or three quotes in a row" >&2
                exit 1
            fi
            {{
                printf 'package {package_name}\\n\\ninternal const val {constant} = $$$$$$$$\"\"\"'
                cat "$$script"
                printf '\"\"\"\\n'
            }} > $@
        """.format(constant = constant, file = file, package_name = package_name, script = script),
    )

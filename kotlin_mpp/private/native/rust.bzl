"""The kt_native_rust_interop macro."""

load(":cinterop.bzl", "kt_native_cinterop")

# The Windows libraries that Rust's standard library uses and that Kotlin/Native does not link by itself. Rust leaves
# them to whoever links its static library: `rustc --print native-static-libs`.
_WINDOWS_LIBRARIES = ["-lntdll", "-luserenv", "-lws2_32"]

def kt_native_rust_interop(name, library, hdrs, package_name, linkopts = [], **kwargs):
    """Makes a Rust library callable from Kotlin/Native.

    Args:
        name: the target's name. List it in the `deps` of a `kt_native_*` target.
        library: a `rust_static_library`, whose `extern "C"` functions Kotlin calls.
        hdrs: C headers that declare those functions.
        package_name: the Kotlin package of the bindings.
        linkopts: extra linker flags for the programs that use the library.
        **kwargs: other attributes of `kt_native_cinterop`.
    """
    kt_native_cinterop(
        name = name,
        hdrs = hdrs,
        library = library,
        linkopts = linkopts + select({
            "@platforms//os:windows": _WINDOWS_LIBRARIES,
            "//conditions:default": [],
        }),
        package_name = package_name,
        **kwargs,
    )

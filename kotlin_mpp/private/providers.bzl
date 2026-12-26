"""Providers shared by the multiplatform rules."""

KtMppInfo = provider(
    doc = "Per-platform outputs of a Kotlin multiplatform library.",
    fields = {
        "js_klib": "This library's Kotlin/JS klib, or None if it does not target JS.",
        "platforms": "List of platforms the library targets.",
        "transitive_js_klibs": "depset of klibs needed to compile or link against this library.",
    },
)

KtNativeInfo = provider(
    doc = "A Kotlin/Native library for one target.",
    fields = {
        "klib": "The library's klib.",
        "target": "The compiler's name of the target, or None for an imported klib.",
        "transitive_klibs": "depset of this klib and the klibs of all its dependencies.",
    },
)

KtNativeSharedLibraryInfo = provider(
    doc = "A shared library linked from Kotlin/Native code for one target.",
    fields = {
        "header": "The C header of what the library exports.",
        "library": "The shared library.",
        "target": "The compiler's name of the target.",
    },
)

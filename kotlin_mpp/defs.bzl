"""Public API of rules_kotlin_mpp."""

load("//kotlin_mpp/private:android_aar.bzl", _kt_android_aar = "kt_android_aar")
load("//kotlin_mpp/private:import.bzl", _kt_mpp_import = "kt_mpp_import")
load("//kotlin_mpp/private:js_binary.bzl", _kt_mpp_js_binary = "kt_mpp_js_binary")
load("//kotlin_mpp/private:library.bzl", _kt_mpp_library = "kt_mpp_library")
load("//kotlin_mpp/private:plugin.bzl", _KtCompilerPluginInfo = "KtCompilerPluginInfo", _kt_compiler_plugin = "kt_compiler_plugin")
load("//kotlin_mpp/private:providers.bzl", _KtMppInfo = "KtMppInfo", _KtNativeInfo = "KtNativeInfo", _KtNativeSharedLibraryInfo = "KtNativeSharedLibraryInfo")
load("//kotlin_mpp/private/native:cinterop.bzl", _kt_native_cinterop = "kt_native_cinterop")
load(
    "//kotlin_mpp/private/native:rules.bzl",
    _kt_native_binary = "kt_native_binary",
    _kt_native_framework = "kt_native_framework",
    _kt_native_import = "kt_native_import",
    _kt_native_library = "kt_native_library",
    _kt_native_shared_library = "kt_native_shared_library",
    _kt_native_test = "kt_native_test",
)
load("//kotlin_mpp/private/native:rust.bzl", _kt_native_rust_interop = "kt_native_rust_interop")

KtCompilerPluginInfo = _KtCompilerPluginInfo
KtMppInfo = _KtMppInfo
KtNativeInfo = _KtNativeInfo
KtNativeSharedLibraryInfo = _KtNativeSharedLibraryInfo
kt_android_aar = _kt_android_aar
kt_compiler_plugin = _kt_compiler_plugin
kt_mpp_import = _kt_mpp_import
kt_mpp_js_binary = _kt_mpp_js_binary
kt_mpp_library = _kt_mpp_library
kt_native_binary = _kt_native_binary
kt_native_cinterop = _kt_native_cinterop
kt_native_framework = _kt_native_framework
kt_native_import = _kt_native_import
kt_native_library = _kt_native_library
kt_native_rust_interop = _kt_native_rust_interop
kt_native_shared_library = _kt_native_shared_library
kt_native_test = _kt_native_test

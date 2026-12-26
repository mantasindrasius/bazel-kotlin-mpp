"""Public API of rules_kotlin_mpp."""

load("//kotlin_mpp/private:js_binary.bzl", _kt_mpp_js_binary = "kt_mpp_js_binary")
load("//kotlin_mpp/private:library.bzl", _kt_mpp_library = "kt_mpp_library")
load("//kotlin_mpp/private:providers.bzl", _KtMppInfo = "KtMppInfo")

KtMppInfo = _KtMppInfo
kt_mpp_js_binary = _kt_mpp_js_binary
kt_mpp_library = _kt_mpp_library

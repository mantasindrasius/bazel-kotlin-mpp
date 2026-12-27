"""Public API for protobuf. A load of this file, and of no other, brings in the protobuf module."""

load("@protobuf//bazel:java_proto_library.bzl", "java_proto_library")
load("//kotlin_mpp/private:library.bzl", "kt_mpp_library")
load("//kotlin_mpp/private/proto:srcjar.bzl", "proto_srcjar")

def kt_jvm_proto_library(name, deps, java_deps = None, **kwargs):
    """Kotlin builders for the messages of a proto_library, on the JVM.

    The target exports the Java messages. As with java_proto_library, they include the messages of all dependencies. The
    builders do not: add a kt_jvm_proto_library for each proto_library whose builders you use.

    Args:
        name: the target's name.
        deps: proto_library targets.
        java_deps: java_proto_library targets for `deps`. By default the rule makes one.
        **kwargs: passed to kt_mpp_library, e.g. `visibility`.
    """
    common = {k: v for k, v in kwargs.items() if k in ["compatible_with", "restricted_to", "tags", "target_compatible_with", "testonly"]}
    if java_deps == None:
        java_proto_library(
            name = name + "_java",
            visibility = ["//visibility:private"],
            deps = deps,
            **common,
        )
        java_deps = [":%s_java" % name]
    proto_srcjar(
        name = name + "_srcjar",
        generator = Label("//kotlin_mpp/private/proto:kotlin_jvm_generator"),
        visibility = ["//visibility:private"],
        deps = deps,
        **common,
    )
    kt_mpp_library(
        name = name,
        jvm_exports = java_deps + [Label("//kotlin_mpp/private/proto:kotlin_jvm_runtime")],
        jvm_srcs = [":%s_srcjar" % name],
        platforms = ["jvm"],
        **kwargs,
    )

"""Public API for protobuf. A load of this file, and of no other, brings in the protobuf module."""

load("@protobuf//bazel:java_proto_library.bzl", "java_proto_library")
load("@rules_java//java:defs.bzl", "java_library")
load("//kotlin_mpp/private:library.bzl", "kt_mpp_library")
load("//kotlin_mpp/private/proto:srcjar.bzl", "proto_srcjar")
load("//kotlin_mpp/private/proto:wire.bzl", "wire_srcjar")

_COMMON_ATTRS = ["compatible_with", "restricted_to", "tags", "target_compatible_with", "testonly"]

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
    common = {k: v for k, v in kwargs.items() if k in _COMMON_ATTRS}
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

def kt_mpp_proto_library(name, srcs, generator, deps = [], **kwargs):
    """Kotlin messages for the .proto files of a proto_library, for common code.

    Args:
        name: the target's name.
        srcs: proto_library targets. Code is generated for their own .proto files, not for those of their dependencies.
        generator: `wire`, for Square Wire. It targets JVM, JS, iOS, macOS, Linux (not 32-bit) and Windows, and reads proto2
            and proto3 files, but not editions.
        deps: the kt_mpp_proto_library targets for the dependencies of `srcs`, made with the same generator. The well-known
            types of protobuf need none.
        **kwargs: passed to kt_mpp_library, e.g. `platforms` and `visibility`.
    """
    if generator != "wire":
        fail("%s: unknown generator %r, expected \"wire\"" % (name, generator))
    wire_srcjar(
        name = name + "_srcjar",
        srcs = srcs,
        visibility = ["//visibility:private"],
        **{k: v for k, v in kwargs.items() if k in _COMMON_ATTRS},
    )
    kt_mpp_library(
        name = name,
        common_srcs = [":%s_srcjar" % name],
        deps = deps + [Label("@kotlin_mpp_wire_runtime")],
        **kwargs,
    )

def kt_jvm_grpc_library(name, srcs, deps, runtime = None, **kwargs):
    """Coroutine clients and servers for the gRPC services of a proto_library, on the JVM.

    The target exports `deps`, the Java classes of the services, and the libraries of gRPC. It brings no network transport:
    add `//kotlin_mpp/grpc:netty` or another one.

    Args:
        name: the target's name.
        srcs: proto_library targets.
        deps: the kt_jvm_proto_library or java_proto_library targets for `srcs`.
        runtime: the libraries of grpc-java, grpc-kotlin and coroutines, for a workspace that has its own.
        **kwargs: passed to kt_mpp_library, e.g. `visibility`.
    """
    common = {k: v for k, v in kwargs.items() if k in _COMMON_ATTRS}
    runtime = runtime or [Label("//kotlin_mpp/grpc:runtime")]
    for language in ["java", "kotlin"]:
        proto_srcjar(
            name = "%s_%s_srcjar" % (name, language),
            generator = Label("//kotlin_mpp/private/proto:grpc_%s_generator" % language),
            visibility = ["//visibility:private"],
            deps = srcs,
            **common,
        )
    java_library(
        name = name + "_java",
        srcs = [":%s_java_srcjar" % name],
        visibility = ["//visibility:private"],
        deps = deps + runtime,
        **common,
    )
    kt_mpp_library(
        name = name,
        jvm_exports = deps + runtime + [":%s_java" % name],
        jvm_srcs = [":%s_kotlin_srcjar" % name],
        platforms = ["jvm"],
        **kwargs,
    )

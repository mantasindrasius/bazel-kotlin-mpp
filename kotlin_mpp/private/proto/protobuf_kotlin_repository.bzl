"""Repository with the Kotlin sources of the protobuf module."""

def _protobuf_kotlin_repository_impl(rctx):
    # protobuf builds these with rules_kotlin, which would bring in a second Kotlin compiler.
    package = rctx.path(Label("@protobuf//java/kotlin:BUILD.bazel")).dirname
    rctx.symlink(package.get_child("src/main/kotlin"), "src")
    rctx.file("BUILD.bazel", """filegroup(
    name = "srcs",
    srcs = glob(["src/**/*.kt"]),
    visibility = ["//visibility:public"],
)
""")

protobuf_kotlin_repository = repository_rule(implementation = _protobuf_kotlin_repository_impl)

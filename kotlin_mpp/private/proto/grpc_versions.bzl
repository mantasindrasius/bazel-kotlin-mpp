"""gRPC for the JVM: the generators, and the libraries that generated code needs."""

_MAVEN = "https://repo1.maven.org/maven2/"
_GRPC = "1.86.0"
_GRPC_KOTLIN = "1.5.0"

# Without the jars that hold only annotations for tools.
_RUNTIME = {
    "com.google.api.grpc:proto-google-common-protos:2.64.1": "beb8107f340dc0bb04bf40d1a61631a21e450c58aad93c160959f0292136d99f",
    "com.google.code.findbugs:jsr305:3.0.2": "766ad2a0783f2687962c8ad74ceecc38a28b9f72a2d085ee438b7813e928d0c7",
    "com.google.code.gson:gson:2.15.0": "96d3dd843dc2911de01cdabcd50064cb9e860353102a0a78c96fd833d396fc7d",
    "com.google.errorprone:error_prone_annotations:2.51.0": "51a6d8348c7e307e47183859c07597dc8a2899c5d1b6f18a471bccaa3203d5cf",
    "com.google.guava:failureaccess:1.0.3": "cbfc3906b19b8f55dd7cfd6dfe0aa4532e834250d7f080bd8d211a3e246b59cb",
    "com.google.guava:guava:33.7.2-android": "b949fe975a32421c1a2633c07a4f1578b462f2f467668aa0a4023c5ff7c4a808",
    "io.grpc:grpc-api:" + _GRPC: "3e048f3dc30deafb3e0439c6fdcedd52147aa410085d34284200a2f561938817",
    "io.grpc:grpc-core:" + _GRPC: "52ae254adab51964b8b9493bdfdc89355c5459a04e63d3a4b7f964f31b74064f",
    "io.grpc:grpc-kotlin-stub:" + _GRPC_KOTLIN: "cc482c0e2f6b588ba90c7152d4aeee27cfee4bde1688326327dc74c6284477f0",
    "io.grpc:grpc-protobuf-lite:" + _GRPC: "cb88d44187f2cdddccf590953b4cc132342fd61e42e48722061b251e61ad033d",
    "io.grpc:grpc-protobuf:" + _GRPC: "ae40df2c07a21df6d0a89620fe2e1956bf7054b3778bd67c45d0a32089703d4e",
    "io.grpc:grpc-stub:" + _GRPC: "ff4a45fa9bfbedf9f5cda3a2e9834d4da5ed32fc9ed003cc0823d69cd00a65f4",
    "io.grpc:grpc-util:" + _GRPC: "22dc43b43ed5d51e8ae22bfd363c00c8931486026285c50d66ee0531154dedf1",
    "io.perfmark:perfmark-api:0.27.0": "c7b478503ec524e55df19b424d46d27c8a68aeb801664fadd4f069b71f52d0f6",
    "org.jetbrains.kotlinx:kotlinx-coroutines-core-jvm:1.11.0": "d1d75aa01dffbb4d1c520e67e4c4e7f5f6174718e7cb4632412503f2f0e604fa",
}

_NETTY = {
    "io.grpc:grpc-netty-shaded:" + _GRPC: "36d7ae19b586edd03e20c5075b043b701fef8946ed7624c7ac5e21e607c447dc",
}

_KOTLIN_GENERATOR = {
    "io.grpc:protoc-gen-grpc-kotlin:%s:jdk8" % _GRPC_KOTLIN: "da938e9047a7973d53916eee33a1465adce1e72dce75127474b8808388023026",
}

# Keys are Kotlin/Native's names of build machines.
_JAVA_GENERATORS = {
    "linux_x64": ("linux-x86_64", "d3371fe26b3682a8c6b4d740e8db512e43cb5e80efdb7efe91b6b191bb1ce07e"),
    "macos_arm64": ("osx-aarch_64", "ae63d686ca08012103cc4f6c553e04c7d63d62610442acf442ee32476fbb5b04"),
    "mingw_x64": ("windows-x86_64", "2c7c122fe69e75786d580325c0399827b8e15c974b3162a26b82a7e8094e7ed5"),
}

def _path(coordinates, extension):
    parts = coordinates.split(":")
    group, name, version = parts[:3]
    return "%s/%s/%s/%s.%s" % (group.replace(".", "/"), name, version, "-".join([name, version] + parts[3:]), extension)

def _jars_repository_impl(rctx):
    for coordinates, sha256 in rctx.attr.jars.items():
        path = _path(coordinates, "jar")
        rctx.download(_MAVEN + path, path.split("/")[-1], sha256 = sha256)
    rctx.file("BUILD.bazel", """filegroup(
    name = "jars",
    srcs = glob(["*.jar"]),
    visibility = ["//visibility:public"],
)
""")

_jars_repository = repository_rule(
    implementation = _jars_repository_impl,
    attrs = {"jars": attr.string_dict(mandatory = True)},
)

def _java_generator_repository_impl(rctx):
    path = _path("io.grpc:protoc-gen-grpc-java:%s:%s" % (_GRPC, rctx.attr.classifier), "exe")
    rctx.download(_MAVEN + path, "protoc-gen-grpc-java.exe", sha256 = rctx.attr.sha256, executable = True)
    rctx.file("BUILD.bazel", "exports_files([\"protoc-gen-grpc-java.exe\"], visibility = [\"//visibility:public\"])\n")

_java_generator_repository = repository_rule(
    implementation = _java_generator_repository_impl,
    attrs = {
        "classifier": attr.string(mandatory = True),
        "sha256": attr.string(mandatory = True),
    },
)

def grpc_repositories():
    """Declares the repositories of gRPC for the JVM: its generators and libraries."""
    _jars_repository(name = "kotlin_mpp_grpc", jars = _RUNTIME)
    _jars_repository(name = "kotlin_mpp_grpc_netty", jars = _NETTY)
    _jars_repository(name = "kotlin_mpp_grpc_kotlin_generator", jars = _KOTLIN_GENERATOR)
    for host, (classifier, sha256) in _JAVA_GENERATORS.items():
        _java_generator_repository(
            name = "kotlin_mpp_grpc_java_generator_" + host,
            classifier = classifier,
            sha256 = sha256,
        )

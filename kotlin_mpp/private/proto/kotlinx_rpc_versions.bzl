"""kotlinx-rpc: its generators, its compiler plugin, and the libraries that generated code needs."""

load("@bazel_tools//tools/build_defs/repo:http.bzl", "http_file")
load("//kotlin_mpp/private:library_repository.bzl", "published_library")
load("//kotlin_mpp/private:versions.bzl", "KOTLIN_VERSION")

# A pre-release: gRPC and protobuf are in no other. The compiler plugin is built for one version of Kotlin, so update both
# together.
KOTLINX_RPC_VERSION = "0.11.0-grpc-191"

_REPOSITORIES = ["https://packages.jetbrains.team/maven/p/krpc/grpc"]

_GENERATORS = {
    "protoc-gen-grpc-kotlin-multiplatform": "63c2314fa41a6ce25b4d8dc5bcc0048b7cb7f7f486b2e12b280cbe37505deec7",
    "protoc-gen-kotlin-multiplatform": "2437d048619778904468529bb55afd0cbd20e07139df3be9ffe7329e552e1389",
}

_COMPILER_PLUGIN = {
    "backend": "ecc5c1f22a9ed42826e3583e00b47e53dd1e723373aa8d74b3d2aecc90b5116a",
    "cli": "cefa841909095430c7948c9f202328cd3a34cd3410c5a37eee319788a0767aed",
    "common": "b41986a21acf059109b10d67a6b9eda99c77d16f55e3f5fc1d9c91d45672ad4c",
    "k2": "6dff94d90802275850f35339dff10890978b63fb545baa2b14ab28bbb1ea7be7",
}

def _jar(name, module, version, sha256, classifier = ""):
    path = "org/jetbrains/kotlinx/{m}/{v}/{m}-{v}{c}.jar".format(c = classifier, m = module, v = version)
    http_file(
        name = name,
        downloaded_file_path = module + ".jar",
        sha256 = sha256,
        urls = ["%s/%s" % (r, path) for r in _REPOSITORIES],
    )

def kotlinx_rpc_repositories():
    """Declares the repositories of kotlinx-rpc: its generators, compiler plugin and libraries."""
    for module, sha256 in _GENERATORS.items():
        _jar("kotlin_mpp_" + module.replace("-", "_"), module, KOTLINX_RPC_VERSION, sha256, "-all")
    for part, sha256 in _COMPILER_PLUGIN.items():
        _jar(
            "kotlin_mpp_rpc_compiler_plugin_" + part,
            "kotlinx-rpc-compiler-plugin-" + part,
            "%s-%s" % (KOTLIN_VERSION, KOTLINX_RPC_VERSION),
            sha256,
        )
    published_library(
        name = "kotlin_mpp_reflect",
        artifact = "org.jetbrains.kotlin:kotlin-reflect:" + KOTLIN_VERSION,
        paths = {"jvm": "org/jetbrains/kotlin/kotlin-reflect/{v}/kotlin-reflect-{v}.jar".format(v = KOTLIN_VERSION)},
        sha256 = {"jvm": "ab765c9368e133d98b6de21f90c629248733b1a844147d0631321e4a79d8ca75"},
    )
    published_library(
        name = "kotlin_mpp_protobuf_javalite",
        artifact = "com.google.protobuf:protobuf-javalite:4.35.1",
        paths = {"jvm": "com/google/protobuf/protobuf-javalite/4.35.1/protobuf-javalite-4.35.1.jar"},
        sha256 = {"jvm": "45d3769189888e491ab7d58125f2014c2a86fb8104c7aa3878c723943fce7a14"},
    )
    published_library(
        name = "kotlin_mpp_collections_immutable",
        artifact = "org.jetbrains.kotlinx:kotlinx-collections-immutable:0.4.0",
        sha256 = {
            "ios_arm64": "b4b656590e45b7fb4c48ffba454835c367746988555e3fccf6bc17fa19758b22",
            "ios_simulator_arm64": "048ae84ab7b57f736dd7ac1b6bba70ab6c56433256fdd3054c9260384013511c",
            "jvm": "d767014ad0c9a27d27d26fd38e7afa030aee0d141338f108781ff02ecf2fdab5",
            "linux_arm64": "4a9bbacfa49a75cf8131cb1dcbcabdee27678ea852cf0c8f585fc3d9c7ec8139",
            "linux_x64": "655c51654864ba754ba07627e8754c7e50d8d59bebeef475ba17eeea5f42ed00",
            "macos_arm64": "45db01d52aa6b74aa9f583aadbab12aafcb4096187db7fce6efcc87687bb841e",
        },
    )
    published_library(
        name = "kotlin_mpp_io_bytestring",
        artifact = "org.jetbrains.kotlinx:kotlinx-io-bytestring:0.9.0",
        sha256 = {
            "ios_arm64": "74dca8ba775187563408053063faa390a2afd9ff69103e0f088c960980f54e3d",
            "ios_simulator_arm64": "528ae39581d47b27bbbcb394b309e5b5bd6f49ff839be76b265dcc010796b647",
            "jvm": "43a8c9d7c5460622c4ffe7e7c9443736af1a69183316b532de78a9aafa86b636",
            "linux_arm64": "884b7213d2010b95f6e142e48959fa3058866fb4d38ceedf37b7979bd2fe1161",
            "linux_x64": "1120c85b264e7c4181bfb9a45971336f0e8c116cc5ac033d5d07ce62b0a84fb4",
            "macos_arm64": "827d2c87e23472b1986904b5bb01ba80d8adeecc98a15f602c01b85e3d3cb6fb",
        },
    )
    published_library(
        name = "kotlin_mpp_io_core",
        artifact = "org.jetbrains.kotlinx:kotlinx-io-core:0.9.0",
        sha256 = {
            "ios_arm64": "2b9969d0d2ca25051391ed9f019787c00bdd5a52c993a0b350dce998f4bba7ea",
            "ios_simulator_arm64": "01dbcf80c33b534e77bf0b224c1da9d27968fc342492e0c459cf5d0a9e0dabe1",
            "jvm": "338872148faa4a44acc9bfa91343813d51784e8d47f005ad4406647297f85041",
            "linux_arm64": "6db0b445b062e14483b294837c5c6584fe64bfa3fcd431880ab1ee32d903b78a",
            "linux_x64": "e05e5359a61de94640cc92269a7fae7519409ccb97543e85abc2a332dbed7aee",
            "macos_arm64": "cbaeee1ea6161c1570c020b9b2568394a754008082194191091c5a2e1f8719fc",
        },
        deps = ["@kotlin_mpp_io_bytestring"],
    )
    published_library(
        name = "kotlin_mpp_serialization_core",
        artifact = "org.jetbrains.kotlinx:kotlinx-serialization-core:1.10.0",
        sha256 = {
            "ios_arm64": "a879b7a7321480c5d6cd99666cb956de87bff4da5539f896d102ed9aaec5bb98",
            "ios_simulator_arm64": "cfad348ed9c6cf80cf9df61a73a69a7c451b105fb7cb83a5075c5caac1f90753",
            "jvm": "14d6f27ce28f61ebc4a516d562f911b7bc01cfbe5397fb884c45ea0db044c635",
            "linux_arm64": "90c177cd5807ece1e6fe5a4d023c5fe7e7911f53ba98fa2d1a40c3a1fdf778ac",
            "linux_x64": "f05a4bc37588db9474a106109d92086136a1eff7712d83ffa1b8bc1fade7659e",
            "macos_arm64": "9ab8dc4d27db94e4f32cb531e857b41c8258603e873a7f8ca9fd23877ef5a38f",
        },
    )
    published_library(
        name = "kotlin_mpp_rpc_native_shims_annotation",
        artifact = "org.jetbrains.kotlinx:kotlinx-rpc-native-shims-annotation:0.1.0",
        sha256 = {
            "ios_arm64": "c9a60049d6babd8b0dff189756477ea4de6154b1f53ddd748eb0ae8385b4fb3a",
            "ios_simulator_arm64": "dd83bd531532b30f6080f1a57fda2a5a8c45546ac5647b5a491128463bf95501",
            "linux_arm64": "d7ba45a3659b57bfeb40267a874dd01530a78a483d1119e71656e3f9b61a36f5",
            "linux_x64": "68c4bf968488c0ea5a55939202e60b18e6eb419c7090f9182c2db3ab9d7c31d0",
            "macos_arm64": "32009340917662d945f2fa1fe0bf2aba7fab53dabcad085c909087103acf9888",
        },
        repositories = _REPOSITORIES,
    )
    published_library(
        name = "kotlin_mpp_rpc_protobuf_shim",
        artifact = "org.jetbrains.kotlinx:kotlinx-rpc-protobuf-shim:35.1-3",
        sha256 = {
            "ios_arm64": "7605a51f8d93db6e4b393bcc4f2545ff472273852c234d7d52656f11e55cfed1",
            "ios_arm64:cinterop-libprotowire": "311b9febde5bf7b37fffdc8ad6b915bf351165b3b23d34b2ed310ffc5c8048c7",
            "ios_simulator_arm64": "8dd4db02046dde28f34248f92f791857d2cbfd46fb01da56f236dc6f93cc6ec4",
            "ios_simulator_arm64:cinterop-libprotowire": "4bbfb4221fdd6488c3b432304146d21cbe4ab0f3c36de5edc542967031c35b9a",
            "linux_arm64": "7ccc910bb430c7e6a841dcb076620ec6a55a9193c8663639d442e06283f2c7cc",
            "linux_arm64:cinterop-libprotowire": "b646fe08090d8453d46bf29c74c30d6f7f7cb8837b094e60fd4ec8bb341474a1",
            "linux_x64": "7645142c8189d719505b81317a88ec3e8b66983d788de07568e191098b75f743",
            "linux_x64:cinterop-libprotowire": "5ec62db520474f836ed9876e57455cb233864c4bc76123d9d19663312d9e2bf4",
            "macos_arm64": "c3b00a17108b41d98cb2caa72bbc78cea4895c0f6b93d39f126a8e9beca684db",
            "macos_arm64:cinterop-libprotowire": "05f413c91a64f3d8fa195f4917d025148167581326b17d24f11eee5214634311",
        },
        deps = ["@kotlin_mpp_rpc_native_shims_annotation"],
        repositories = _REPOSITORIES,
    )
    published_library(
        name = "kotlin_mpp_rpc_utils",
        artifact = "org.jetbrains.kotlinx:kotlinx-rpc-utils:0.11.0-grpc-191",
        sha256 = {
            "ios_arm64": "1db6056d0559c7c636f0234c04bf9cc52ce935870f95037243c65ed2fdd0f8cd",
            "ios_simulator_arm64": "10d9f3013f2f392614b59833f8a207e4eb9b6389c987069f98d30a4ee157f478",
            "jvm": "459db34788ba9145dac3fe02f43f0c35922ac24782e122f4d607cfc45e4bb739",
            "linux_arm64": "9f2e62bb8b4d67d25a1b5859d3c90614cbc2a1241e1f6c8d03f288fa99643696",
            "linux_x64": "d9b67bac9c4c5983ffa8ad1c1f484da375e46858067b9c1656e2eee4a8778d43",
            "macos_arm64": "978433d17eda2700c766d166b52eaf130b3082f1fad01affdc4ffffd682dae72",
        },
        deps = ["@kotlin_mpp_atomicfu", "@kotlin_mpp_coroutines_core"],
        repositories = _REPOSITORIES,
    )
    published_library(
        name = "kotlin_mpp_rpc_core",
        artifact = "org.jetbrains.kotlinx:kotlinx-rpc-core:0.11.0-grpc-191",
        sha256 = {
            "ios_arm64": "79c52876c6330c5813dd344a0944e8fdf7e6336a7b98d2dee423d2bc36ab933e",
            "ios_simulator_arm64": "10f46cc5d4c74f4d6fbb6b172adc0aaf9b2ec734dcea2775937cb405fba4fade",
            "jvm": "62d42c8267369ee4ef4e2f685349eb92545d2628dac07355c2b9be5e60f44843",
            "linux_arm64": "11031730cbd40a768d65780873b3eb2099dc54a76f2c98f281aef7a08d3cb94e",
            "linux_x64": "3f4f3391ba88230e5ec99fec9a1b7e3e0be444bb31f1c5705440627e5e7e0cb6",
            "macos_arm64": "27460104b0d79e796618c1b922b63fe769f4d36f250c4cf38b97555ea17df860",
        },
        deps = ["@kotlin_mpp_reflect", "@kotlin_mpp_atomicfu", "@kotlin_mpp_coroutines_core", "@kotlin_mpp_rpc_utils", "@kotlin_mpp_serialization_core"],
        repositories = _REPOSITORIES,
    )
    published_library(
        name = "kotlin_mpp_rpc_grpc_marshaller",
        artifact = "org.jetbrains.kotlinx:kotlinx-rpc-grpc-marshaller:0.11.0-grpc-191",
        sha256 = {
            "ios_arm64": "d14a5cfce09561f59c133905ece4efa5e624d471fb17117591ca2db1ba9f2d66",
            "ios_simulator_arm64": "9b65b775dd28ce3ab009a381938c827fde54d0f997e562ea633f77c1135636d9",
            "jvm": "91953b368b8a54128792e7c317979a2f8d9383d7fec7fb05f203220e34088745",
            "linux_arm64": "f581f66bdbceadd99c0af0739ae88e0c7a89ee5e15e8ce6c3f9870f5c192dd1b",
            "linux_x64": "dc1f48068752c3751fc06c1f8500e2f30ad0fa3593776533ccf2040408acf8f1",
            "macos_arm64": "8ed2e7a65e422cc9422d25e7c942ff69d8fffcc9ab1c4c0aca0c1ddd9ce77a2b",
        },
        deps = ["@kotlin_mpp_io_core", "@kotlin_mpp_rpc_core"],
        repositories = _REPOSITORIES,
    )
    published_library(
        name = "kotlin_mpp_rpc_protobuf_lite",
        artifact = "org.jetbrains.kotlinx:kotlinx-rpc-protobuf-lite:0.11.0-grpc-191",
        sha256 = {
            "ios_arm64": "ed9aa9eabef59da9098f1dbfea68869d36243b329b16257392f264e13338a94f",
            "ios_simulator_arm64": "c6c943c9f6f094a0ed5783d075fa61e431322030a0b9b078d190ba8723d0231c",
            "jvm": "dcb15c4529cb51458f4ec1eed5d9a98bb9710ef7b76841024b705cf2fcceb19a",
            "linux_arm64": "b7eabc20e28a57d69c51a7ecdf4962a718c3497e7dedadee4e386b28bea2c610",
            "linux_x64": "87b99dfd5a85b73ee6e02f686cb8363b1ad15c5d2ff9628eb3d55a66ca6ab997",
            "macos_arm64": "1de772a906e36cf0116d3c1efd04b7b20cc6af73268cb719b430ef224b38bbb3",
        },
        deps = ["@kotlin_mpp_protobuf_javalite", "@kotlin_mpp_collections_immutable", "@kotlin_mpp_io_core", "@kotlin_mpp_rpc_grpc_marshaller", "@kotlin_mpp_rpc_protobuf_shim", "@kotlin_mpp_rpc_utils"],
        repositories = _REPOSITORIES,
    )
    published_library(
        name = "kotlin_mpp_rpc_protobuf_wkt",
        artifact = "org.jetbrains.kotlinx:kotlinx-rpc-protobuf-wkt:0.11.0-grpc-191",
        sha256 = {
            "ios_arm64": "20861648d3a16446470b804a99303814762dbf5e0c2dcb8438cdee8ad8b5b2a9",
            "ios_simulator_arm64": "e41d4c5a1e5e78fab6cd388c4933f35b25ed564cc05ba45f43393aada253fd1d",
            "jvm": "b87d1d00acbbcb94d72a121edf0d0cbb0aaaf992528c9cfe3b9efdcd855516de",
            "linux_arm64": "40b9082429652994ddc16eb84659feb0f35c892cfe0d3784ff8682bc2d14b367",
            "linux_x64": "f80eb7eb9cd55826c8a273b924fd09b2c78573bc9e95c3a7984591d602a16902",
            "macos_arm64": "25acfe677af2521b50e409b800b36b0c7d9770c7514d5395d915fffbe101ebfe",
        },
        deps = ["@kotlin_mpp_rpc_protobuf_lite"],
        repositories = _REPOSITORIES,
    )
    published_library(
        name = "kotlin_mpp_rpc_protobuf",
        artifact = "org.jetbrains.kotlinx:kotlinx-rpc-protobuf:0.11.0-grpc-191",
        sha256 = {
            "ios_arm64": "e111e0f7c865051447c45298b8cc8f741411d228329a9d73a07b4c5e20dd6147",
            "ios_simulator_arm64": "98210e60764e68a892384d4d25fe01daa1dc42ae6780d21623b18ba6084f46ce",
            "jvm": "364597364795e09f584ea085048f08d44b1c549fde5e325dba67971365acd6a8",
            "linux_arm64": "50e18da293cbbdb126e2bcc26937a959ec616c85bd826efca9e1ecebbf39ac69",
            "linux_x64": "e2b904e6a7bd7daeb03817ecac79a3461d82a445133f653bb7e09dbb1d31d90f",
            "macos_arm64": "42a7519f79c3fd3340e6c1d090a9af0b60db914113265cc8c570a53e2364ce6e",
        },
        deps = ["@kotlin_mpp_rpc_grpc_marshaller", "@kotlin_mpp_rpc_protobuf_lite", "@kotlin_mpp_rpc_protobuf_wkt"],
        repositories = _REPOSITORIES,
    )
    published_library(
        name = "kotlin_mpp_rpc_grpc_core_shim",
        artifact = "org.jetbrains.kotlinx:kotlinx-rpc-grpc-core-shim:1.81.1-3",
        sha256 = {
            "ios_arm64": "904c99110ee279a93219dff220f0c460a01f2ba346547ab785c6b2c6a409f8f1",
            "ios_arm64:cinterop-grpcCoreInterop": "18cc86bf5fa93062124e836fef33f74babb8b4562adef99766903a7e8aed1394",
            "ios_simulator_arm64": "5e084bd4c35fd3b291d7797b5e0d58f20832788e264d7fd754eb3962624c1e36",
            "ios_simulator_arm64:cinterop-grpcCoreInterop": "ac1809b1143793caf2e4b94b8f4de3d5d1a0cafff63f524e7e4c90376fcfc242",
            "linux_arm64": "7d83c320d162e009ce5e69573067506e9dc6633f32a3c1e8f4e7bd70fb593b82",
            "linux_arm64:cinterop-grpcCoreInterop": "7e9b6aa5c699d29f45a5c819eefe4923110639d073841ab41ae053c4d1e17e8a",
            "linux_x64": "c61f9dce7010f4a80e0c4041fa6c525020ef9ee2b160f5df6220166f4b61b8bd",
            "linux_x64:cinterop-grpcCoreInterop": "33c028848919deca97eab4bc417737e2e890d379eba5830456254c2b691ea707",
            "macos_arm64": "571d48ea01c0cdbb7b4c92daf2e716a88b29096fbd849e36ac9e227a71e97b7f",
            "macos_arm64:cinterop-grpcCoreInterop": "8a068219e1b6cfaf210ec6adb937bc6cbef284d1c72c0373a8618fccc12c187f",
        },
        deps = ["@kotlin_mpp_rpc_native_shims_annotation"],
        repositories = _REPOSITORIES,
    )
    published_library(
        name = "kotlin_mpp_rpc_grpc_core",
        artifact = "org.jetbrains.kotlinx:kotlinx-rpc-grpc-core:0.11.0-grpc-191",
        sha256 = {
            "ios_arm64": "939606a1d5929e176116e9e54451bfea6d3a63d9e34a8acd87e25d5b2a7fdf90",
            "ios_simulator_arm64": "2ff448fbefa7a204feea0e61ffb26f6b6fd1957bcc553c6f3ac1f1a75ff14d59",
            "jvm": "1016ce62ea65dc04ca605fca3bad8f65e4ac189fff3b5e06807fb2000c1c8716",
            "linux_arm64": "79bc334678505030d8b4e23ef1345f4b8eef832cb44e44eb95600f0162455797",
            "linux_x64": "af68531e43c58f7e134f8f00d401ce337888900e4f39dcef3ef18f90cb0be7e2",
            "macos_arm64": "07dde0c666f391689291cb7af82469ec3190e06d485d880a54ddd06e5b17d29e",
        },
        deps = ["@kotlin_mpp_atomicfu", "@kotlin_mpp_coroutines_core", "@kotlin_mpp_io_core", "@kotlin_mpp_rpc_core", "@kotlin_mpp_rpc_grpc_core_shim", "@kotlin_mpp_rpc_grpc_marshaller", "@kotlin_mpp_rpc_protobuf_lite", "@kotlin_mpp_rpc_utils"],
        jvm_deps = [Label("//kotlin_mpp/grpc:grpc_java")],
        repositories = _REPOSITORIES,
    )
    published_library(
        name = "kotlin_mpp_rpc_grpc_client",
        artifact = "org.jetbrains.kotlinx:kotlinx-rpc-grpc-client:0.11.0-grpc-191",
        sha256 = {
            "ios_arm64": "d9e6a80e57904caf91e7bd63f9191b539b7493212b400c80cf5334e96374e088",
            "ios_simulator_arm64": "4448cb820bc4f001579959785c8a4444499ad453e538810611731261224ff692",
            "jvm": "20c44e93a810c413d5a92ad64f9e830450aefb122dbc3ccff583041e0ada2da0",
            "linux_arm64": "421398e472e9138ebc83bb45da1af89e93b718e220f5f2840d7351d574d56886",
            "linux_x64": "71ef282c79bacb07b53c0baf1a068b5368d0d9fd23067326439d78978b4299f0",
            "macos_arm64": "956b7ed9401f3fc4e76c53295a267fbee53710f7c091dc3b9d1f0fd065a3b6c2",
        },
        deps = ["@kotlin_mpp_atomicfu", "@kotlin_mpp_rpc_grpc_core"],
        repositories = _REPOSITORIES,
    )
    published_library(
        name = "kotlin_mpp_rpc_grpc_server",
        artifact = "org.jetbrains.kotlinx:kotlinx-rpc-grpc-server:0.11.0-grpc-191",
        sha256 = {
            "ios_arm64": "a9ec502546fdbb4a3f711228f0771aa2b2ce0e7fe46b852b8dffd34ebb025e0d",
            "ios_simulator_arm64": "090b9cdddca9c436b48ab971ead3e074aadabdcbae7a2a32f610bf866645a2c2",
            "jvm": "b28e2d3a99aa84382e1cb5198d94821fc70a7dfbefe231bda5370236890585e5",
            "linux_arm64": "88a189736c0bc88e1a2c6498fb05e3902ef6db9a566576d99babb74dacbc337e",
            "linux_x64": "5aff6b6847cecd260e625435501efc40eeb672f6b3b6a47d6b0d6e6815b86c7f",
            "macos_arm64": "fb5f66a056688f4aa4cfe1d0c01c9fd19afccbe5a4ae450642b078863dbff1f9",
        },
        deps = ["@kotlin_mpp_atomicfu", "@kotlin_mpp_rpc_grpc_core"],
        repositories = _REPOSITORIES,
    )

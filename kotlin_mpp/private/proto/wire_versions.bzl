"""Square Wire: its compiler, and the libraries that generated code needs."""

load("@bazel_tools//tools/build_defs/repo:http.bzl", "http_file")
load("//kotlin_mpp/private:library_repository.bzl", "published_library")

WIRE_VERSION = "7.2.2"

def wire_repositories():
    """Declares the repositories of Wire: its compiler and libraries."""
    http_file(
        name = "kotlin_mpp_wire_compiler",
        downloaded_file_path = "wire-compiler.jar",
        sha256 = "2f6cf7837d79a068024f9e2526b3f6060fd9c97cecf7edf240da0eb43a7870dc",
        urls = ["https://repo1.maven.org/maven2/com/squareup/wire/wire-compiler/{v}/wire-compiler-{v}-jar-with-dependencies.jar".format(v = WIRE_VERSION)],
    )
    published_library(
        name = "kotlin_mpp_okio",
        artifact = "com.squareup.okio:okio:3.18.2",
        sha256 = {
            "ios_arm64": "85ab866beb315df312ee256fea44d2f611db4667a77a3eaf86e10e2b436ce430",
            "ios_simulator_arm64": "4afd69825b9cd1607b7a173ad7af2d059ca130fc01c6149cd8e1659823be2882",
            "js": "1f2e6a182c8623ea15943f5c92a4ccc9ae7a8ff398a41c5bfca84118c38ac043",
            "jvm": "681fed549d1d2c63710f42c9eab433d642c71af778babd67035c50f8c425aaff",
            "linux_arm64": "ed1cb1f3d3abc20269551b7e751a2550d801afad9a473534d43c872428570e4a",
            "linux_arm64:cinterop-linux": "97aeb85319d0fcd51cc0f0c1c5d8c3b69e01f5a2802000927079f505186ec06a",
            "linux_x64": "887cf8fdf4c69077524eec2adbec5e29325f862e6c1ac48157249b07d93ad90f",
            "linux_x64:cinterop-linux": "9dc85712bfef87829b53fdba3d6272a72595083b1d7ea39db9df2473c80e7f66",
            "macos_arm64": "03eef65b5b017dd01251d45dbc47ccdf3cb66d8ac2741b7ba45e4c091f7edb52",
            "mingw_x64": "ef2fa0becd258ef441cd0a934679f638eb7b6b992ab6239b8f9385ac4768119b",
        },
    )
    published_library(
        name = "kotlin_mpp_wire_runtime",
        artifact = "com.squareup.wire:wire-runtime:" + WIRE_VERSION,
        sha256 = {
            "ios_arm64": "d0cca4c7f4aa10b866f3be645149bc12f0cb0e10ba801d51560d0786c02b7a7f",
            "ios_simulator_arm64": "ee19823e76fd209387f513c42ed3ed00a427c3fe2dbadd692d6a4a9478a71f98",
            "js": "91172430cd6d1defd61ba6b354bfab8f0176712148b4af182b3be48c5a5c5115",
            "jvm": "ef50d01b93f7321881606c0ea9f2497e0266d5c7e403d03940da34ed143265b8",
            "linux_arm64": "03b39409e412a9fddabf1674f82ef3d03558396217af6a1ab87abb250b970efd",
            "linux_x64": "082e91aa2a7f04d884f80703383adaad923dbe109ee136551cf7666ee7ce3768",
            "macos_arm64": "949489397c6fa4c4d2e5f024a03d4ad557f7b1933927b5472b05646a67efb8a5",
            "mingw_x64": "7698ee4a70b5a370a987e585efa46a3f6fa4a72389f9ca159e5efeb962ff45aa",
        },
        deps = ["@kotlin_mpp_okio"],
    )
    published_library(
        name = "kotlin_mpp_okhttp",
        artifact = "com.squareup.okhttp3:okhttp:5.5.1",
        sha256 = {
            "jvm": "4039527bd1f2e40b66e20b0e52c689cf56074b938ea02678141495f5160f1047",
        },
        deps = ["@kotlin_mpp_okio"],
    )
    published_library(
        name = "kotlin_mpp_wire_grpc_client",
        artifact = "com.squareup.wire:wire-grpc-client:" + WIRE_VERSION,
        sha256 = {
            "ios_arm64": "0301a96f1a63c2dca7044c7f0391271c584df7cafcdf7963aa11f878aa2408cf",
            "ios_simulator_arm64": "1e7c00f5dd096181a110da76373b7c703c211b83a164fc36641535ac1af29782",
            "js": "7d0bd55490a2f531021e810f894ff11fb104bc73444e14feedaeaa68909e3de5",
            "jvm": "625892e9197bc7665bd1e741e52d8d9b5b0e6ab3d95b0e2cc6e2af9b1ea353bb",
            "linux_x64": "8b38473c2b7ad3561aa15df957eb1cc67d6f11af4886af18e7c61b2f0fe5b351",
            "macos_arm64": "898dfa531692a6799f57e1ca1920d32517bfaf8c6bfcb8dc54369c9d7cd1a200",
            "mingw_x64": "becb62f64a6dd46cfa4a3c515a30f81cb3dd3f11aa792382533e9a906ca25863",
        },
        deps = ["@kotlin_mpp_coroutines_core", "@kotlin_mpp_okhttp", "@kotlin_mpp_wire_runtime"],
    )

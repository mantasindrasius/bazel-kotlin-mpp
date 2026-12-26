"""The machines that Kotlin/Native builds on, its targets, and the archives needed to build for them."""

_BASE = "https://download.jetbrains.com/kotlin/native/"
_RELEASE = "https://github.com/JetBrains/kotlin/releases/download/v{version}/"

def _dep(dir, sha256, path = "", ext = ".tar.gz"):
    return struct(dir = dir, sha256 = sha256, url = _BASE + path + dir + ext)

_GCC_ARM32 = "arm-unknown-linux-gnueabihf-gcc-8.3.0-glibc-2.12.1-kernel-4.9-1"
_GCC_ARM64 = "aarch64-unknown-linux-gnu-gcc-8.3.0-glibc-2.25-kernel-4.9-2"
_GCC_X64 = "x86_64-unknown-linux-gnu-gcc-8.3.0-glibc-2.19-kernel-4.9-2"
_MINGW = "msys2-mingw-w64-x86_64-2"

# What konan.properties of Kotlin 2.5.0 names for each host. The key names the repository kotlin_native_<key>. The
# compiler looks each archive up by the name of its directory. Windows takes the sysroots as zip files: the tar files
# hold symbolic links, which Windows cannot always create.
KONAN_DEPS = {
    "android_sysroot": _dep("target-sysroot-1-android_ndk", "7dafa395f57c72dd728ad032516903fd711c1f2f1eaeaf997065431eec65ff36"),
    "android_sysroot_zip": _dep("target-sysroot-1-android_ndk", "a79507c524fa6f2007480541d51b963eb6082a8d795c4d4d4506f23b0665cadb", ext = ".zip"),
    "android_toolchain_linux_x64": _dep("target-toolchain-2-linux-android_ndk", "c53c127a26eec3e471a2f8fcb88484b8b22832aafd9115205b33beb84255dd10"),
    "android_toolchain_macos_arm64": _dep("target-toolchain-2-osx-android_ndk", "86bf266c7910af605a40d127d952cb45db0280399a79851d485f369981baebce"),
    "android_toolchain_mingw_x64": _dep("target-toolchain-2-windows-android_ndk", "d7cd83e42e15e259fc1f8e390664d0fd9140f9f7f7ba664665dd1715779dc105", ext = ".zip"),
    "gcc_linux_arm32_hfp": _dep(_GCC_ARM32, "7e7f45de53b75add23ce2c372601ba75d8456dbc6496ea72ff228b8b15f376d9"),
    "gcc_linux_arm32_hfp_zip": _dep(_GCC_ARM32, "b6a05650656054ce6930da5813fbd84a2e907dbef95ae0039b393896d6d26bc6", ext = ".zip"),
    "gcc_linux_arm64": _dep(_GCC_ARM64, "a026ede10b5dc2f2dcba91115338040ba62558ca14cf1a18cfba50768b245385"),
    "gcc_linux_arm64_zip": _dep(_GCC_ARM64, "80f29d4dcbbd9940034d6367fcdad79804fc522c277512f241379af4f54ef8b2", ext = ".zip"),
    "gcc_linux_x64": _dep(_GCC_X64, "a048397d50fb5a2bd6cc0f89d5a30e0b8ff0373ebff9c1d78ce1f1fb7f185a50"),
    "gcc_linux_x64_zip": _dep(_GCC_X64, "17cccf0c8c9309807c1189e3318a21c8f8687cf59e1200457863a7c73727ce7a", ext = ".zip"),
    "libffi_linux_x64": _dep("libffi-3.2.1-2-linux-x86-64", "9d817bbca098a2fa0f1d5a8b9e57674c30d100bb4c6aeceff18d8acc5b9f382c"),
    "libffi_macos_arm64": _dep("libffi-3.3-1-macos-arm64", "8ca0102ad5b626e8b1699f311ab098354a90154ea3e44951f28ebdd256862ba9"),
    "libffi_mingw_x64": _dep("libffi-3.3-windows-x64-1", "b8755071acbf29b69a7cfe3ec00269567531b5dd9e342b9dcc97d2c1f0b551ed", ext = ".zip"),
    "lldb_linux_x64": _dep("lldb-4-linux", "b1e145c859f44071f66231cfc98c8c16a480cbf47139fcd5dd2df4bf041fdfda"),
    "lldb_macos_arm64": _dep("lldb-4-macos", "069193359103d4e4a4653f236e7a963e266a4a366905e858d4a68e701f43866e"),
    "lldb_mingw_x64": _dep("lldb-2-windows", "5bad08298f1149fbb00b7b94bcb7f115702e760793688d14c9c1da3d34a75d5f", ext = ".zip"),
    "llvm_linux_x64": _dep("llvm-21-x86_64-linux-essentials-116", "0b1f290214dd7ec20e2506210967e0ebd735cdefc3a3b4485bbccb439fa78e5b", "resources/llvm/21-x86_64-linux/"),
    "llvm_macos_arm64": _dep("llvm-21-aarch64-macos-essentials-97", "62fd78f090353aa7b2c6601ad6f95bd7a0b0558b18f86978043cc878321b408a", "resources/llvm/21-aarch64-macos/"),
    "llvm_mingw_x64": _dep("llvm-21-x86_64-windows-essentials-150", "7ec876d1fd5e02a6fbfe0a8d511566255bc72816a0859211878f97f297f42eb1", "resources/llvm/21-x86_64-windows/", ".zip"),
    "mingw_x64": _dep(_MINGW, "50b7c3b4c91661753e2c23de00d4d7d113264c947f7ec6836eac085e16f602e8"),
    "mingw_x64_zip": _dep(_MINGW, "4bf54a7d7e30c8236734535aaa5f0465a67aac46f188cb1794ec193511c35eba", ext = ".zip"),
    "qemu_arm32": _dep("qemu-arm-static-5.1.0-linux-2", "c30cd8c3e0c0cb63ee39d19fa48590fd6b53558d692008aaa4c5e463f196a9ec"),
    "qemu_arm64": _dep("qemu-aarch64-static-5.1.0-linux-2", "87b618ef95bc9883069c47ee625e287d1c38154e94bc7de7df8706d57e3e50e5"),
}

# Keys are the compiler's own target names.
KONAN_TARGETS = {
    "android_arm32": ["@platforms//os:android", "@platforms//cpu:armv7"],
    "android_arm64": ["@platforms//os:android", "@platforms//cpu:aarch64"],
    "android_x64": ["@platforms//os:android", "@platforms//cpu:x86_64"],
    "android_x86": ["@platforms//os:android", "@platforms//cpu:x86_32"],
    "ios_arm64": ["@platforms//os:ios", "@platforms//cpu:aarch64", "@apple_support//constraints:device"],
    "ios_simulator_arm64": ["@platforms//os:ios", "@platforms//cpu:aarch64", "@apple_support//constraints:simulator"],
    "linux_arm32_hfp": ["@platforms//os:linux", "@platforms//cpu:armv7"],
    "linux_arm64": ["@platforms//os:linux", "@platforms//cpu:aarch64"],
    "linux_x64": ["@platforms//os:linux", "@platforms//cpu:x86_64"],
    "macos_arm64": ["@platforms//os:macos", "@platforms//cpu:aarch64"],
    "mingw_x64": ["@platforms//os:windows", "@platforms//cpu:x86_64"],
}

# The names that Android gives to its targets, for the directories of an AAR or APK.
ANDROID_ABIS = {
    "android_arm32": "armeabi-v7a",
    "android_arm64": "arm64-v8a",
    "android_x64": "x86_64",
    "android_x86": "x86",
}

def _dist(platform, sha256, ext = ".tar.gz"):
    return struct(
        dir = "kotlin-native-prebuilt-%s-{version}" % platform,
        sha256 = sha256,
        url = _RELEASE + "kotlin-native-prebuilt-{version}-%s%s" % (platform, ext),
    )

def _host(name, dist, links, deps = [], emulators = {}, simulators = [], android_sysroot = "android_sysroot"):
    """Describes a build machine.

    Args:
        name: the host's name, which is that of the target it runs.
        dist: the compiler distribution, from `_dist`.
        links: for each target that this host can link programs for, the extra archives needed.
        deps: archives needed for every target, besides LLVM, libffi and LLDB.
        emulators: for each target that needs one to run here: its archive, the file in it, and the sysroot's path.
        simulators: the targets whose programs run in a simulator of Xcode.
        android_sysroot: the archive with Android's system libraries. Every host links for Android.
    """
    common = [tool + "_" + name for tool in ["libffi", "lldb", "llvm"]] + deps
    links = links | {target: [android_sysroot, "android_toolchain_" + name] for target in ANDROID_ABIS}
    return struct(
        constraints = KONAN_TARGETS[name],
        dist = dist,
        emulators = emulators,
        links = {target: common + extra for target, extra in links.items()},
        simulators = simulators,
    )

# JetBrains publishes the compiler for these machines only. Each compiles libraries for every target. Linking for an
# Apple target needs Xcode, which only a Mac has.
KONAN_HOSTS = {
    "linux_x64": _host(
        "linux_x64",
        dist = _dist("linux-x86_64", "1f45603592211f0bd5c23d31f9846625de4bc16a68c7c50011e2e1a82782c253"),
        deps = ["gcc_linux_x64"],
        # An emulator that crashes even on a C program, qemu_arm32, is not used for tests, but linking wants it present.
        links = {
            "linux_arm32_hfp": ["gcc_linux_arm32_hfp", "qemu_arm32"],
            "linux_arm64": ["gcc_linux_arm64", "qemu_arm64"],
            "linux_x64": [],
            "mingw_x64": ["mingw_x64"],
        },
        emulators = {
            "linux_arm64": struct(
                dep = "qemu_arm64",
                file = "qemu-aarch64",
                sysroot = "aarch64-unknown-linux-gnu/sysroot",
                sysroot_dep = "gcc_linux_arm64",
            ),
        },
    ),
    "macos_arm64": _host(
        "macos_arm64",
        dist = _dist("macos-aarch64", "70c5e9fd067b3f687ab9f176842b353972cbd675945cf2ed4a1f298c21112d19"),
        links = {
            "ios_arm64": [],
            "ios_simulator_arm64": [],
            "linux_arm32_hfp": ["gcc_linux_arm32_hfp"],
            "linux_arm64": ["gcc_linux_arm64"],
            "linux_x64": ["gcc_linux_x64"],
            "macos_arm64": [],
            "mingw_x64": ["mingw_x64"],
        },
        simulators = ["ios_simulator_arm64"],
    ),
    "mingw_x64": _host(
        "mingw_x64",
        dist = _dist("windows-x86_64", "d1634541e7ec7f11db597f89c63f5cd7ef06a530626a58c41536bc18a2dfc7af", ".zip"),
        android_sysroot = "android_sysroot_zip",
        deps = ["mingw_x64_zip"],
        links = {
            "linux_arm32_hfp": ["gcc_linux_arm32_hfp_zip"],
            "linux_arm64": ["gcc_linux_arm64_zip"],
            "linux_x64": ["gcc_linux_x64_zip"],
            "mingw_x64": [],
        },
    ),
}

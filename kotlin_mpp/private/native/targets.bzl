"""The Kotlin/Native targets and the archives needed to build for them."""

_BASE = "https://download.jetbrains.com/kotlin/native/"

KONAN_DIST = struct(
    dir = "kotlin-native-prebuilt-linux-x86_64-{version}",
    sha256 = "1f45603592211f0bd5c23d31f9846625de4bc16a68c7c50011e2e1a82782c253",
    url = "https://github.com/JetBrains/kotlin/releases/download/v{version}/kotlin-native-prebuilt-{version}-linux-x86_64.tar.gz",
)

def _dep(dir, sha256, path = ""):
    return struct(dir = dir, sha256 = sha256, url = _BASE + path + dir + ".tar.gz")

# What konan.properties of Kotlin 2.5.0 names for a linux_x64 host. The key names the repository
# kotlin_native_<key>. The compiler looks each archive up by the name of its directory.
KONAN_DEPS = {
    "gcc_linux_arm32_hfp": _dep("arm-unknown-linux-gnueabihf-gcc-8.3.0-glibc-2.12.1-kernel-4.9-1", "7e7f45de53b75add23ce2c372601ba75d8456dbc6496ea72ff228b8b15f376d9"),
    "gcc_linux_arm64": _dep("aarch64-unknown-linux-gnu-gcc-8.3.0-glibc-2.25-kernel-4.9-2", "a026ede10b5dc2f2dcba91115338040ba62558ca14cf1a18cfba50768b245385"),
    "gcc_linux_x64": _dep("x86_64-unknown-linux-gnu-gcc-8.3.0-glibc-2.19-kernel-4.9-2", "a048397d50fb5a2bd6cc0f89d5a30e0b8ff0373ebff9c1d78ce1f1fb7f185a50"),
    "libffi": _dep("libffi-3.2.1-2-linux-x86-64", "9d817bbca098a2fa0f1d5a8b9e57674c30d100bb4c6aeceff18d8acc5b9f382c"),
    "lldb": _dep("lldb-4-linux", "b1e145c859f44071f66231cfc98c8c16a480cbf47139fcd5dd2df4bf041fdfda"),
    "llvm": _dep("llvm-21-x86_64-linux-essentials-116", "0b1f290214dd7ec20e2506210967e0ebd735cdefc3a3b4485bbccb439fa78e5b", "resources/llvm/21-x86_64-linux/"),
    "mingw_x64": _dep("msys2-mingw-w64-x86_64-2", "50b7c3b4c91661753e2c23de00d4d7d113264c947f7ec6836eac085e16f602e8"),
    "qemu_arm32": _dep("qemu-arm-static-5.1.0-linux-2", "c30cd8c3e0c0cb63ee39d19fa48590fd6b53558d692008aaa4c5e463f196a9ec"),
    "qemu_arm64": _dep("qemu-aarch64-static-5.1.0-linux-2", "87b618ef95bc9883069c47ee625e287d1c38154e94bc7de7df8706d57e3e50e5"),
}

_HOST_DEPS = ["gcc_linux_x64", "libffi", "lldb", "llvm"]

def _target(os, cpu, deps = [], emulator = None, sysroot = "", can_link = True, can_run = False):
    return struct(
        can_link = can_link,
        constraints = ["@platforms//os:" + os, "@platforms//cpu:" + cpu],
        deps = _HOST_DEPS + deps if can_link else [],
        can_run = can_run or emulator != None,
        emulator = emulator,
        sysroot = sysroot,
    )

# Keys are the compiler's own target names. Linking for an Apple target needs Xcode, so from Linux
# only its libraries can be compiled.
KONAN_TARGETS = {
    "linux_arm32_hfp": _target(
        "linux",
        "armv7",
        # Linking requires the emulator to be present. It is not used for tests: it crashes even on a C program.
        deps = ["gcc_linux_arm32_hfp", "qemu_arm32"],
    ),
    "linux_arm64": _target(
        "linux",
        "aarch64",
        deps = ["gcc_linux_arm64", "qemu_arm64"],
        emulator = ("qemu_arm64", "qemu-aarch64"),
        sysroot = "aarch64-unknown-linux-gnu/sysroot",
    ),
    "linux_x64": _target("linux", "x86_64", can_run = True),
    "macos_arm64": _target("macos", "aarch64", can_link = False),
    "mingw_x64": _target("windows", "x86_64", deps = ["mingw_x64"]),
}

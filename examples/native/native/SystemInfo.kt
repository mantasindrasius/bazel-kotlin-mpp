package example.system

import example.paths.separator

@OptIn(kotlin.experimental.ExperimentalNativeApi::class)
actual fun osName(): String = "${Platform.osFamily.name.lowercase()} ${Platform.cpuArchitecture.name.lowercase()}"

actual fun pathSeparator(): Char = separator

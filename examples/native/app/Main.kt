package example.app

import example.system.describe
import kotlinx.io.bytestring.encodeToByteString

fun main() {
    println("${describe()} (${describe().encodeToByteString().size} bytes)")
}

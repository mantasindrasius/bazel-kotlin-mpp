@file:OptIn(kotlinx.cinterop.ExperimentalForeignApi::class)

package example.formats

import kotlinx.cinterop.toKString

fun formats(): Set<String> = (0 until format_count()).map { format_name(it)!!.toKString() }.toSet()

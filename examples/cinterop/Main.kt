@file:OptIn(kotlinx.cinterop.ExperimentalForeignApi::class)

package example.words

fun main() {
    println("${count_distinct_words("To be or not to be")} words, paths use '${path_separator().toInt().toChar()}'")
}

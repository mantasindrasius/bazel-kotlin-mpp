@file:OptIn(kotlinx.cinterop.ExperimentalForeignApi::class)

package example.rust

fun main() {
    println("${count_distinct_words("To be or not to be")} words")
}

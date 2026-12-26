package example.greeter

actual fun greet(name: String): String = NativeGreeter.greet(name)

/** The Kotlin/Native side, in the library that `kt_native_shared_library` builds. */
internal object NativeGreeter {
    init {
        System.loadLibrary("greeter")
    }

    external fun greet(name: String): String
}

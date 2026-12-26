@file:OptIn(kotlinx.cinterop.ExperimentalForeignApi::class, kotlin.experimental.ExperimentalNativeApi::class)

package example.greeter

import kotlinx.cinterop.CPointer
import kotlinx.cinterop.cstr
import kotlinx.cinterop.invoke
import kotlinx.cinterop.memScoped
import kotlinx.cinterop.pointed
import kotlinx.cinterop.toKString
import platform.android.JNIEnvVar
import platform.android.jobject
import platform.android.jstring

/** What the JVM calls for `NativeGreeter.greet`: the name is Java_<package>_<class>_<function>. */
@CName("Java_example_greeter_NativeGreeter_greet")
fun greetFromJvm(env: CPointer<JNIEnvVar>, self: jobject, name: jstring): jstring? =
    env.newString(greet(env.readString(name)))

private fun CPointer<JNIEnvVar>.readString(string: jstring): String {
    val jni = pointed.pointed!!
    val chars = jni.GetStringUTFChars!!(this, string, null)!!
    return chars.toKString().also { jni.ReleaseStringUTFChars!!(this, string, chars) }
}

private fun CPointer<JNIEnvVar>.newString(string: String): jstring? =
    memScoped { pointed.pointed!!.NewStringUTF!!(this@newString, string.cstr.ptr) }

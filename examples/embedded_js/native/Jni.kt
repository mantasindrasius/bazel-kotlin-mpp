@file:OptIn(kotlinx.cinterop.ExperimentalForeignApi::class, kotlin.experimental.ExperimentalNativeApi::class)

package example.embeddedjs

import kotlinx.cinterop.CPointer
import kotlinx.cinterop.cstr
import kotlinx.cinterop.invoke
import kotlinx.cinterop.memScoped
import kotlinx.cinterop.pointed
import kotlinx.cinterop.toKString
import platform.android.JNIEnvVar
import platform.android.jobject
import platform.android.jstring

/** What the JVM calls for `NativeCode.greetFromJs`. */
@CName("Java_example_embeddedjs_NativeCode_greetFromJs")
fun greetFromJsForJvm(env: CPointer<JNIEnvVar>, self: jobject, name: jstring): jstring? =
    env.newString(greetFromJs(env.readString(name)))

private fun CPointer<JNIEnvVar>.readString(string: jstring): String {
    val jni = pointed.pointed!!
    val chars = jni.GetStringUTFChars!!(this, string, null)!!
    return chars.toKString().also { jni.ReleaseStringUTFChars!!(this, string, chars) }
}

private fun CPointer<JNIEnvVar>.newString(string: String): jstring? =
    memScoped { pointed.pointed!!.NewStringUTF!!(this@newString, string.cstr.ptr) }

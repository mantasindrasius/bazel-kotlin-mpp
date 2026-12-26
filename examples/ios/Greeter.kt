package example.greeter

import platform.UIKit.UIDevice

fun greet(name: String): String = "Hello $name from Kotlin/Native on ${UIDevice.currentDevice.systemName}"

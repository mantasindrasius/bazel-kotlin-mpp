#!/usr/bin/env bash
# Runs the JVM test of an example on the connected Android device or emulator, with the native library out of the AAR.
#
# Usage: run_on_device.sh [<package> <aar> <test> <library> <main class>], from the root of the workspace. <aar> is a
# kt_android_aar and <test> a java_binary, both in <package>. By default it runs the test of examples/android.
# Needs ANDROID_HOME, adb and unzip.
set -euo pipefail

if [[ $# -eq 0 ]]; then
  set -- examples/android greeter_android greeter_device_test greeter example.greeter.GreeterTestKt
elif [[ $# -ne 5 ]]; then
  echo "Usage: $0 [<package> <aar> <test> <library> <main class>]" >&2
  exit 2
fi
package="$1" aar="$2" test="$3" library="lib$4.so" main_class="$5"

bazel build "//$package:$aar" "//$package:${test}_deploy.jar"

d8="$(find "$ANDROID_HOME/build-tools" -name d8 | sort -V | tail -1)"
abi="$(adb shell getprop ro.product.cpu.abi | tr -d '\r')"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

unzip -q "bazel-bin/$package/$aar.aar" "jni/$abi/$library" -d "$work"
"$d8" --min-api 26 --output "$work/test.zip" "bazel-bin/$package/${test}_deploy.jar"

device="/data/local/tmp/$aar"
adb shell "rm -rf $device && mkdir -p $device"
adb push "$work/test.zip" "$work/jni/$abi/$library" "$device"

# Not by the exit code alone, which old versions of adb do not pass on.
output="$(adb shell "cd $device && dalvikvm64 -Djava.library.path=$device -cp $device/test.zip $main_class android" 2>&1)" || true
echo "$output"
grep -q '^PASSED' <<<"$output"

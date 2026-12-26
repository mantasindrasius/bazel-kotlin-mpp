#!/usr/bin/env bash
# Runs the test of this example on the connected Android device or emulator, with the native library out of the AAR.
#
# Usage: run_on_device.sh, from the root of the workspace. Needs ANDROID_HOME, adb and unzip.
set -euo pipefail

bazel build //examples/android:greeter_android //examples/android:greeter_device_test_deploy.jar

d8="$(find "$ANDROID_HOME/build-tools" -name d8 | sort -V | tail -1)"
abi="$(adb shell getprop ro.product.cpu.abi | tr -d '\r')"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

unzip -q bazel-bin/examples/android/greeter_android.aar "jni/$abi/libgreeter.so" -d "$work"
"$d8" --min-api 26 --output "$work/test.zip" bazel-bin/examples/android/greeter_device_test_deploy.jar

device=/data/local/tmp/greeter
adb shell "rm -rf $device && mkdir -p $device"
adb push "$work/test.zip" "$work/jni/$abi/libgreeter.so" "$device"

# Not by the exit code alone, which old versions of adb do not pass on.
output="$(adb shell "cd $device && dalvikvm64 -Djava.library.path=$device -cp $device/test.zip example.greeter.GreeterTestKt android" 2>&1)" || true
echo "$output"
grep -q '^PASSED' <<<"$output"

#!/usr/bin/env bash
# Builds a Swift program against the Kotlin framework and runs it in the iOS simulator.
#
# Usage: run_swift.sh, from the root of the workspace, on a Mac with Xcode and an iPhone simulator.
set -euo pipefail

bazel build //examples/ios:greeter_simulator

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
frameworks="$(bazel cquery --output=files //examples/ios:greeter_simulator)"

xcrun --sdk iphonesimulator swiftc -target arm64-apple-ios17.0-simulator \
  -F "$(dirname "$frameworks")" -framework Greeter -lc++ examples/ios/main.swift -o "$work/app"
kotlin_mpp/private/native/run_in_simulator.sh "$work/app"

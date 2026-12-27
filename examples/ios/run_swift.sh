#!/usr/bin/env bash
# Builds a Swift program against a Kotlin framework and runs it in the iOS simulator.
#
# Usage: run_swift.sh [<framework target> <Swift file>], from the root of the workspace, on a Mac with Xcode and an
# iPhone simulator. By default it runs main.swift of examples/ios.
set -euo pipefail

if [[ $# -eq 0 ]]; then
  set -- //examples/ios:greeter_simulator examples/ios/main.swift
elif [[ $# -ne 2 ]]; then
  echo "Usage: $0 [<framework target> <Swift file>]" >&2
  exit 2
fi
target="$1" program="$2"

bazel build "$target"

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
framework="$(bazel cquery --output=files "$target")"

xcrun --sdk iphonesimulator swiftc -target arm64-apple-ios17.0-simulator \
  -F "$(dirname "$framework")" -framework "$(basename "$framework" .framework)" -lc++ "$program" -o "$work/app"
kotlin_mpp/private/native/run_in_simulator.sh "$work/app"

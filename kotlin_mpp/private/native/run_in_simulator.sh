#!/usr/bin/env bash
# Runs a program in the first iPhone simulator that this Mac has.
#
# Usage: run_in_simulator.sh <program> <arguments>...
set -euo pipefail

# Bazel gives tests a home directory of their own, in which there are no simulators.
HOME="$(eval echo "~$(id -un)")"
export HOME

device="$(xcrun simctl list devices available | sed -nE 's/^ *iPhone.*\(([0-9A-F-]{36})\).*$/\1/p' | sed -n 1p)"
if [[ -z "$device" ]]; then
  echo "No iPhone simulator is available. Install one with: xcodebuild -downloadPlatform iOS" >&2
  exit 1
fi

program="$1"
shift
[[ "$program" == /* ]] || program="$PWD/$program"
# Standalone: without booting the device.
exec xcrun simctl spawn --standalone "$device" "$program" "$@"

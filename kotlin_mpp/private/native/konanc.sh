#!/usr/bin/env bash
# Runs a Kotlin/Native tool, konanc or cinterop, without network access.
#
# Usage: konanc.sh <tool> <java> <konan home> <name>=<dir>... -- <tool arguments>
#
# The compiler wants its LLVM, sysroots and so on in one data directory, and downloads what is missing. Bazel
# fetched them as separate repositories, so this links them into a temporary data directory and turns downloads off.
set -euo pipefail

tool="$1"
java="$2"
home="$PWD/$3"
shift 3

data="$(mktemp -d "${TMPDIR:-/tmp}/konan.XXXXXXXX")"
trap 'rm -rf "$data"' EXIT
mkdir "$data/dependencies"
touch "$data/dependencies/.extracted"
while [[ "$1" != "--" ]]; do
  ln -s "$PWD/${1#*=}" "$data/dependencies/${1%%=*}"
  echo "${1%%=*}" >>"$data/dependencies/.extracted"
  shift
done
shift

# The two tools parse the same option differently.
offline=(-Xoverride-konan-properties=airplaneMode=true)
[[ "$tool" != cinterop ]] || offline=(-Xoverride-konan-properties airplaneMode=true)

# The same JVM options as run_konan of the distribution.
KONAN_DATA_DIR="$data" LIBCLANG_DISABLE_CRASH_RECOVERY=1 "$java" \
  -ea -Xmx3G -XX:TieredStopAtLevel=1 -Dfile.encoding=UTF-8 \
  "-Dkonan.home=$home" "-Duser.home=$data" \
  -cp "$home/konan/lib/kotlin-native-compiler-embeddable.jar" \
  org.jetbrains.kotlin.cli.utilities.MainKt "$tool" "${offline[@]}" "$@"

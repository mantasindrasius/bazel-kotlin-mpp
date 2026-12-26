#!/usr/bin/env bash
# Runs the Kotlin/Native compiler without network access.
#
# Usage: konanc.sh <java> <konan home> <name>=<dir>... -- <compiler arguments>
#
# The compiler wants its LLVM, sysroots and so on in one data directory, and downloads what is missing. Bazel
# fetched them as separate repositories, so this links them into a temporary data directory and turns downloads off.
set -euo pipefail

java="$1"
home="$PWD/$2"
shift 2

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

# The same JVM options as run_konan of the distribution.
KONAN_DATA_DIR="$data" LIBCLANG_DISABLE_CRASH_RECOVERY=1 "$java" \
  -ea -Xmx3G -XX:TieredStopAtLevel=1 -Dfile.encoding=UTF-8 \
  "-Dkonan.home=$home" "-Duser.home=$data" \
  -cp "$home/konan/lib/kotlin-native-compiler-embeddable.jar" \
  org.jetbrains.kotlin.cli.utilities.MainKt konanc \
  -Xoverride-konan-properties=airplaneMode=true "$@"

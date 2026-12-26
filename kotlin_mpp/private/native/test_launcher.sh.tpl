#!/usr/bin/env bash
# Runs a Kotlin/Native test program, under an emulator when the target needs one.
set -euo pipefail

args=()
[[ -z "${TESTBRIDGE_TEST_ONLY:-}" ]] || args+=("--ktest_filter=$TESTBRIDGE_TEST_ONLY")
%{command} "${args[@]}" "$@"

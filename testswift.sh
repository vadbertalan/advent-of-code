#!/usr/bin/env bash
# Runs the Swift tests.
#
# Usage:
#   ./testswift.sh                    : all of them, like `go test ./...`
#   ./testswift.sh <DIRECTORY OF DAY> : only those of one day, like `go test -v ./2026/08-slug`.
#                                       Other days are not even built. From the directory of the
#                                       day: `../../testswift.sh .`

set -euo pipefail

if [[ $# -gt 1 || ${1:-} == -* ]]; then
  echo "Usage: $0 [DIRECTORY OF DAY]" >&2
  exit 2
fi

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)
unset AOC_DAY

if [[ $# -eq 1 ]]; then
  DIR=$(cd "$1" && pwd -P)
  AOC_DAY="${DIR#"$ROOT"/}"
  if [[ ! $AOC_DAY =~ ^[0-9]{4}/[0-9]{2}[^/]*$ ]]; then
    echo "$1 is not the directory of a day (YYYY/NN-slug)" >&2
    exit 1
  fi
  if ! ls "$DIR"/*_test.swift >/dev/null 2>&1; then
    echo "No test files in $AOC_DAY" >&2
    exit 1
  fi
  export AOC_DAY
fi

"$ROOT/utils-swift/gen/syncdays.sh"

# Building separately keeps the build output out of the test results
swift build -q -c release --build-tests --package-path "$ROOT"
ARGS=(--skip-build -c release --disable-xctest --package-path "$ROOT")
if [[ -z ${AOC_DAY:-} ]]; then
  ARGS+=(-q)
fi
swift test "${ARGS[@]}"

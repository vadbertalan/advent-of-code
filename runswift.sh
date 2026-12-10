#!/usr/bin/env bash
# Builds and runs the solution of a day, like `go run N.go` does: optimized, without build output,
# in the current directory, and with a stack trace if it crashes.
#
# Usage:
#   runswift.sh <N.swift> [-r | -e2 | -e3 ...]
#   runswift.sh --debug-build <N.swift>   : only builds it for the debugger, to .build/debug-day.
#                                           Used by .vscode/tasks.json.
#
# Example usage, from the directory of the day:
#   ../../runswift.sh 8.swift -r

set -euo pipefail

DEBUG_BUILD=0
if [[ ${1:-} == --debug-build ]]; then
  DEBUG_BUILD=1
  shift
fi

if [[ $# -eq 0 || $1 == -* ]]; then
  echo "Usage: $0 <N.swift> [-r | -e2 | -e3 ...]" >&2
  exit 2
fi

FILE=$1
shift

if [[ ! -f $FILE ]]; then
  echo "No such file: $FILE" >&2
  exit 1
fi

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)
DIR=$(cd "$(dirname "$FILE")" && pwd -P)
export AOC_DAY="${DIR#"$ROOT"/}"

if [[ ! $AOC_DAY =~ ^([0-9]{4})/([0-9]{2})[^/]*$ ]]; then
  echo "$FILE is not in the directory of a day (YYYY/NN-slug)" >&2
  exit 1
fi
TARGET="Aoc${BASH_REMATCH[1]}Day${BASH_REMATCH[2]}"

"$ROOT/utils-swift/gen/syncdays.sh"

if [[ $DEBUG_BUILD -eq 1 ]]; then
  swift build -q --package-path "$ROOT" --product "$TARGET"
  ln -sfn "$ROOT/.build/debug/$TARGET" "$ROOT/.build/debug-day"
  exit 0
fi

# Swift prints nothing about a crash in an optimized program by default. The entitlement is what
# allows printing a stack trace on macOS.
swift build -q -c release --enable-get-task-allow-entitlement --package-path "$ROOT" --product "$TARGET"
export SWIFT_BACKTRACE="${SWIFT_BACKTRACE:-enable=yes,interactive=no,color=auto,threads=crashed,registers=none,images=none,limit=16}"
exec "$ROOT/.build/release/$TARGET" "$@"

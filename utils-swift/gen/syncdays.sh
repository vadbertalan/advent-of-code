#!/usr/bin/env bash
# Lists the Swift files of utils-swift and of every day (YYYY/NN*/) in Package.swift, between the
# GENERATED comments. Leaves the file alone if the list is up to date.
set -euo pipefail
export LC_ALL=C
cd "$(dirname "${BASH_SOURCE[0]}")/../.."

list_entries() {
  local dir files
  for dir in utils-swift [0-9][0-9][0-9][0-9]/[0-9][0-9]*; do
    [[ -d $dir ]] || continue
    files=$(cd "$dir" && find . -name '*.swift' -not -path './gen/*' | sed 's|^\./||' | sort |
      awk '{ printf "%s\"%s\"", (NR > 1 ? ", " : ""), $0 }')
    if [[ -n $files ]]; then
      printf '\t("%s", [%s]),\n' "$dir" "$files"
    fi
  done
}

new=$(mktemp "${TMPDIR:-/tmp}/aoc-package.XXXXXX")
trap 'rm -f "$new"' EXIT

{
  sed -n '1,/BEGIN GENERATED/p' Package.swift
  list_entries
  sed -n '/END GENERATED/,$p' Package.swift
} > "$new"

if ! cmp -s "$new" Package.swift; then
  cat "$new" > Package.swift
fi

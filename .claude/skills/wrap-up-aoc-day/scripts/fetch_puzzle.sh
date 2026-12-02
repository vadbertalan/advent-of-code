#!/usr/bin/env bash
# Fetch the puzzle page ONCE and cache it. Re-fetches only when the cache
# lacks both "Your puzzle answer was" lines (i.e. part 2 not solved yet at fetch
# time). AoC token usage is monitored -> never loop this.
# Usage: fetch_puzzle.sh <year> <day>
# Prints: cache paths + the two real answers.
set -euo pipefail
year=$1; day=$((10#$2))
root=$(git rev-parse --show-toplevel)
cache_dir="$root/.aoc_tiles/cache"   # .aoc_tiles/* is gitignored
html="$cache_dir/puzzle${year}-$(printf %02d "$day").html"
txt="${html%.html}.txt"
mkdir -p "$cache_dir"

count_answers() { grep -o 'Your puzzle answer was <code>[^<]*</code>' "$1" 2>/dev/null | wc -l | tr -d ' '; }

if [[ -f "$html" && $(count_answers "$html") -ge 2 ]]; then
  echo "cache: hit (no request made)"
else
  [[ -n "${AOC_SESSION:-}" ]] || { echo "ERROR: AOC_SESSION not set" >&2; exit 1; }
  echo "cache: miss -> 1 request to adventofcode.com"
  curl -fsS -A "aoc-wrap-up-day (personal repo tooling)" \
    -b "session=$AOC_SESSION" \
    "https://adventofcode.com/${year}/day/${day}" -o "$html"
fi

# Plain-text version of the puzzle articles for reading example answers.
# Keeps <code>/<em> markers visible since example answers usually sit in <code><em>.
sed -n '/<article/,/<\/article>/p' "$html" \
  | sed -E 's#</(p|h2|li|pre)>#&\n#g' | sed -E 's#<em>#**#g; s#</em>#**#g; s#<code>#`#g; s#</code>#`#g; s#<[^>]+>##g' \
  | sed -E 's/&lt;/</g; s/&gt;/>/g; s/&amp;/\&/g; s/&quot;/"/g; s/&#39;/'"'"'/g' > "$txt"

echo "html: $html"
echo "text: $txt"
grep -o 'Your puzzle answer was <code>[^<]*</code>' "$html" \
  | sed -E 's#.*<code>(.*)</code>#\1#' | awk '{print "answer" NR ": " $0}'
n=$(count_answers "$html")
[[ $n -ge 2 ]] || echo "WARN: only $n answer(s) on page - part(s) not solved yet?"

#!/usr/bin/env bash
# Prepare aoc-tiles (post-commit hook, amends the commit) so that:
#  - only the CURRENT year's leaderboard is re-downloaded (other years' caches
#    get touched -> "younger than 30 min" -> skipped; saves ~N requests),
#  - the current year IS re-downloaded if its cache doesn't show the day with
#    both stars (stale cache = tile not updated, typical on day 1).
# Usage: prep_tiles.sh <year> <day>          (no network requests here)
set -euo pipefail
year=$1; day=$((10#$2))
root=$(git rev-parse --show-toplevel)
cache="$root/.aoc_tiles/cache"
cookie="$root/.aoc_tiles/session.cookie"

if [[ ! -f "$cookie" ]]; then echo "FAIL tiles: $cookie missing"
elif [[ "$(tr -d '[:space:]' < "$cookie")" != "${AOC_SESSION:-}" ]]; then
  echo "WARN tiles: .aoc_tiles/session.cookie != \$AOC_SESSION (expired cookie -> broken tiles)"
else echo "PASS tiles: session cookie matches AOC_SESSION"; fi

for f in "$cache"/leaderboard*.html; do
  [[ -e "$f" ]] || continue
  [[ "$f" == *"leaderboard${year}.html" ]] && continue
  touch "$f"
done
echo "PASS tiles: other years' leaderboard caches touched (won't be re-fetched)"

cur="$cache/leaderboard${year}.html"
if [[ -f "$cur" ]] && sed -n '/<pre>/,/<\/pre>/p' "$cur" \
     | grep -Eq "^ *${day} +[0-9:>]+ +[0-9:>]+"; then
  echo "PASS tiles: ${year} cache already has day ${day} with both parts"
else
  rm -f "$cur"
  echo "PASS tiles: ${year} cache stale -> removed; hook will fetch it once on commit"
fi

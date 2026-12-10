#!/usr/bin/env bash
# Offline commit-readiness checks for one AoC day. Mirrors CI (go test ./...,
# go mod tidy, npm test, testswift.sh) plus repo conventions. Never touches the network
# except `go mod tidy` possibly hitting the Go proxy.
# Usage: preflight.sh <day-dir>      e.g. 2026/02-roygvb
# Output: one line per check: PASS / WARN / FAIL <check>: <detail>
set -uo pipefail
root=$(git rev-parse --show-toplevel); cd "$root"
dir=${1%/}; [[ -d "$dir" ]] || { echo "FAIL dir: $dir not found"; exit 1; }
year=$(cut -d/ -f1 <<<"$dir"); base=$(basename "$dir")
day=$((10#$(grep -oE '^[0-9]+' <<<"$base")))
fails=0
pass() { echo "PASS $*"; }; warn() { echo "WARN $*"; }; fail() { echo "FAIL $*"; fails=$((fails+1)); }

# --- naming / notes ---------------------------------------------------------
[[ "$base" =~ ^[0-9]+-.+ ]] && pass "folder: custom name ($base)" \
  || warn "folder: '$base' has no custom suffix (rename to NN-short-topic)"
summary="$year/SUMMARY.md"
if [[ -f "$summary" ]]; then
  row=$(grep -E "^\| *0?${day} *\|" "$summary" | head -1)
  cells=$(awk -F'|' '{n=0; for(i=3;i<=NF-1;i++){g=$i; gsub(/ /,"",g); if(g!="") n++} print n}' <<<"$row")
  [[ -n "$row" && "${cells:-0}" -ge 3 ]] && pass "summary: day $day row filled" \
    || warn "summary: day $day row in $summary empty/incomplete"
else warn "summary: $summary missing"; fi

# --- git-crypt: .in must be committed encrypted ------------------------------
if git config --get filter.git-crypt.clean >/dev/null && [[ -d .git/git-crypt/keys ]]; then
  pass "git-crypt: unlocked, clean filter active"
else fail "git-crypt: not unlocked (run git-crypt unlock) - .in would not round-trip"; fi
for f in "$dir"/*.in; do
  [[ -e "$f" ]] || continue
  [[ $(git check-attr filter -- "$f" | awk '{print $NF}') == git-crypt ]] \
    && pass "git-crypt: $(basename "$f") matched by filter" || fail "git-crypt: $f NOT covered by .gitattributes"
  if git ls-files --error-unmatch "$f" >/dev/null 2>&1; then
    git show ":$f" | head -c 9 | grep -q GITCRYPT && pass "git-crypt: index blob of $(basename "$f") is encrypted" \
      || fail "git-crypt: index blob of $f is PLAINTEXT"
  else pass "git-crypt: $(basename "$f") untracked - filter will encrypt on add"; fi
done

# --- Go: format / vet / build / lint ----------------------------------------
gofiles=$(ls "$dir"/*.go 2>/dev/null)
if [[ -n "$gofiles" ]]; then
  unf=$(gofmt -l $gofiles); [[ -z "$unf" ]] && pass "gofmt" || warn "gofmt: $unf (run gofmt -w; CI doesn't check)"
  out=$(go vet "./$dir/" 2>&1) && pass "go vet" || fail "go vet: $(head -5 <<<"$out")"
  if command -v staticcheck >/dev/null; then
    out=$(staticcheck "./$dir/" 2>&1)
    types=$(grep -E 'type [A-Za-z0-9_]+ is unused' <<<"$out")
    rest=$(grep -vE 'type [A-Za-z0-9_]+ is unused' <<<"$out" | grep .)
    [[ -z "$types" ]] && pass "unused types: none" \
      || warn "unused types (remove + drop imports only they used):"$'\n'"$(sed 's/^/      /' <<<"$types")"
    [[ -z "$rest" ]] && pass "staticcheck" || warn "staticcheck: $(head -8 <<<"$rest")"
  fi
  # aocDay const must match folder day
  grep -qE "const aocDay int = ${day}\b" "$dir"/*.go && pass "aocDay const = $day" || fail "aocDay const != $day"
  grep -q "adventofcode.com/${year}/day/${day}\b" "$dir"/*.go && pass "puzzle URL header" || warn "puzzle URL header missing/mismatched"
  [[ -n $(ls "$dir"/*_test.go 2>/dev/null) ]] && pass "test file exists" || fail "test file missing (gentest)"
  n=$(cat "$dir"/*.go | grep -c "Your puzzle answer was")
  [[ $n -ge 2 ]] && pass "answer comments: $n" || warn "answer comments: $n/2"
fi

# --- Swift: format / build ---------------------------------------------------
swiftfiles=$(ls "$dir"/*.swift 2>/dev/null)
if [[ -n "$swiftfiles" ]]; then
  unf=$(for f in $swiftfiles; do swift format "$f" 2>/dev/null | cmp -s - "$f" || echo "$f"; done)
  [[ -z "$unf" ]] && pass "swift format" || warn "swift format: $unf (run swift format -i; CI doesn't check)"
  utils-swift/gen/syncdays.sh
  out=$(AOC_DAY="$dir" swift build -q -c release 2>&1) && pass "swift build" || fail "swift build: $(grep -m5 'error:' <<<"$out")"
  grep -qE "let aocDay: Int = ${day}\b" "$dir"/*.swift && pass "aocDay const = $day" || fail "aocDay const != $day"
  grep -q "adventofcode.com/${year}/day/${day}\b" "$dir"/*.swift && pass "puzzle URL header" || warn "puzzle URL header missing/mismatched"
  [[ -n $(ls "$dir"/*_test.swift 2>/dev/null) ]] && pass "test file exists" || fail "test file missing (gentest)"
  n=$(cat "$dir"/*.swift | grep -c "Your puzzle answer was")
  [[ $n -ge 2 ]] && pass "answer comments: $n" || warn "answer comments: $n/2"
fi

# --- debug noise: commented-out code + live prints inside solution funcs ----
for f in $gofiles; do
  [[ $f == *_test.go ]] && continue
  cc=$(grep -nE '^\s*//\s*(fmt\.|[A-Za-z_][A-Za-z0-9_.]*\s*(:=|=|\+\+|--|\+=|-=)|if |for |return\b|\}|[A-Za-z_][A-Za-z0-9_.]*\()' "$f" \
       | grep -vE 'https?://|Your puzzle answer' )
  [[ -z "$cc" ]] && pass "commented-out code: none in $(basename "$f")" \
    || warn "commented-out code in $(basename "$f"):"$'\n'"$(sed 's/^/      /' <<<"$cc")"
  # fmt.Print* between 'func First' and 'func main'
  pr=$(awk '/^func (First|Second)\(/{f=1} /^func main\(/{f=0} f && /^[^\/]*fmt\.Print/{print FNR": "$0}' "$f")
  [[ -z "$pr" ]] && pass "debug prints: none in First/Second" \
    || warn "debug prints in First/Second ($(basename "$f")):"$'\n'"$(sed 's/^/      /' <<<"$pr")"
done

for f in $swiftfiles; do
  [[ $f == *_test.swift ]] && continue
  cc=$(grep -nE '^\s*//\s*(print\(|let |var |if |for |while |guard |return\b|\}|[A-Za-z_][A-Za-z0-9_.]*\s*(=|\+=|-=)\s|[A-Za-z_][A-Za-z0-9_.]*\()' "$f" \
       | grep -vE 'https?://|Your puzzle answer' )
  [[ -z "$cc" ]] && pass "commented-out code: none in $(basename "$f")" \
    || warn "commented-out code in $(basename "$f"):"$'\n'"$(sed 's/^/      /' <<<"$cc")"
  # print*/dump between 'func first' and '@main'
  pr=$(awk '/^func (first|second)\(/{f=1} /^@main/{f=0} f && /^[^\/]*(print|dump)[A-Za-z]*\(/{print FNR": "$0}' "$f")
  [[ -z "$pr" ]] && pass "debug prints: none in first/second" \
    || warn "debug prints in first/second ($(basename "$f")):"$'\n'"$(sed 's/^/      /' <<<"$pr")"
done

# --- CI parity -------------------------------------------------------------
# Only NEW modules matter (GitLab CI doesn't tidy); indirect/go.sum drift is cosmetic.
newmods=$(go mod tidy -diff 2>/dev/null | awk '/^diff .*go\.mod/{f=1;next} /^diff /{f=0} f' | grep -E '^\+(require )?\s*[a-z0-9.-]+\.[a-z]+/[^ ]+ v' | grep -v '^+++' \
  | sed -E 's/^\+(require )?\s*//' | awk '{print $1}' | while read -r m; do grep -q "$m" go.mod || echo "$m"; done)
[[ -z "$newmods" ]] && pass "go.mod: no missing modules" || fail "go.mod: missing $newmods (run go mod tidy)"

start=$(date +%s)
out=$(go test ./... 2>&1); rc=$?
dur=$(( $(date +%s) - start ))
if [[ $rc -eq 0 ]]; then pass "go test ./... (${dur}s)"
else fail "go test ./...:"$'\n'"$(grep -E '^(FAIL|---|ok )|_test.go|cannot|undefined' <<<"$out" | grep -v '^ok ' | head -15 | sed 's/^/      /')"; fi
if [[ -n "$gofiles" ]]; then
  dt=$(go test "./$dir/" -count=1 -v 2>&1 | grep -E '^--- (PASS|FAIL)' | tr '\n' ' ')
  echo "INFO day tests: $dt"
fi

changed=$( { git diff --name-only HEAD; git ls-files --others --exclude-standard; } 2>/dev/null )
if grep -qE '\.(ts|js)$|package(-lock)?\.json|jest\.config' <<<"$changed"; then
  out=$(npm test --silent 2>&1) && pass "npm test" || fail "npm test:"$'\n'"$(tail -15 <<<"$out" | sed 's/^/      /')"
else pass "npm test: skipped (no TS/JS changes)"; fi

if grep -qE '\.swift$' <<<"$changed"; then
  out=$(./testswift.sh 2>&1) && pass "testswift.sh" || fail "testswift.sh:"$'\n'"$(grep -E '✘|error' <<<"$out" | head -15 | sed 's/^/      /')"
  if ls "$dir"/*_test.swift >/dev/null 2>&1; then
    dt=$(./testswift.sh "$dir" 2>&1 | grep -E '^(✔|✘) Test test' | tr '\n' ' ')
    echo "INFO day tests: $dt"
  fi
else pass "testswift.sh: skipped (no Swift changes)"; fi

# --- leftovers ------------------------------------------------------------
junk=$(grep -E '(^|/)(\.DS_Store|__debug_bin[^/]*|[^/]+\.test|[^/]+\.out)$' <<<"$changed")
[[ -z "$junk" ]] && pass "no junk files" || warn "junk files: $junk"
other=$(grep -vE "^$dir/|^$year/SUMMARY.md$|^README.md$|^\.aoc_tiles/|^\.claude/|^Package.swift$" <<<"$changed" | grep .)
[[ -z "$other" ]] && pass "scope: only day files changed" || warn "scope: also changed ->"$'\n'"$(sed 's/^/      /' <<<"$other")"

echo "RESULT: $fails fail(s)"
exit $(( fails > 0 ))

---
name: wrap-up-aoc-day
description: Wrap up a finished Advent of Code day in this repo before committing — clean debug leftovers, generate the answer test via gentest, add "Your puzzle answer was X." comments, run CI-equivalent checks, check SUMMARY.md and folder name, prep aoc-tiles, review the solution for learning, then offer to commit and push to both remotes. Use when the user says "wrap up day N", "/wrap-up-aoc-day", or finished a day's solution.
argument-hint: "[year] [day]   (default: newest day folder with uncommitted changes)"
---

# Wrap up AoC day

Goal: day is commit-ready for **both** remotes (GitLab `origin` runs CI on every push, GitHub `origin2` on master). Final report is **short and scannable**.

Helper scripts live in `.claude/skills/wrap-up-aoc-day/scripts/` (run from repo root):

| Script | Does | Network |
|---|---|---|
| `fetch_puzzle.sh <year> <day>` | Caches puzzle page to `.aoc_tiles/cache/puzzleYYYY-DD.{html,txt}`, prints real answers | ≤1 request, only on cache miss |
| `preflight.sh <day-dir>` | Offline CI/convention checks → `PASS/WARN/FAIL` lines | none (Go proxy only if needed) |
| `prep_tiles.sh <year> <day>` | Makes aoc-tiles hook fetch only current year, forces refresh if stale | none |

## Hard rules

- **adventofcode.com token is monitored.** Only `fetch_puzzle.sh` may hit it, at most once per run. Never curl AoC yourself, never re-run the fetch to "retry", never fetch inputs. If it fails → stop that step, report.
- Never print `$AOC_SESSION` or the cookie file.
- Commit/push only after user says yes.
- Don't remove the user's own prose comments, the ASCII `Part 1/2` banners, the URL header, or existing answer comments.
- Don't "fix" intentional duplication between `First()` and `Second()` — each is standalone by design.

## Steps

### 1. Locate day
Args `year day`, else newest `YYYY/NN*` dir with changes in `git status`. Main file `NN.go` (unpadded, e.g. `2.go`), test `0N_test.go`. If solution is TS (`N.ts`), use `npm run gen-test` instead of Go gentest; rest same. If it is Swift (`N.swift`), see [Swift days](#swift-days).

### 2. Answers (one fetch)
`scripts/fetch_puzzle.sh YEAR DAY` → `answer1`, `answer2`.
- Example answers: read the `.txt`. Usually last bold code (`` `**X**` ``) of the part's example paragraph. Cross-check by running the solution on `N.exin` (`go run N.go` in day dir = example input). Mismatch → ask user, don't guess.
- Also confirm real answers: `go run N.go -r`. Mismatch with page → **FAIL**, tell user (solution likely changed after submitting, or returns wrong value, e.g. result reset in loop).

### 3. Code cleanup
- Remove commented-out **code** lines (`// fmt.Println(x)`, `// x := ...`, dead blocks). `preflight.sh` lists candidates; judge each. Keep explanatory comments.
- Remove unused types (`preflight.sh` "unused types", from staticcheck U1000), incl. template aliases like `type coord = coordinate.Coord` / `type mat = matrix.Matrix[string]`. Then drop imports only those types used (`aoc/utils-go/coordinate`, `aoc/utils-go/matrix`); `go vet` must pass after.
- Live debug `fmt.Print*` inside `First`/`Second`: **don't delete** — list them (they slow tests, may hint at bugs). Delete only if user agrees.
- Report every removal as `file:line  removed: <code>`.

### 4. Answer comments
After `First()` closing brace (before Part 2 banner) and after `Second()` (before `main`):
```go
// Your puzzle answer was 30132480.
```
Skip a slot if it already contains `Your puzzle answer was`. If user's own comment sits there, keep it and put the answer line **below** it. Value must equal page answer exactly.

### 5. Test
```bash
go run utils-go/gen/gentest.go YEAR DD EX1 EX2 REAL1 REAL2
```
(`DD` zero-padded; run from repo root.) Then `gofmt -w` the generated test (template has trailing whitespace). Existing test file → regenerate only if values differ.
Tests use only `N.exin`; if part 2 needs `N.exin2`, tell user the example-2 test will fail and ask which value to use.

### 6. Preflight
`scripts/preflight.sh YEAR/NN-name`. Fix every FAIL that is code-side (unused imports, vet, missing go.mod module via `go mod tidy`, plaintext `.in`). Re-run once after fixes. If shared code changed (`utils-go/*`, `utils-ts/*`, `utils-swift/*`, root `*.ts`), CI = full `go test ./...` + `npm test` + `./testswift.sh` — preflight runs them when relevant; also check callers in other days still compile (go test ./... covers Go).

### 7. Notes & naming
- `SUMMARY.md` row empty → **remind** (don't fill; it's the user's notes). Optionally suggest values for "Programming method, theme" based on code.
- Folder still `NN` → suggest 1–3 slugs from puzzle title/theme, style like `02-roygvb`, `01-things`, `09-red-green-tiles`. Rename (`mv`) only on yes; nothing in code depends on name (Swift: run `utils-swift/gen/syncdays.sh` after).

### 8. Tiles
`scripts/prep_tiles.sh YEAR DAY`. Tiles are made by the **post-commit** aoc-tiles hook which **amends** the commit (README + `.aoc_tiles/tiles/YYYY/DD.png`). So: commit hash changes after the hook; push only after the hook finished. If hook not installed (`.git/hooks/post-commit` missing) → tell user `pre-commit install --hook-type post-commit`.

### 9. Learning review
Read `First`/`Second` with the puzzle text.

**Complexity first.** For each part state current time + space Big-O. Define variables (e.g. `n` = input chars, `L` = lines, `k` = distinct keys/colors, `W×H` = grid). Name the dominant term (which loop / structure causes it). Count extra space only (exclude input lines). Hidden costs count: map ops ~O(1) amortized with big constants, `append` growth, `strings.Split`/`Sprintf` allocations, recursion depth, BFS queue/visited size.

Then give **max 3** improvement points. Every point **must** state its complexity as `current → proposed` (time and space), even when Big-O is unchanged (then name the constant-factor/allocation win). Most impactful first, each ≤2 lines: what → complexity change → why → sketch. Focus: algorithmic complexity, better data structure (array vs map for small fixed key sets, heap vs sort, bitsets, prefix sums, two pointers), memory/allocations (`string(char)` per rune, map in hot loop, `strings.Split` vs index scan), closed-form/math shortcuts, Go idioms that matter for speed. Skip style nits, naming, First/Second duplication, error handling. Nothing impactful → say "solid, nothing big".
Optional when helpful: measure with `go test -run Test -count=1 -v ./YEAR/NN-x/` timings.

### 10. Commit (ask first)
Propose message with the year as scope: `feat(YEAR): solve day N` (e.g. `feat(2026): solve day 2`; partial: `feat(YEAR): half solve day N`). Then on yes:
```bash
git add YEAR/NN-name YEAR/SUMMARY.md
git commit -m "feat(YEAR): solve day N"
git push origin master && git push origin2 master
```
- No `Co-Authored-By` or other AI attribution in the message.
- Use plain `git add`/`git commit` (no `--no-verify`, no plumbing) so the git-crypt clean filter encrypts `.in` and post-commit tiles hook runs.
- After commit: verify `git show HEAD:YEAR/NN-name/N.in | head -c 9` is `\0GITCRYPT`; verify tile PNG + README in `git show --stat HEAD`.
- Add `.claude/` only if user wants the skill committed.

## Swift days

Same steps, with these instead of the Go ones:

| Step | Swift |
|---|---|
| Run example / real (2) | `../../runswift.sh N.swift` / `../../runswift.sh N.swift -r` in day dir |
| Cleanup (3) | debug prints are `print(...)`; unused template alias is `typealias Mat = Matrix<String>` |
| Answer comments (4) | after `first()` and after `second()` (before `@main`) |
| Test (5) | `swift utils-swift/gen/gentest.swift YEAR DD EX1 EX2 REAL1 REAL2` → `NN_test.swift`; no `gofmt` needed |
| Timings (9) | `./testswift.sh YEAR/NN-x` |
| Commit (10) | also `git add Package.swift` (its file list changes with each day) |

## Report format (keep it this short)

```
## Day N wrap-up — YEAR/NN-name

✅ Ready / ❌ Blocked (n issues)

**Answers** p1 X ✅  p2 Y ✅   examples a / b
**Changed** removed 2 commented lines (1.go:37, 1.go:52) · answer comments added · 02_test.go generated
**Checks** tests ✅ vet ✅ git-crypt ✅ go.mod ✅ tiles ✅
**⚠ You** SUMMARY day N empty · rename `02` → `02-roygvb`? · debug prints 2.go:53,117

**Complexity** (n = …, k = …)
p1 time O(…) · space O(…) — dominated by <loop/structure>
p2 time O(…) · space O(…) — dominated by <loop/structure>

**Learn**
1. <title> — time O(a)→O(b), space O(c)→O(d) — <why> → <sketch>
2. ...

Commit `feat(YEAR): solve day N` and push to origin + origin2?
```
Only list lines that have content; no extra prose.

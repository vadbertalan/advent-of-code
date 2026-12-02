# Advent of Code repo

Setup and framework usage: see README.md.

- Layout: `YYYY/NN-slug/` with `N.go` (or `N.ts`), `N.exin` (example input), `N.in` (real input, git-crypt encrypted), `NN_test.go`. `YYYY/SUMMARY.md` holds the user's own notes per day — don't fill it in for them.
- Tests (same as CI): `go test ./...` and `npm test`, from repo root, with `git-crypt unlock` done.
- adventofcode.com: the session token is monitored. Don't fetch the site; the `wrap-up-aoc-day` skill makes the only allowed request (cached).
- Commits: style `feat(YEAR): solve day N` (year as scope). No `Co-Authored-By` / AI attribution lines in commit messages. Use plain `git commit` (never `--no-verify`): the git-crypt filter encrypts `.in` files and the post-commit aoc-tiles hook amends the commit with tiles + README.
- Push to both remotes: `git push origin master && git push origin2 master` (GitLab CI runs on every push, GitHub on master).
- `First()` and `Second()` are standalone on purpose; duplicated parsing between them is intended.

#!/usr/bin/env bash
# Commit and push everything, after checks that matter for a public repository.
# usage: tools/checkpoint.sh "message"
set -euo pipefail
cd "$(dirname "$0")/.."
[ -n "${1:-}" ] || { echo "usage: $0 \"message\"" >&2; exit 2; }
git add -A
fail=0
# .private-terms (untracked) lists strings that must never be published, one per line.
if [ -s .private-terms ] && git grep --cached -nIiF -f .private-terms -- . | cut -c1-160 | grep .; then
  echo "refusing: private strings above" >&2; fail=1
fi
if git grep --cached -nIE '(ghp_|github_pat_|gho_)[A-Za-z0-9_]{20,}|-----BEGIN [A-Z ]*PRIVATE KEY' -- . ':!law' | cut -c1-160 | grep .; then
  echo "refusing: looks like a credential" >&2; fail=1
fi
while IFS= read -r -d '' f; do
  [ -f "$f" ] && [ "$(stat -c %s "$f")" -gt 95000000 ] && { echo "refusing: $f is over 95 MB" >&2; fail=1; }
done < <(git diff --cached --name-only -z)
[ $fail = 0 ] || exit 1
git diff --cached --quiet && { echo "nothing to commit"; exit 0; }
git commit -q -m "$1" -m "Co-Authored-By: Claude Code <noreply@anthropic.com>"
if git remote get-url origin >/dev/null 2>&1; then git push -q origin HEAD; fi
git log -1 --format='%h %s'

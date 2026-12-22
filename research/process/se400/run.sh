#!/usr/bin/env bash
# Compares each blind specification with our rule before and after the correction. Needs Lean 4.37.1 (mise).
set -euo pipefail
cd "$(dirname "$0")"
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
for i in 1 2 3 4 5; do
  echo "== author $i"
  cat "author-$i/Spec.lean" Compare.lean > "$work/a$i.lean"
  [ -f "Agree-$i.lean" ] && cat "Agree-$i.lean" >> "$work/a$i.lean"
  mise x -- lean "$work/a$i.lean"
done

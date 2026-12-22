#!/usr/bin/env bash
# usage: log.sh TYPE "title" < body      TYPE: DECISION RESULT PROBLEM FINDING PHASE
f="$(dirname "$0")/DEVLOG.md"; n=$(( $(grep '^### ' "$f" | wc -l) + 1 ))
{ printf '\n### %03d · %s · %s · %s\n\n' "$n" "$(date '+%Y-%m-%d %H:%M:%S')" "$1" "$2"; cat; } >> "$f"

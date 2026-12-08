#!/usr/bin/env bash
# SessionStart hook: tmp/ is gitignored and nothing else empties it, so files are
# deleted by age. Plans live longest because tracker tasks point at them.
set -u
tmp="${CLAUDE_PROJECT_DIR:-$(cd "$(dirname "$0")/.." && pwd)}/tmp"
prune() { [ -d "$tmp/$1" ] && find "$tmp/$1" -type f -mtime "+$2" -delete; }
prune test-reports 30
prune pr-reviews 30
prune docs 30
prune handoffs 14
prune plans 90
find "$tmp" -mindepth 2 -type d -empty -delete 2>/dev/null
exit 0

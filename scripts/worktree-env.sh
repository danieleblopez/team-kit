#!/usr/bin/env bash
# Copies a repo's untracked .env files into one of its worktrees without printing a value.
#
#   worktree-env.sh <repo> <worktree> [KEY=VALUE ...]
#
# Each .env / .env.* that git does not track is copied to the same relative path. A KEY=VALUE
# (a port, a database name) replaces that key in every copied file that has it; it is visible
# in the transcript, so never pass a secret. A file the worktree already has is left alone.
set -euo pipefail

die() { printf 'worktree-env: %s\n' "$1" >&2; exit 1; }
[ $# -ge 2 ] || die "usage: worktree-env.sh <repo> <worktree> [KEY=VALUE ...]"

repo=$(git -C "$1" rev-parse --show-toplevel) || die "not a git repo: $1"
tree=$(git -C "$2" rev-parse --show-toplevel) || die "not a git worktree: $2"
shift 2
common() { git -C "$1" rev-parse --path-format=absolute --git-common-dir; }
[ "$repo" != "$tree" ] || die "the repo and the worktree are the same folder"
[ "$(common "$repo")" = "$(common "$tree")" ] || die "$tree is not a worktree of $repo"
for pair in "$@"; do
  [[ $pair =~ ^[A-Za-z_][A-Za-z0-9_]*= ]] || die "an override must be KEY=VALUE"
done

copied=()
while IFS= read -r -d '' src; do
  rel=${src#"$repo"/}
  dst=$tree/$rel
  git -C "$repo" ls-files --error-unmatch -- "$rel" >/dev/null 2>&1 && continue
  if [ -e "$dst" ] || [ -L "$dst" ]; then echo "kept    $rel (already there)"; continue; fi
  git -C "$tree" check-ignore -q -- "$rel" || { echo "skipped $rel (not gitignored, it could be committed)"; continue; }
  mkdir -p "$(dirname "$dst")"
  (umask 077; cat -- "$src" >"$dst")
  copied+=("$dst")
  echo "copied  $rel"
done < <(find "$repo" \( -name node_modules -o -name .git -o -name .worktrees -o -name vendor -o -path "$tree" \) -prune \
  -o \( -name .env -o -name '.env.*' \) \( -type f -o -type l \) -print0)

for pair in "$@"; do
  key=${pair%%=*}; hits=0
  for f in ${copied[@]+"${copied[@]}"}; do
    grep -Eq "^(export[[:space:]]+)?$key=" "$f" || continue
    new=$(KEY=$key PAIR=$pair awk '{ k = $0; sub(/^export[ \t]+/, "", k) }
      index(k, ENVIRON["KEY"] "=") == 1 { print ENVIRON["PAIR"]; next } { print }' "$f")
    printf '%s\n' "$new" >"$f"
    hits=$((hits + 1))
  done
  [ "$hits" -gt 0 ] || die "$key is in no copied file; nothing was changed for it"
  echo "set     $key in $hits file(s)"
done

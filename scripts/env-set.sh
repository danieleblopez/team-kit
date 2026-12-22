#!/usr/bin/env bash
# Sets keys in a local .env file without printing any value it holds.
#
#   env-set.sh <file> KEY=VALUE [KEY=VALUE ...]
#
# An existing key is replaced in place, a missing one is added at the end, and the rest of the
# file stays as it is. The value you pass is visible in the transcript.
set -euo pipefail

die() { printf 'env-set: %s\n' "$1" >&2; exit 1; }
[ $# -ge 2 ] || die "usage: env-set.sh <file> KEY=VALUE [KEY=VALUE ...]"
file=$1; shift
[ -f "$file" ] || die "no such file: $file"
case "$(basename "$file")" in .env|.env.*) ;; *) die "not a .env file: $file" ;; esac
for pair in "$@"; do
  [[ $pair =~ ^[A-Za-z_][A-Za-z0-9_]*= ]] || die "each argument must be KEY=VALUE"
done

for pair in "$@"; do
  key=${pair%%=*}
  if grep -Eq "^(export[[:space:]]+)?$key=" "$file"; then verb=replaced; else verb=added; fi
  new=$(KEY=$key PAIR=$pair awk '{ k = $0; sub(/^export[ \t]+/, "", k) }
    index(k, ENVIRON["KEY"] "=") == 1 { print ENVIRON["PAIR"]; found = 1; next } { print }
    END { if (!found) print ENVIRON["PAIR"] }' "$file")
  printf '%s\n' "$new" >"$file"
  echo "$verb $key"
done

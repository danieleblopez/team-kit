#!/usr/bin/env bash
# Runs scripts/env-set.sh on a throwaway file with fake values.
set -u
here=$(cd "$(dirname "$0")" && pwd)
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0
ok() { if eval "$2"; then echo "ok   $1"; else echo "FAIL $1"; fail=1; fi; }
f=$d/.env
printf '# note\nSECRET=topsecret\nPORT=1\nPORT_X=1\n' >"$f"; chmod 600 "$f"

out=$("$here/env-set.sh" "$f" PORT=2 'URL=http://a/b?c=d&e=\1' 2>&1); rc=$?
ok "succeeds" '[ $rc -eq 0 ]'
ok "replaces, adds and keeps the rest" '[ "$(cat "$f")" = "$(printf "%s\n" "# note" "SECRET=topsecret" "PORT=2" "PORT_X=1" "URL=http://a/b?c=d&e=\\1")" ]'
ok "prints no value" '! grep -q "topsecret\|http" <<<"$out"'
ok "keeps the mode" '[ "$(ls -l "$f" | cut -c1-10)" = "-rw-------" ]'
ok "refuses a file that is not a .env" '! "$here/env-set.sh" "$0" A=1 >/dev/null 2>&1'
ok "refuses a malformed pair" '! "$here/env-set.sh" "$f" "A B=1" >/dev/null 2>&1'
exit $fail

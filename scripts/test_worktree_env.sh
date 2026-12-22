#!/usr/bin/env bash
# Runs scripts/worktree-env.sh on a throwaway repo with fake values.
set -u
here=$(cd "$(dirname "$0")" && pwd)
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0
ok() { if eval "$2"; then echo "ok   $1"; else echo "FAIL $1"; fail=1; fi; }

git init -q -b main "$d/repo"; cd "$d/repo"
git config user.email t@example.com; git config user.name t
mkdir -p api node_modules/x
printf '.env\n.env.local\nnode_modules\n.worktrees\n' >.gitignore
echo 'SECRET=' >.env.example
git add .; git commit -qm init
printf 'SECRET=topsecret\nexport PORT=3000\nPORT_X=1\n' >.env
echo 'DB=topsecret' >api/.env
echo 'A=topsecret' >.env.staging
echo 'B=topsecret' >node_modules/x/.env
git worktree add -q .worktrees/w -b w
w=$d/repo/.worktrees/w

out=$("$here/worktree-env.sh" "$d/repo" "$w" PORT=3100 2>&1); rc=$?
ok "succeeds" '[ $rc -eq 0 ]'
ok "copies nested files" 'cmp -s api/.env "$w/api/.env"'
ok "prints no value" '! grep -q topsecret <<<"$out"'
ok "overrides only the exact key" '[ "$(cat "$w/.env")" = "$(printf "SECRET=topsecret\nPORT=3100\nPORT_X=1")" ]'
ok "leaves the original alone" 'grep -q "PORT=3000" .env'
ok "copy is private" '[ "$(ls -l "$w/.env" | cut -c1-10)" = "-rw-------" ]'
ok "skips a file git would commit" '[ ! -e "$w/.env.staging" ]'
ok "ignores node_modules" '[ ! -e "$w/node_modules" ]'
echo 'MINE=1' >"$w/.env"
"$here/worktree-env.sh" "$d/repo" "$w" >/dev/null 2>&1
ok "keeps an existing file" 'grep -q MINE "$w/.env"'
ok "unknown key fails" '! "$here/worktree-env.sh" "$d/repo" "$w" NOPE=1 >/dev/null 2>&1'
git init -q "$d/other"
ok "refuses another repo" '! "$here/worktree-env.sh" "$d/repo" "$d/other" >/dev/null 2>&1'
exit $fail

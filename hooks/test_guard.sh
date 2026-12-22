#!/usr/bin/env bash
# Feeds hooks/guard.sh the hook JSON and asserts its exit code. `gh` is a fake on PATH
# whose answers come from the GH_* variables set per case.
set -u
here=$(cd "$(dirname "$0")" && pwd)
fake=$(mktemp -d)
trap 'rm -rf "$fake"' EXIT
cat >"$fake/gh" <<'GH'
#!/usr/bin/env bash
case "$1 $2" in
  "pr checks")
    if [ -z "${GH_CHECKS:-}" ]; then echo "no checks reported on the 'x' branch" >&2; exit 1; fi
    printf '%b' "$GH_CHECKS" ;;
  "api repos/"*"/actions/workflows") echo "${GH_WORKFLOWS:-2}" ;;
  "pr view") echo "${GH_HEAD:-feat/a}" ;;
  "pr list")
    case " $* " in
      *" --base "*) printf '%s' "${GH_BASED:-}" ;;
      *" --head "*) printf '%s' "${GH_OPEN:-}" ;;
    esac ;;
esac
exit 0
GH
chmod +x "$fake/gh"

pass=0; fail=0
# t <expected exit> <command> [VAR=value ...]
t() {
  local want=$1 cmd=$2; shift 2
  local json got msg
  json=$(python3 -I -c 'import json,sys; print(json.dumps({"tool_name":"Bash","tool_input":{"command":sys.argv[1]}}))' "$cmd")
  msg=$(printf '%s' "$json" | env PATH="$fake:$PATH" "$@" "$here/guard.sh" 2>&1 >/dev/null); got=$?
  if [ "$got" -eq "$want" ]; then pass=$((pass + 1)); else fail=$((fail + 1)); printf 'FAIL (want %s got %s): %s\n  %s\n' "$want" "$got" "$cmd" "$msg"; fi
}

ALL=$'build\tpass\t1m\turl\nlint\tskipping\t0\turl\n'
PEND=$'build\tpass\t1m\turl\ntest\tpending\t0\turl\n'
FAILED=$'build\tfail\t1m\turl\n'

# rule 1: kill by name or pattern
t 2 'pkill -f node'
t 2 'killall node'
t 2 'sudo pkill chrome'
t 2 'cd x && pkill -f vite'
t 2 'kill $(pgrep -f vite)'
t 2 'pgrep -f vite | xargs kill -9'
t 0 'kill 1234'
t 0 'kill -9 1234 5678'
t 0 'kill $(cat server.pid)'
t 0 'echo done; pgrep -f vite'

# rule 2: merge without green checks
t 2 'gh pr merge 5' GH_CHECKS=
t 2 'gh pr merge 5 --squash' GH_CHECKS="$PEND"
t 2 'gh pr merge 5 -R o/r --squash' GH_CHECKS="$FAILED"
t 0 'gh pr merge 5' GH_CHECKS="$ALL"
t 0 'gh pr merge 5 --squash -R o/r' GH_CHECKS="$ALL"
t 0 'gh pr merge 5 --squash --delete-branch' GH_CHECKS="$ALL" GH_BASED=
t 2 'gh pr merge 5 --squash --delete-branch' GH_CHECKS="$ALL" GH_BASED=$'6\n'
t 0 'gh pr merge 5' GH_CHECKS= GH_WORKFLOWS=0
t 0 'gh pr merge 5 -R o/r' GH_CHECKS= GH_WORKFLOWS=0
t 2 'gh pr merge 5' GH_CHECKS="$PEND" GH_WORKFLOWS=0
t 0 'gh pr view 5'
t 0 'gh pr checks 5'

# rule 3: delete the source branch of an open PR
t 2 'git push origin --delete feat/a' GH_OPEN=$'7\n'
t 2 'git push origin :feat/a' GH_OPEN=$'7\n'
t 2 'gh api -X DELETE repos/o/r/git/refs/heads/feat/a' GH_OPEN=$'7\n'
t 0 'git push origin --delete feat/a' GH_OPEN=
t 0 'git push origin :feat/a' GH_OPEN=
t 0 'gh api -X DELETE repos/o/r/git/refs/heads/feat/a' GH_OPEN=
t 0 'git push origin feat/a' GH_OPEN=$'7\n'
t 0 'git push -u origin HEAD:main' GH_OPEN=$'7\n'

# rule 6: rm on a variable that could be empty
t 2 'E=/a/b; rm -f $E/$p-{es,en}.png'
t 2 'for p in a b; do rm -f "$E/$p.png"; done'
t 2 'rm "${D}/x"'
t 2 'cd /a && rm -rf $W'
t 0 'rm -f "${E:?}/${p:?}.png"'
t 0 'rm -f "$HOME/projects/x/y.png"'
t 0 'rm -f /home/u/a.png b.png'
t 0 'echo $x; rm ./a.png; ls $E'
t 0 $'cat > a.sh <<\'E\'\nrm -rf "$tmp"\nE\nls'

# rule 4: shared space
t 2 'rm -rf /tmp/foo'
t 2 'rm -rf /tmp/*'
t 2 'rm -r /var/tmp/x'
t 2 'rm -rf /tmp/claude-1000/../other'
t 2 'find /tmp -mmin +60 -delete'
t 2 'find /tmp -maxdepth 1 -exec rm -rf {} +'
t 2 'docker volume prune -f'
t 2 'docker system prune -af'
t 2 'rm -rf ~/.cache'
t 2 'rm -rf "$HOME/.cache"'
t 0 'rm -rf /tmp/claude-1000/s/x/y'
t 0 'rm -rf ./build'
t 0 'rm /tmp/one-file.txt'
t 0 'rm -rf ~/.cache/pip'
t 0 'find /tmp/claude-1000/s -name x -delete'
t 0 'find . -name x -delete'
t 0 'docker ps'

# rule 5: force push
t 2 'git push --force origin main'
t 2 'git -C /x/repo push --force origin main'
t 2 'git -C "/x/my repo" push -f'
t 2 'git -c a.b=c push origin feat/a --force'
t 2 'cd x && git push -uf origin feat/a'
t 2 'git push origin +main'
t 2 'git push origin "+feat/a:feat/a"'
t 2 'git push --mirror origin'
t 0 'git push --force-with-lease origin feat/a'
t 0 'git -C /x/repo push -u origin feat/a'
t 0 'git push origin fix/f --follow-tags'
t 0 'git -C /x/repo commit -m "never push --force"'
t 0 'git log -f push'
t 0 'git -C'
t 0 'git -C "/x'

# never blocks on its own error
echo 'not json' | "$here/guard.sh" 2>/dev/null; got=$?
if [ "$got" -eq 0 ]; then pass=$((pass + 1)); else fail=$((fail + 1)); echo "FAIL: invalid JSON must allow (got $got)"; fi

echo "passed $pass, failed $fail"
[ "$fail" -eq 0 ]

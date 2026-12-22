#!/usr/bin/env bash
# PreToolUse hook on Bash: blocks six command shapes that caused real incidents
# (docs/learned.md). Exit 2 blocks and stderr goes to the model. A failure of the
# hook itself (no JSON, no python3, gh down) allows the command.
set -u

block() { printf 'BLOCKED by hooks/guard.sh: %s\n' "$1" >&2; exit 2; }

# Words of one simple command, with leading env assignments, sudo and env stripped.
words() {
  local seg=$1
  read -ra W <<<"$seg"
  while [ "${#W[@]}" -gt 0 ]; do
    case "${W[0]}" in
      *=*|sudo|env|command|nohup|time) W=("${W[@]:1}") ;;
      *) break ;;
    esac
  done
}

rule_kill_by_name() {
  local cmd=$1
  if grep -Eq 'kill[^;&|]*(\$\(|`)[[:space:]]*pgrep|pgrep[^;&]*\|[[:space:]]*xargs[[:space:]]+(-[^[:space:]]+[[:space:]]+)*kill' <<<"$cmd"; then
    block "killing by name or pattern (pgrep piped to kill). Stop only processes you started, by the PID you recorded at launch (kill \$(cat x.pid)); never by name or pattern, which also matches the user's own apps."
  fi
  case "${W[0]:-}" in
    pkill|killall)
      block "'${W[0]}' kills by name or pattern. Stop only processes you started, by the PID you recorded at launch; never by name or pattern, which also matches the user's own apps." ;;
  esac
}

# Sets REPO_ARGS (array) from -R/--repo in the words, and PR_NUM.
gh_target() {
  REPO_ARGS=(); PR_NUM=""
  local i w
  for ((i = 3; i < ${#W[@]}; i++)); do
    w=${W[i]}
    case "$w" in
      -R|--repo) REPO_ARGS=(-R "${W[i+1]:-}"); i=$((i + 1)) ;;
      --repo=*) REPO_ARGS=(-R "${w#--repo=}") ;;
      -R?*) REPO_ARGS=(-R "${w#-R}") ;;
      -b|--body|-t|--subject|-F|--body-file|-A|--author-email|--match-head-commit) i=$((i + 1)) ;;
      -*) ;;
      *) [ -z "$PR_NUM" ] && PR_NUM=${w##*/} ;;
    esac
  done
}

rule_merge() {
  [ "${W[0]:-}" = gh ] && [ "${W[1]:-}" = pr ] && [ "${W[2]:-}" = merge ] || return 0
  gh_target
  local out err rc line state bad=0 n=0 rf
  rf=$(mktemp) || return 0
  out=$(gh pr checks ${PR_NUM:+"$PR_NUM"} "${REPO_ARGS[@]}" 2>"$rf"); rc=$?
  err=$(cat "$rf"); rm -f "$rf"
  if [ -z "$out" ]; then
    case "$err" in
      *"no checks reported"*|"") ;;
      *) return 0 ;;  # gh itself failed (auth, network): not ours to block on
    esac
    [ "$rc" -eq 0 ] && [ -n "$err" ] && return 0
    # A repo with no workflow files has no CI to wait for.
    local slug='{owner}/{repo}'
    [ "${#REPO_ARGS[@]}" -gt 0 ] && slug=${REPO_ARGS[1]}
    [ "$(gh api "repos/$slug/actions/workflows" -q '[.workflows[] | select(.path | startswith(".github/workflows/"))] | length' 2>/dev/null)" = 0 ] && return 0
    block "PR ${PR_NUM:-of this branch} has no checks listed. An empty list is not green: CI may not have started yet. Wait for the runs to appear (gh pr checks), then merge when every check passes."
  fi
  while IFS= read -r line; do
    [ -z "$line" ] && continue
    n=$((n + 1))
    state=$(awk -F'\t' '{print $2}' <<<"$line")
    case "$state" in pass|skipping) ;; *) bad=$((bad + 1)) ;; esac
  done <<<"$out"
  [ "$bad" -gt 0 ] && block "PR ${PR_NUM:-of this branch} has $bad of $n checks not passing (pending or failed). Wait for CI and merge only when every check reads pass or skipping."

  case " ${W[*]} " in *" --delete-branch "*|*" -d "*)
    local head dependents
    head=$(gh pr view ${PR_NUM:+"$PR_NUM"} "${REPO_ARGS[@]}" --json headRefName -q .headRefName 2>/dev/null) || return 0
    [ -z "$head" ] && return 0
    dependents=$(gh pr list "${REPO_ARGS[@]}" --base "$head" --state open --json number -q '.[].number' 2>/dev/null | tr '\n' ' ')
    [ -n "${dependents// /}" ] && block "--delete-branch would delete '$head', the base of open PR(s) ${dependents}: GitHub closes them. Retarget those PRs to the target branch first, or merge without --delete-branch."
    ;;
  esac
}

# $1 branch, $2 optional "owner/repo"
check_open_pr_source() {
  local b=$1 repo=${2:-} nums
  [ -z "$b" ] && return 0
  nums=$(gh pr list ${repo:+-R "$repo"} --head "$b" --state open --json number -q '.[].number' 2>/dev/null | tr '\n' ' ')
  [ -n "${nums// /}" ] && block "branch '$b' is the source of open PR(s) ${nums}: deleting it makes the host close them. List the open PRs first (gh pr list), keep every source branch of an open one, and delete only what is merged."
  return 0
}

rule_delete_remote_branch() {
  local i w
  if [ "${W[0]:-}" = git ] && [ "${W[1]:-}" = push ]; then
    local del=0
    for w in "${W[@]:2}"; do case "$w" in --delete|-d) del=1 ;; esac; done
    for ((i = 2; i < ${#W[@]}; i++)); do
      w=${W[i]}
      case "$w" in
        :?*) check_open_pr_source "${w#:}" ;;
        -*) ;;
        *) if [ "$del" -eq 1 ] && [ "$i" -gt 2 ]; then
             # first non-flag word is the remote
             local pos=0 j
             for ((j = 2; j < i; j++)); do case "${W[j]}" in -*) ;; *) pos=$((pos + 1)) ;; esac; done
             [ "$pos" -ge 1 ] && check_open_pr_source "$w"
           fi ;;
      esac
    done
  elif [ "${W[0]:-}" = gh ] && [ "${W[1]:-}" = api ]; then
    case " ${W[*]} " in *" -X DELETE "*|*" --method DELETE "*|*" -XDELETE "*) ;; *) return 0 ;; esac
    for w in "${W[@]:2}"; do
      case "$w" in
        */git/refs/heads/*)
          local path=${w#/} repo=""
          case "$path" in repos/*/*/git/refs/heads/*) repo=$(cut -d/ -f2,3 <<<"$path") ;; esac
          check_open_pr_source "${path#*/git/refs/heads/}" "$repo" ;;
      esac
    done
  fi
}

rule_shared_space() {
  local w i
  case "${W[0]:-}" in
    docker)
      case "${W[1]:-} ${W[2]:-}" in
        "volume prune"|"system prune")
          block "'docker ${W[1]} prune' deletes volumes/images other sessions and projects use. Delete only exact paths or resources you created; list anything else for the user's numbered pick." ;;
      esac ;;
    rm|find)
      local recursive=0 destructive=0
      if [ "${W[0]}" = rm ]; then
        for w in "${W[@]:1}"; do
          case "$w" in
            --recursive) recursive=1 ;;
            --*) ;;
            -*[rR]*) recursive=1 ;;
          esac
        done
        destructive=$recursive
      else
        case " ${W[*]} " in *" -delete "*|*" -exec rm "*|*" -execdir rm "*) destructive=1 ;; esac
      fi
      [ "$destructive" -eq 1 ] || return 0
      for ((i = 1; i < ${#W[@]}; i++)); do
        w=${W[i]}
        [ "${W[0]}" = find ] && case "$w" in -*|\(|\!) break ;; esac
        [ "${W[0]}" = rm ] && case "$w" in -*) continue ;; esac
        w=${w//\"/}; w=${w//\'/}
        w=${w/#\~/$HOME}; w=${w/#\$HOME/$HOME}; w=${w/#\$\{HOME\}/$HOME}
        case "$w" in
          */../*|*/..) case "$w" in /tmp*|/var/tmp*) block "path '$w' climbs out with '..' inside shared space; use an absolute path under your session scratch (/tmp/claude-*/)." ;; esac ;;
        esac
        case "$w" in
          /tmp/claude-*/*|/var/tmp/claude-*/*) ;;
          /tmp|/tmp/*|/var/tmp|/var/tmp/*)
            block "'$w' is shared space (/tmp, /var/tmp) outside your session scratch (/tmp/claude-*/). Delete only exact paths you created; list anything else for the user's numbered pick." ;;
          "$HOME/.cache"|"$HOME/.cache/")
            block "'~/.cache' as a whole is shared by every tool and session. Delete only exact paths you created; list anything else for the user's numbered pick." ;;
        esac
      done ;;
  esac
}

# Force push in any spelling: after git's global options (-C, -c), bundled (-uf), +refspec, --mirror.
# --force-with-lease stays allowed: a rebased feature branch needs it.
rule_force_push() {
  [ "${W[0]:-}" = git ] || return 0
  local i=1 w q
  while [ "$i" -lt "${#W[@]}" ]; do
    case "${W[i]}" in
      -C|-c|--git-dir|--work-tree|--namespace)
        i=$((i + 1)); w=${W[i]:-}; q=${w:0:1}
        # a quoted value with spaces was split into several words
        if [ "$q" = '"' ] || [ "$q" = "'" ]; then
          while { [ "${#w}" -lt 2 ] || [ "${w: -1}" != "$q" ]; } && [ "$i" -lt "${#W[@]}" ]; do i=$((i + 1)); w=${W[i]:-}; done
        fi ;;
      -*) ;;
      *) break ;;
    esac
    i=$((i + 1))
  done
  [ "${W[i]:-}" = push ] || return 0
  for w in "${W[@]:i+1}"; do
    w=${w//\"/}; w=${w//\'/}
    case "$w" in
      --force|--mirror|+?*) ;;
      --*) continue ;;
      -*f*) ;;
      *) continue ;;
    esac
    block "'$w' makes this a force push, which overwrites the remote's history. Push normally; if a rebased feature branch needs it, use --force-with-lease, never on main or develop."
  done
}

# Claude Code stops to ask about an rm whose path is a variable that could be empty, even with
# permissions bypassed, and an agent then waits for a click nobody gives. Refused here instead.
rule_rm_variable() {
  local bad
  bad=$(printf '%s' "$1" | python3 -I -c '
import re, sys
cmd = re.sub(r"<<-?\s*([\x27\"]?)(\w+)\1([^\n]*)\n.*?^\s*\2\s*$", r"\3", sys.stdin.read(), flags=re.S | re.M)
for seg in re.split(r"&&|\|\||[;|&\n]|\$\(", cmd):
    m = re.match(r"\s*(?:(?:do|then|else|sudo|command|nohup|time|\{|\(|\w+=\S*)\s+)*rm\s+(.*)", seg, re.S)
    for word in (m.group(1).split() if m else []):
        if word.startswith("-") or "\x27" in word: continue
        left = re.sub(r"\$\{\w+:\?[^}]*\}|\$HOME\b|\$\{HOME\}", "", word)
        if re.search(r"\$\w|\$\{", left):
            print(word); sys.exit()
' 2>/dev/null) || return 0
  [ -n "$bad" ] && block "rm on '$bad': a variable that could be empty makes Claude Code stop and ask, and nobody may be there. Write the literal path, or \"\${VAR:?}\"/... for every variable in it."
  return 0
}

main() {
  local input cmd seg
  input=$(cat) || exit 0
  cmd=$(printf '%s' "$input" | python3 -I -c 'import json,sys
d=json.load(sys.stdin)
if d.get("tool_name","Bash")=="Bash": print(d["tool_input"]["command"])' 2>/dev/null) || exit 0
  [ -z "$cmd" ] && exit 0

  W=()
  rule_kill_by_name "$cmd"
  rule_rm_variable "$cmd"
  while IFS= read -r seg; do
    words "$seg"
    [ "${#W[@]}" -eq 0 ] && continue
    rule_kill_by_name "$seg"
    rule_force_push
    rule_merge
    rule_delete_remote_branch
    rule_shared_space
  done < <(printf '%s\n' "$cmd" | sed -E 's/(&&|\|\||;|\|)/\n/g; s/\$\(/\n/g')
  exit 0
}

main

#!/usr/bin/env zsh
#
# claude-launcher.zsh — sourced from .zshrc, which finds it next to itself in
# home-repo/shell/.
#
# ============================================================
#  Claude Code — account launcher
#
#    claude               -> pick a slot, then launch
#    claude --slot=1      -> straight in, no menu
#    claude-slot1         -> same thing, historical alias
#
#    claude --resume      -> flags pass straight through
#    claude --slot=2 --resume          -> they combine
#    CLAUDE_ACCOUNT=slot1 claude ...   -> skips the menu
#
#  Runs with --dangerously-skip-permissions by DEFAULT.
#  Pass --safe (or set CLAUDE_SAFE=1) to get normal permission prompts back.
#
#  Every slot is symmetric and lives under ~/.claude/workspaces/. The menu,
#  the claude-slot<n> functions and the dispatch are all built from the
#  manifest, so adding an account is a line in slots.txt and nothing else:
#    slot N = CLAUDE_CONFIG_DIR=~/.claude/workspaces/<folder>, where the folder
#    comes from slots.txt: that file is the single source of the names
#
#  Each workspace is independent: its own credentials, session history and
#  automatic memory. What they share are the CLAUDE.md files, because those
#  are loaded by walking the project's directory tree, not the
#  config dir.
#
#  CAREFUL: since both live inside ~/.claude, one `rm -rf ~/.claude` takes
#  both accounts out at once. Never delete ~/.claude.
# ============================================================
# The slot names come from slots.txt next to this file (symlinks resolved), the
# single source. If the file is missing the launcher says so rather than
# inventing names.
_claude_slots_file="${${(%):-%x}:A:h}/slots.txt"
# reset on every load: otherwise a value inherited from the environment doubles up
CLAUDE_SLOTS=""
if [[ -r "$_claude_slots_file" ]]; then
  while read -r _idx _dir _label; do
    [[ -z "$_idx" || "$_idx" == \#* ]] && continue
    export "CLAUDE_SLOT${_idx}_DIR"="$HOME/.claude/workspaces/$_dir"
    export "CLAUDE_SLOT${_idx}_LABEL"="${_label:-$_dir}"
    CLAUDE_SLOTS+="${CLAUDE_SLOTS:+ }$_idx"
  done < "$_claude_slots_file"
fi
if [[ -z "${CLAUDE_SLOTS:-}" ]]; then
  print -u2 "claude-launcher: could not read $_claude_slots_file — no slots defined"
fi
export CLAUDE_SLOTS

# Which slot a non-interactive call uses: scripts and pipes run on the work
# account. Pinned to an index on purpose rather than derived from the manifest's
# order, so adding a slot never moves it. Override it in the environment.
: "${CLAUDE_DEFAULT_SLOT:=2}"
export CLAUDE_DEFAULT_SLOT
unset _claude_slots_file _idx _dir _label

typeset -g CLAUDE_BOX_W=58

# email of the session stored in a given .claude.json (empty if none)
_claude_who() {
  local f="$1"
  [[ -r "$f" ]] || return
  python3 -c 'import json, sys
try:
    a = json.load(open(sys.argv[1])).get("oauthAccount") or {}
    print(a.get("emailAddress") or "signed in", end="")
except Exception:
    pass' "$f" 2>/dev/null
}

# one padded row inside the box.  $1 = plain text (measured), $2 = styled text
_claude_row() {
  local pad=$(( CLAUDE_BOX_W - ${#1} ))
  (( pad < 0 )) && pad=0
  print -P "  %F{240}│%f${2}$(printf "%*s" $pad "")%F{240}│%f"
}

_claude_rule() {   # $1 = ╭╮ or ╰╯
  local line
  line="$(printf '─%.0s' {1..$CLAUDE_BOX_W})"
  print -P "  %F{240}${1[1]}${line}${1[2]}%f"
}

# launch claude with a given config dir.
# Injects --dangerously-skip-permissions unless --safe / CLAUDE_SAFE is set,
# or the flag is already present in the arguments.

# Export ~/.vault/shared.env plus the slot's own file (named after its folder
# in slots.txt) into the current shell. Only ever called inside the subshells
# below, so the secrets reach that Claude Code session and nothing else. The
# files are plain dotenv, written by vault (next to this file).
_claude_vault_env() {
  local vault="${VAULT_DIR:-$HOME/.vault}" f
  for f in "$vault/shared.env" "$vault/${1:t}.env"; do
    [[ -r "$f" ]] || continue
    set -a; source "$f"; set +a
  done
}

_claude_run() {
  local cfgdir="$1"; shift

  local skip=1
  local -a args=()
  local a
  for a in "$@"; do
    case "$a" in
      --safe|--no-bypass)             skip=0 ;;
      --dangerously-skip-permissions) skip=0; args+=("$a") ;;
      *)                              args+=("$a") ;;
    esac
  done
  [[ -n "$CLAUDE_SAFE" ]] && skip=0
  (( skip )) && args=(--dangerously-skip-permissions "${args[@]}")

  mkdir -p "$cfgdir"
  ( _claude_vault_env "$cfgdir"; export CLAUDE_CONFIG_DIR="$cfgdir"; command claude "${args[@]}" )
}

# One claude-slot<n> per line in slots.txt, defined from the manifest rather
# than written out by hand: a new account is a line in the file, not an edit
# here. The historical names claude-slot1 / claude-slot2 keep working because
# they are simply what the first two indices generate.
_claude_slot_dir() {
  local v="CLAUDE_SLOT${1}_DIR"
  print -r -- "${(P)v}"
}

# ${=...}: unlike bash, zsh does not word-split without this.
for _i in ${=CLAUDE_SLOTS}; do
  eval "claude-slot${_i}() { _claude_run \"\$(_claude_slot_dir ${_i})\" \"\$@\" }"
done
unset _i

claude() {
  # --slot=1 / --slot 2 pick the account without going through the menu.
  # They are stripped from the arguments first, because claude itself does
  # not understand the option. The `dev` script uses this to open the pane
  # on the project's account.
  local _slot="" _a; local -a _rest=(); local _want=0
  for _a in "$@"; do
    if (( _want )); then _slot="$_a"; _want=0; continue; fi
    case "$_a" in
      --slot=*) _slot="${_a#--slot=}" ;;
      --slot)   _want=1 ;;
      *)        _rest+=("$_a") ;;
    esac
  done
  set -- "${_rest[@]}"

  # Accepts either the bare index or the slotN spelling, for any slot the
  # manifest declares.
  local _n="${_slot#slot}"
  if [[ -n "$_slot" ]]; then
    if [[ " $CLAUDE_SLOTS " == *" $_n "* ]]; then
      _claude_run "$(_claude_slot_dir "$_n")" "$@"; return $?
    fi
    print -u2 "claude: invalid slot '$_slot' (declared: ${CLAUDE_SLOTS//$'\n'/ })"
    return 1
  fi

  # slot forced by env var: skip the menu entirely
  local _env="${CLAUDE_ACCOUNT#slot}"
  if [[ -n "$_env" && " $CLAUDE_SLOTS " == *" $_env "* ]]; then
    _claude_run "$(_claude_slot_dir "$_env")" "$@"; return $?
  fi

  # non-interactive (scripts, pipes): never block on input. Which slot that is
  # comes from CLAUDE_DEFAULT_SLOT, set once near the top of this file.
  if [[ ! -o interactive ]]; then
    _claude_run "$(_claude_slot_dir "$CLAUDE_DEFAULT_SLOT")" "$@"
    return $?
  fi

  local mode flags
  if [[ -n "$CLAUDE_SAFE" ]] || [[ "$*" == *--safe* ]]; then
    mode="permission prompts on"
  else
    mode="permissions bypassed"
  fi
  flags="$*"

  print
  print -P "   %B%F{214}✳%f%b  %BClaude Code%b %F{240}· account launcher%f"
  print
  _claude_rule "╭╮"
  _claude_row "" ""
  _claude_row \
    "   Which account?" \
    "   %F{250}Which account?%f"
  _claude_row "" ""
  # _n is already local from the --slot parsing above. Declaring it again here
  # would not redeclare it: zsh prints `_n=''` instead, right into the menu.
  local _label_var _label _who _who_style
  for _n in ${=CLAUDE_SLOTS}; do
    _label_var="CLAUDE_SLOT${_n}_LABEL"
    _label="${(P)_label_var}"
    _who="$(_claude_who "$(_claude_slot_dir "$_n")/.claude.json")"
    if [[ -n "$_who" ]]; then _who_style="%F{252}"; else _who="not signed in"; _who_style="%F{240}"; fi
    _claude_row \
      "   $_n  $_label   $_who" \
      "   %B%F{39}${_n}%f%b  %B${_label}%b   ${_who_style}${_who}%f"
  done
  _claude_row "" ""
  _claude_rule "╰╯"
  print

  if [[ -n "$flags" ]]; then
    print -P "   %F{214}⚡%f %F{245}$mode%f  %F{240}·%f  %F{250}$flags%f"
  else
    print -P "   %F{214}⚡%f %F{245}$mode%f"
  fi
  print

  local ans
  read -k 1 "ans?   $(print -P '%B%F{39}▸%f%b') "
  print

  # Enter takes the first slot declared in the manifest.
  [[ "$ans" == $'\n' || "$ans" == $'\r' ]] && ans="${${=CLAUDE_SLOTS}[1]}"
  if [[ " $CLAUDE_SLOTS " == *" $ans "* ]]; then
    # Wipe the menu before Claude Code draws: newer versions no longer clear
    # the screen on start, so the box would stay above the session.
    print -n '\e[H\e[2J\e[3J'
    _claude_run "$(_claude_slot_dir "$ans")" "$@"
  else
    print -P "   %F{240}cancelled%f"; return 1
  fi
}

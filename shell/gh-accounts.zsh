# ============================================================
#  GitHub CLI — one account per folder, in this shell only
#
#  gh keeps every logged-in account in ~/.config/gh/hosts.yml
#  (`gh auth login` adds one). Instead of `gh auth switch`, which changes the
#  active account for every shell and every Claude session on the machine,
#  this hook exports GH_TOKEN for the account that owns the current folder.
#  gh and git (through `gh auth git-credential`) both honour GH_TOKEN, and only
#  this shell and what it starts see it.
#
#  GH_ACCOUNT_DIRS maps a folder prefix to a gh login; the longest prefix
#  wins. Outside every prefix GH_TOKEN is unset and gh's active account is
#  used. `gh auth status` shows which token is in effect.
# ============================================================
typeset -gA GH_ACCOUNT_DIRS
GH_ACCOUNT_DIRS=(
  # "$HOME/projects/work"  "<second gh login>"
)

_gh_account_apply() {
  local dir best="" login=""
  for dir in "${(@k)GH_ACCOUNT_DIRS}"; do
    if [[ "$PWD/" == "$dir/"* && ${#dir} -gt ${#best} ]]; then
      best="$dir"
      login="${GH_ACCOUNT_DIRS[$dir]}"
    fi
  done
  # Nothing changed since the last folder: keep the token we have.
  [[ "$login" == "${_GH_ACCOUNT_LOGIN-}" ]] && return
  if [[ -z "$login" ]]; then
    unset GH_TOKEN _GH_ACCOUNT_LOGIN
    return
  fi
  local token
  if token="$(gh auth token --hostname github.com --user "$login" 2>/dev/null)" && [[ -n "$token" ]]; then
    export GH_TOKEN="$token"
    typeset -g _GH_ACCOUNT_LOGIN="$login"
  else
    unset GH_TOKEN _GH_ACCOUNT_LOGIN
    print -u2 "gh-accounts: no token for '$login'; run: gh auth login --hostname github.com --web"
  fi
}

if command -v gh >/dev/null 2>&1; then
  autoload -Uz add-zsh-hook
  add-zsh-hook chpwd _gh_account_apply
  _gh_account_apply
fi

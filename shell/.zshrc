# ============================================================
#  .zshrc — reconstruido 2026-08-01
#  Plugins standalone en ~/.zsh (sin oh-my-zsh)
# ============================================================

# --- powerlevel10k instant prompt (debe ir de primero) ---
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# ------------------------------------------------------------
#  PATH
# ------------------------------------------------------------
# Environment and PATH live in .zprofile. Login shells (terminals on macOS and
# WSL) have already read it; a non-login interactive shell has not.
[[ -o login ]] || source "$HOME/.zprofile"

# fnm (node version manager) — without this there is no `node` on the PATH.
if command -v fnm >/dev/null 2>&1; then
  eval "$(fnm env --use-on-cd --shell zsh)"
fi

# ------------------------------------------------------------
#  Historial
# ------------------------------------------------------------
HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=50000
setopt HIST_IGNORE_ALL_DUPS    # do not store duplicates
setopt HIST_IGNORE_SPACE       # a command starting with a space is not stored
setopt HIST_REDUCE_BLANKS
setopt SHARE_HISTORY           # history shared across sessions
setopt EXTENDED_HISTORY        # guarda timestamps

# ------------------------------------------------------------
#  Completado
# ------------------------------------------------------------
fpath=("$HOME/.zsh/zsh-completions/src" $fpath)

autoload -Uz compinit
# regenerate the dump only once a day (faster startup)
if [[ -n ${ZDOTDIR:-$HOME}/.zcompdump(#qN.mh+24) ]]; then
  compinit
else
  compinit -C
fi

zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'   # case-insensitive
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

# ------------------------------------------------------------
#  Plugins  (syntax-highlighting va de ULTIMO, es requisito)
# ------------------------------------------------------------
source "$HOME/.zsh/zsh-autosuggestions/zsh-autosuggestions.zsh"
ZSH_AUTOSUGGEST_STRATEGY=(history completion)

# ------------------------------------------------------------
#  Tema
# ------------------------------------------------------------
source "$HOME/.zsh/powerlevel10k/powerlevel10k.zsh-theme"
[[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh

# ------------------------------------------------------------
#  Aliases
# ------------------------------------------------------------
# Debian renames two binaries: bat -> batcat and fd -> fdfind. macOS installs
# them under the upstream name. They are resolved ONCE here and the functions
# below use $BAT and $FD, so they behave the same on both platforms.
BAT="$(command -v batcat || command -v bat)"
FD="$(command -v fdfind  || command -v fd)"
[[ -n "$BAT" ]] && alias bat="$BAT"

# eza en lugar de ls
if command -v eza >/dev/null; then
  alias ls='eza --group-directories-first'
  alias ll='eza -lh --group-directories-first --git'
  alias la='eza -lha --group-directories-first --git'
  alias lt='eza --tree --level=2'
fi

alias g='git'
alias gs='git status -sb'
alias dc='docker compose'

[[ -n "$FD" ]] && alias fd="$FD"

# ------------------------------------------------------------
#  Explorar: fzf + fd
#
#    cdf          -> saltar a un directorio
# ------------------------------------------------------------
export FZF_DEFAULT_OPTS='--height=60% --layout=reverse --border=rounded --info=inline'
[[ -n "$FD" ]] && \
  export FZF_DEFAULT_COMMAND="$FD --type f --hidden --exclude .git"



cdf() {
  local dir
  dir=$("$FD" --type d --hidden --exclude .git 2>/dev/null | fzf) || return
  [[ -n "$dir" ]] && cd "$dir"
}

# ============================================================
#  Claude Code — account launcher
#
#  The launcher lives next to this file in home-repo/shell/ (found through
#  the ~/.zshrc symlink). The slot details live there.
# ============================================================
_zshrc_dir="${${(%):-%x}:A:h}"
if [[ -r "$_zshrc_dir/claude-launcher.zsh" ]]; then
  source "$_zshrc_dir/claude-launcher.zsh"
fi
# GitHub CLI: the account follows the folder, in this shell only.
if [[ -r "$_zshrc_dir/gh-accounts.zsh" ]]; then
  source "$_zshrc_dir/gh-accounts.zsh"
fi
unset _zshrc_dir

# ------------------------------------------------------------
#  Keybindings
# ------------------------------------------------------------
bindkey -e                          # modo emacs
bindkey '^[[A' history-search-backward   # flecha arriba = buscar en historial
bindkey '^[[B' history-search-forward
bindkey '^[[1;5C' forward-word           # ctrl+derecha
bindkey '^[[1;5D' backward-word          # ctrl+izquierda

# fzf
if command -v fzf >/dev/null; then
  source <(fzf --zsh) 2>/dev/null
fi

# ------------------------------------------------------------
#  syntax-highlighting: ALWAYS at the end of the file
# ------------------------------------------------------------
source "$HOME/.zsh/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"

# ============================================================
#  .zprofile — environment for login shells
#  PATH lives here, not in .zshrc, so non-interactive login shells
#  (`zsh -lc`, wsl.exe, ssh) see the same tools as a terminal.
#  .zshrc sources this file when the shell is not a login shell.
# ============================================================

typeset -U path PATH   # dedupe: .zshrc may source this file again

# Homebrew (macOS). Its installer usually writes this line into a local
# ~/.zprofile; this file replaces that one, so the line has to live here.
[[ -x /opt/homebrew/bin/brew ]] && eval "$(/opt/homebrew/bin/brew shellenv)"

export PATH="$HOME/.local/bin:$PATH"          # claude, uv, cloudflared...

# root of the projects tree: install.sh uses it
export PROJECT_ROOT="$HOME/projects"

# rustup (cargo, rustc), installed by lib/toolchain.sh: Tauri apps
# (~/projects/nimbus) need it. The guard keeps the line harmless without it.
[[ -d "$HOME/.cargo/bin" ]] && export PATH="$HOME/.cargo/bin:$PATH"

export PNPM_HOME="$HOME/.local/share/pnpm"
export PATH="$PNPM_HOME:$PATH"

# fnm binary. On WSL it lives in ~/.local/share/fnm; on Mac Homebrew puts it on
# the PATH. `fnm env` (which puts `node` on the PATH) stays in .zshrc because
# its --use-on-cd hook only makes sense in an interactive shell.
export FNM_PATH="$HOME/.local/share/fnm"
[[ -x "$FNM_PATH/fnm" ]] && export PATH="$FNM_PATH:$PATH"


# User-level CLIs installed outside a package manager (Antigravity, opencode).
export PATH="$HOME/.local/bin:$HOME/.opencode/bin:$PATH"

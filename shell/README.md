# shell

The zsh and git config for both machines. There is no installer: link each file by hand,
once per machine. The real files live here; `$HOME` holds only symlinks.

```sh
R=~/projects/home-repo
ln -sfn $R/shell/.zshrc     ~/.zshrc
ln -sfn $R/shell/.zprofile  ~/.zprofile
ln -sfn $R/shell/.p10k.zsh  ~/.p10k.zsh
ln -sfn $R/git/.gitconfig   ~/.gitconfig
mkdir -p ~/.local/bin && ln -sfn $R/shell/vault ~/.local/bin/vault
```

`.zshrc` sources `claude-launcher.zsh` from its own real folder, and the launcher reads
`slots.txt` from the same place, so neither needs a link of its own.

What `.zshrc` expects to find on the machine, installed by hand:

- the standalone plugins in `~/.zsh/`: `powerlevel10k`, `zsh-autosuggestions`,
  `zsh-syntax-highlighting`
- `fzf`, `fd`, `fnm`, `uv` and `delta` (git pages through it)

## Files

| File | What it does |
|---|---|
| `.zshrc`, `.zprofile` | Shell, PATH, plugins, keybindings |
| `.p10k.zsh` | Powerlevel10k prompt |
| `claude-launcher.zsh` | `claude` opens a menu to pick the account; each account is a `CLAUDE_CONFIG_DIR` under `~/.claude/workspaces/` |
| `slots.txt` | The accounts the launcher offers |
| `vault` | Writes the secrets in `~/.vault/*.env` that the launcher loads into each session. The secrets never enter this repo |
| `../git/.gitconfig` | Git identity, delta, credential helpers |

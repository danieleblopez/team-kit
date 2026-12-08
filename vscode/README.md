# VS Code

The editor setup: settings, extensions and the theme. VS Code runs on Windows and opens the
code in WSL, so its settings file cannot be a symlink into this repo. `sync.sh` copies it.

| File | What it is |
|---|---|
| `settings.json` | The user settings, the same file VS Code edits |
| `extensions.txt` | The extensions to install, and on which side each one runs |
| `theme/` | Midnight Contrast, the theme, as source |
| `sync.sh` | Copies settings in either direction and installs extensions and the theme |
| `on-edit.sh` | The hook that runs `sync.sh` after an edit in this folder |

## Use

```bash
vscode/sync.sh status   # do VS Code's settings differ from the repo?
vscode/sync.sh pull     # VS Code -> repo, after changing a setting in the editor
vscode/sync.sh settings # repo -> VS Code: settings only
vscode/sync.sh push     # repo -> VS Code: settings, extensions, theme
```

Inside a Claude Code session started in the home repo this is automatic: a hook
(`on-edit.sh`, registered in `.claude/settings.json`) runs `settings` after an edit to
`settings.json`, and `push` after an edit to the theme or to `extensions.txt`. It fires on
the Edit and Write tools only; a change made any other way needs the command by hand.

A real symlink is not an option: creating one on Windows needs administrator rights or
Developer Mode, and VS Code would lose its settings whenever WSL is not running.

`push` overwrites VS Code's settings file with the repo's. Run `status` first when the
editor may hold changes that were never pulled.

On a new machine: install VS Code and the Fira Code and FiraCode Nerd Font fonts on Windows,
open a WSL window once so the `code` command exists, then run `push`.

## Changing things

- **A setting**: change it in VS Code, then `pull` and commit. Editing `settings.json` here
  and running `push` works too.
- **An extension**: add a line to `extensions.txt`. `ui` is for what runs in the window
  (themes, icons); `wsl` is for what reads the code (linters, language support). `push`
  installs what is listed and removes nothing.
- **The theme**: edit `theme/themes/midnight-contrast-color-theme.json`, raise `version` in
  `theme/package.json`, run `push`, then "Developer: Reload Window" in VS Code. Without a
  new version VS Code keeps the installed copy.

## The theme

High contrast on a near-black neutral background (`#0b0e14`). One colour per kind of token:

| Colour | Tokens |
|---|---|
| Violet `#d4a1ff` | Declarations and imports: `const`, `function`, `import` |
| Coral `#ff8fa3` | Control flow: `if`, `return`, `await`, `for` |
| Blue `#73c8ff` | Functions and calls |
| Green `#a8e08f` | Strings |
| Orange `#ffad66` | Numbers, booleans, upper-case constants |
| Yellow `#ffd580` | Types and classes |
| Cyan `#8fe3e6` | Properties and object keys |
| Pink `#f4b8c8` | Parameters |
| Lavender `#c8d3f5` | Variables |
| Grey `#8a94a6`, italic | Comments |

`theme/build.py` packs the folder into a `.vsix` with Python alone, so the host needs
neither Node nor `vsce`. `push` leaves the file in `%USERPROFILE%\vscode-themes\`.

## Projects that run only in Docker

Their dependencies live in the image, so the editor finds no types and marks every import
as an error. Install them on the host for the editor alone:

```bash
pnpm install --frozen-lockfile --ignore-scripts
```

The project still runs only in Docker. Repeat it when the lockfile changes.

## Not covered

- macOS. There the settings file is
  `~/Library/Application Support/Code/User/settings.json` and can be a plain symlink.
- The machine-scope settings for WSL (file watcher and search excludes): `machine-settings.json`,
  linked by hand, outside `sync.sh`:
  `ln -sfn ~/projects/home-repo/vscode/machine-settings.json ~/.vscode-server/data/Machine/settings.json`

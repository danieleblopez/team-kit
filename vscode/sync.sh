#!/usr/bin/env bash
# Keeps VS Code and this folder in step. WSL only: VS Code runs on Windows and
# cannot follow a symlink into WSL, so the settings file is copied, not linked.
#
#   sync.sh status   show whether VS Code's settings differ from settings.json
#   sync.sh pull     VS Code -> repo   (after changing a setting in the editor)
#   sync.sh settings repo -> VS Code   (settings only; fast)
#   sync.sh push     repo -> VS Code   (settings, extensions and the theme)
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_SETTINGS="$HERE/settings.json"

command -v cmd.exe >/dev/null || { echo "sync.sh runs from WSL only" >&2; exit 1; }

# cmd.exe refuses a WSL working directory, so every call runs from /mnt/c.
# stdin is closed on purpose: cmd.exe would otherwise swallow the rest of a
# `while read` loop that calls it.
win() { (cd /mnt/c && cmd.exe /c "$@" 2>/dev/null < /dev/null | tr -d '\r'); }

appdata="$(wslpath "$(win echo %APPDATA%)")"
profile="$(wslpath "$(win echo %USERPROFILE%)")"
CODE_SETTINGS="$appdata/Code/User/settings.json"

settings_differ() { ! diff -q <(tr -d '\r' < "$CODE_SETTINGS") "$REPO_SETTINGS" >/dev/null; }

case "${1:-status}" in
  status)
    if settings_differ; then
      echo "settings differ (< VS Code, > repo):"
      diff <(tr -d '\r' < "$CODE_SETTINGS") "$REPO_SETTINGS" || true
    else
      echo "settings are in step"
    fi
    ;;
  pull)
    tr -d '\r' < "$CODE_SETTINGS" > "$REPO_SETTINGS"
    echo "pulled VS Code's settings into ${REPO_SETTINGS#"$HERE"/}"
    ;;
  settings)
    python3 -c 'import json,sys; json.load(open(sys.argv[1]))' "$REPO_SETTINGS"
    sed 's/$/\r/' "$REPO_SETTINGS" > "$CODE_SETTINGS"
    echo "settings pushed"
    ;;
  push)
    "${BASH_SOURCE[0]}" settings

    while read -r side id; do
      [[ -z "$side" || "$side" == \#* ]] && continue
      case "$side" in
        ui)  win code --install-extension "$id" --force | grep -iE 'installed|failed' || true ;;
        wsl) code --install-extension "$id" --force 2>/dev/null < /dev/null | grep -iE 'installed|failed' || true ;;
        *)   echo "extensions.txt: unknown side '$side'" >&2; exit 1 ;;
      esac
    done < "$HERE/extensions.txt"

    vsix="$(python3 "$HERE/theme/build.py" "$profile/vscode-themes")"
    win code --install-extension "$(wslpath -w "$vsix")" --force | grep -iE 'installed|failed' || true
    ;;
  *)
    sed -n '2,8p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
    exit 1
    ;;
esac

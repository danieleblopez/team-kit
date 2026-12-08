#!/usr/bin/env bash
# PostToolUse hook: an edit under vscode/ reaches VS Code without a manual push.
# Reads the hook JSON on stdin. A change to settings.json copies the settings;
# a change to the theme or the extension list runs the full push.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
path="$(python3 -c 'import json,sys; print((json.load(sys.stdin).get("tool_input") or {}).get("file_path") or "")')"
case "$path" in
  "$HERE/settings.json")                "$HERE/sync.sh" settings ;;
  "$HERE/theme/"*|"$HERE/extensions.txt") "$HERE/sync.sh" push ;;
esac

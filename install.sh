#!/usr/bin/env bash
# Link the team-kit skills, agents and user rules into Claude Code's config dir.
# Never overwrites an existing file; re-run it after adding skills.
set -euo pipefail
KIT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CFG="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
mkdir -p "$CFG/skills" "$CFG/agents"

link() {  # link SRC DST, unless DST exists
  if [[ -e "$2" || -L "$2" ]]; then
    [[ "$(readlink "$2" 2>/dev/null)" == "$1" ]] || echo "skip (exists): $2"
  else
    ln -s "$1" "$2" && echo "linked: $2"
  fi
}

for d in "$KIT"/skills/*/; do link "${d%/}" "$CFG/skills/$(basename "$d")"; done
for f in "$KIT"/agents/*.md; do link "$f" "$CFG/agents/$(basename "$f")"; done
if [[ -e "$CFG/CLAUDE.md" && "$(readlink "$CFG/CLAUDE.md" 2>/dev/null)" != "$KIT/claude/CLAUDE.md" ]]; then
  echo "you already have $CFG/CLAUDE.md: merge $KIT/claude/CLAUDE.md into it"
else
  link "$KIT/claude/CLAUDE.md" "$CFG/CLAUDE.md"
fi

python3 - "$CFG/settings.json" <<'PY'
import json, sys, pathlib
p = pathlib.Path(sys.argv[1])
s = json.loads(p.read_text()) if p.exists() and p.read_text().strip() else {}
env = s.setdefault("env", {})
if "CLAUDE_CODE_AUTO_COMPACT_WINDOW" in env:
    print(f"kept: CLAUDE_CODE_AUTO_COMPACT_WINDOW={env['CLAUDE_CODE_AUTO_COMPACT_WINDOW']}")
else:
    env["CLAUDE_CODE_AUTO_COMPACT_WINDOW"] = "200000"
    p.write_text(json.dumps(s, indent=2) + "\n")
    print(f"set: CLAUDE_CODE_AUTO_COMPACT_WINDOW=200000 in {p}")
PY
echo "done. Start a new Claude Code session to load it."

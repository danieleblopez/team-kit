#!/usr/bin/env bash
# PermissionRequest hook: a permission prompt with nobody to answer it stops the work until someone
# looks. Denies it, with the reason, when it comes from a subagent or while tmp/unattended exists
# (an unattended run). Otherwise says nothing and the prompt reaches the user. It never allows.
set -u
input=$(cat) || exit 0
root=$(cd "$(dirname "$0")/.." && pwd)
printf '%s' "$input" | python3 -I -c '
import json, os, sys, time
root = sys.argv[1]
d = json.load(sys.stdin)
tool = d.get("tool_name", "")
away = os.path.exists(os.path.join(root, "tmp", "unattended"))
deny = tool not in ("AskUserQuestion", "ExitPlanMode") and (bool(d.get("agent_id")) or away)
try:
    with open(os.path.join(root, "tmp", "permission-prompts.log"), "a") as f:
        f.write("%s %s agent=%s tool=%s keys=%s\n" % (time.strftime("%F %T"), "denied" if deny else "asked", d.get("agent_type") or d.get("agent_id") or "-", tool, ",".join(sorted(d))))
except OSError:
    pass
if deny:
    print(json.dumps({"hookSpecificOutput": {"hookEventName": "PermissionRequest", "decision": {"behavior": "deny", "message": "Denied by hooks/no-wait.sh: nobody is there to answer a permission prompt. Do it another way that needs none (literal paths instead of variables in rm, one simple command at a time). If there is no other way, skip it and say so in your report; do not work around the check."}}}))
' "$root" 2>/dev/null
exit 0

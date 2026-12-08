# team-kit

Skills, agents and working rules for Claude Code, taken from a setup used every day on
several production codebases. The goal is good work at a sane cost: most of what a session
spends goes into re-reading its own context, so the rules here keep that context small.

**Start with [`PLAYBOOK.md`](PLAYBOOK.md)**: how a task runs from idea to merged PR, with
the commands at each step (`/planner`, `/goal`, `/compact`, `/clear`, `/handoff`).

## Install (5 minutes)

```sh
git clone https://github.com/danieleblopez/team-kit.git ~/team-kit
cd ~/team-kit && claude
```

Then run `/adopt-team-kit`. It reads your setup, sorts the kit into what fits as is, what
to adapt and what is unsafe to copy, and installs only what you approve. To skip the
review, run `~/team-kit/install.sh` directly.

`install.sh` never overwrites anything you already have. It:

- links each skill in `skills/` and each agent in `agents/` into `~/.claude/`
  (or `$CLAUDE_CONFIG_DIR`), so `git pull` updates them;
- links `claude/CLAUDE.md` as your user-level `~/.claude/CLAUDE.md` when you have none,
  or tells you to merge it into yours;
- sets `CLAUDE_CODE_AUTO_COMPACT_WINDOW=200000` in your `~/.claude/settings.json`, so a
  session compacts at about 200k tokens instead of growing toward 1M.

## Read before you adopt it

- **`AGENTS.md` is one person's setup**: its repos, branches, trackers and review flow.
  Adapt its rules to your team before you use it as your own instructions.
- **`shell/` and `git/` are personal dotfiles and `install.sh` does not touch them.** Two
  settings in them are unsafe to copy blindly:
  - `shell/claude-launcher.zsh` starts Claude Code with `--dangerously-skip-permissions`
    by default (`--safe` turns it off). It relies on the `permissions.deny` rules in
    `.claude/settings.json` as the only guard.
  - `git/.gitconfig` sets `safe.directory = *`, a WSL workaround that turns off git's
    ownership check for every repo.
- Read what `install.sh` does before running it: it is 40 lines.

## What drives the cost

Every message re-sends the whole conversation. A session at 400k tokens pays 400k on each
call, about three times what the same work costs at 125k. So:

1. **One task per session.** `/clear` when a task closes and the next one starts.
2. **`/compact` when a block of work closes** inside a long task.
3. **`/handoff`** writes a file the next session starts from, so a fresh session costs
   little and loses nothing.
4. **Delegate wide reads to subagents** and keep their conclusions, not the file dumps.
5. **Implementers on Sonnet** when the brief settles every decision; Opus for risky blocks.
6. **Measure it**: `python3 scripts/usage_by_model.py 2026-12-07T04:00:00 ~/.claude --price --roles`
   prices your sessions since a UTC time, per model, role and agent.

## What is in here

| Path | What |
|---|---|
| `claude/CLAUDE.md` | User-level rules: context and cost |
| `skills/` | `adopt-team-kit`, `planner`, `handoff`, `pull-request`, `review-pr`, `adr`, `sharing`, `writing-for-agents`, `session-replay` |
| `agents/` | `implementer`, `reviewer`, `tester`: the build, review and test round |
| `REPOS.example.md` | Copy to `REPOS.md` (gitignored) and list your repos: skills read it |
| `docs/lessons.md` | The incidents behind the rules: read it before relaxing one |
| `AGENTS.md` | A full home-repo instruction file: the round, git, destructive actions. A template to adapt |
| `.claude/settings.json` | `permissions.deny` rules that still block deploys, migrations, force pushes and `.env` reads when prompts are bypassed |
| `scripts/usage_by_model.py` | Spend per model, role and agent from the local transcripts |
| `shell/`, `git/`, `vscode/` | The author's zsh, git and VS Code setup. Optional; each has its README |

This repo is generated from a private one; pull requests are read, but changes land there first.

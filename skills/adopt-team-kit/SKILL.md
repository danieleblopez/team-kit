---
name: adopt-team-kit
description: Adopt the team-kit on a developer's machine without surprises. Use when someone asks to install, set up, try or adopt team-kit, or to check which parts of it fit their environment before installing.
---

# Adopt the team-kit

The kit comes from one person's setup. Some of it works anywhere, some encodes their repos
and trackers, and a few settings are unsafe to copy blindly. This skill reviews the
developer's environment, sorts every piece into one of three groups, and installs only
what the developer approves.

Work read-only until step 4. The kit clone stays untouched: adaptations go in the
developer's own files, so `git pull` keeps updating the kit.

## 1. Read the environment

- Config dir: `$CLAUDE_CONFIG_DIR` or `~/.claude`. Note what is already there:
  `CLAUDE.md`, `settings.json` (its `env`, `permissions`, `hooks`, and whether it sets a
  permission mode), and every skill or agent whose name matches one in the kit.
- Accounts: whether the developer's Claude account and their GitHub or GitLab account are
  their own or shared with someone. A Claude plan is for one person, and a shared login
  mixes two people's work, so spend measurements and commit authorship stop meaning
  anything.
- How Claude Code is started: an alias, a launcher, `--dangerously-skip-permissions`.
- The developer's repos, which go in their `REPOS.md` (copied from `REPOS.example.md`):
  path, remote, integration branch, tracker (Jira, Asana, Linear, none), CI,
  commit language, who merges.
- OS and shell, and whether Docker is available (`sharing` builds its PDF in Docker).

Done when you can say, for each item above, what the developer has today.

## 2. Sort the kit into three groups

Start from this table and move an item when the environment says otherwise (a name
clash moves an item to "adapt"; a team that already bypasses permissions makes the deny
rules more urgent, not less).

| Group | Items | Why |
|---|---|---|
| **As is** | `claude/CLAUDE.md`, the `CLAUDE_CODE_AUTO_COMPACT_WINDOW` setting, skills `planner`, `handoff`, `adr`, `writing-for-agents`, `sharing`, agents `implementer`, `reviewer`, `tester`, `scripts/usage_by_model.py` | Generic: they assume no repo, tracker or branch flow |
| **Adapt** | `AGENTS.md` | Encodes the author's repos, branch flow, models and review round |
| | `pull-request`, `review-pr` | Assume `gh`, an integration branch and Jira or Asana. `review-pr` merges only when the developer's instructions delegate merging |
| | `session-replay` | Useful only with Sentry Session Replay |
| | `.claude/settings.json` `permissions.deny` | Lists deploy, migration and publish commands for npm, pnpm, Prisma, Drizzle and Laravel; add the team's own |
| **Sensitive** | `shell/claude-launcher.zsh` | Starts Claude Code with `--dangerously-skip-permissions` by default |
| | `git/.gitconfig` | `safe.directory = *` turns off git's ownership check in every repo; its credential helpers replace the developer's |
| | `.claude/settings.json` hooks | Run when a session starts in the kit clone: `vscode/on-edit.sh` pushes an edit of `vscode/settings.json` into the developer's VS Code, `hooks/prune-tmp.sh` deletes old files under the project's `tmp/` |
| | `shell/vault`, `shell/.zshrc`, `vscode/` | Personal: they replace a shell and an editor config wholesale |

Done when every top-level path in the kit is in exactly one group, with a reason that
names the developer's environment where it applies.

## 3. Report and ask

Give the developer the three groups, one line per item, then:

- each clash with an existing file, and the merge you propose;
- for each "adapt" item, the concrete edit (the branch, the tracker, the merge rule);
- a shared account, if there is one: say so first and recommend one account per person
  before anything is installed; the kit's spend and authorship tooling assumes it;
- for each "sensitive" item, what it changes and the safe alternative (start with
  `--safe`, list real repo paths in `safe.directory`, keep their own credential helper).

Ask which items to install. A sensitive item needs its own explicit yes.

Done when the developer has answered for every item.

## 4. Install what was approved

- Run the kit's `install.sh` for the "as is" group. It links skills and agents, never
  overwrites, and sets the autocompact window.
- Write adaptations into the developer's files: their `~/.claude/CLAUDE.md` or their own
  home repo's `AGENTS.md`. For `review-pr` merging, write the delegation there only if the
  developer asked for it.
- A skill that needs a different body is copied into the developer's config dir under the
  same name and edited there, and its link removed; tell them it no longer updates with
  `git pull`.

Done when a new Claude Code session lists the approved skills and agents,
`settings.json` carries the autocompact window, and
`python3 scripts/usage_by_model.py <yesterday as YYYY-MM-DD> ~/.claude --price` prints a total.

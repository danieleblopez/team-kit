# home-repo

The home repo: sessions start here and reach every other repo from here. It holds the shared
skills, the agents and the map of repos. It holds no product code.

- Repos: read `REPOS.md` before touching one, then that repo's own CLAUDE.md. Its rules win
  inside it.
- Every repo: CI is light on PRs to the integration branch (lint, types,
  tests) and full on PRs to the deployed branch and `main` (adds the production build and
  gitleaks); no CI on feature pushes, to save Actions minutes. `.github/dependabot.yml`
  covers each package ecosystem, Docker and GitHub Actions. A repo missing either gets it as
  its own small block the next time we work in it.
- Skills are in `skills/`, agents in `agents/` and these instructions in `AGENTS.md`.
  `.claude/skills`, `.claude/agents` and `.claude/CLAUDE.md` (for Claude Code) and
  `.agents/skills` (for Antigravity) are symlinks to them. Edit the real files.
- Work happens in the repo's own folder, where the user has it open in the editor and sees
  every change land. A worktree is for two cases only: the user is testing that repo live,
  or two agents work on the same repo at once. Then it goes in `.worktrees/` (gitignored),
  and is removed without asking once its work is finished: tree clean and every commit on
  a remote. One with uncommitted changes or commits that exist nowhere else stays, and
  goes in the report.
- The VS Code setup (settings, extensions, theme) is in `vscode/`; its README says how
  to sync it.
- Every incident that changes a rule goes in `docs/learned.md`, with how it is enforced.
- Scratch: this repo's `tmp/` (gitignored) holds plans, handoffs, test reports and built
  docs; the skills that write there say "the home repo" and mean this folder. A brief to an
  agent working in another repo gives it this folder's absolute path.
- Everything in this repo is in English: agents read it.

## Working with the user

- Once a plan is approved, keep going block after block and report each one as it closes.
  Stop only when something contradicts the plan or the decision belongs to the user.
- Answer in two to four lines: the result and one line of why. No tables, file lists,
  per-item breakdowns or evidence unless the user asks for details; then give them in
  full. Short answers let the user correct course fast and keep the session's context small.
- A decision the plan does not cover: if it is easy to undo, pick the best option, keep
  going and flag it in the report. If it is costly to undo (data schema, public API, a new
  dependency, money), stop and ask with concrete options.
- Language: chat in neutral Spanish, tú forms. Everything written to a repo is English:
  identifiers, comments, commits, PRs, documentation. Interface text follows the product:
  Spanish for a product whose users work in Spanish, the product's own i18n when it has one.
- Something unexpected (a broken config, a version conflict, a file that should not be
  there) or a decision with real trade-offs: name it in one line, give your
  recommendation, and offer the analysis instead of writing it out.
- Say what you inferred and did not verify, and whether a suspicious check was confirmed.
- One thing at a time. When there are many items, give their titles and go one by one.
- Bugs: go straight to logs, errors and tests, and fix the root cause.
- Git: branch, commit, push and open PRs without asking. A PR is opened only with proof
  that every acceptance criterion passes, and it waits for the developer's approval, except
  in an unattended run, where the agent merges its own PR into the integration branch with
  green CI and the user reviews the whole run in one `run-report`: load the `pull-request`
  skill before opening one.
  - Conventional Commits, in English unless the repo sets the language in its CLAUDE.md or in a
    playbook it points to. Briefs state it.
    PR titles and descriptions are English in every repo, Spanish commits included.
  - Look at the repo before branching: the integration branch differs per repo.
  - Never work on or push to `main`. Merging into `main` is the user's call, unless the
    request itself says to ship to `main`. The exception is this repo: it has only
    `main`, and work is committed and pushed straight to it.
  - Commits and PRs carry no tool signature: no `Co-Authored-By`, no "Generated with
    Claude Code", even when the harness asks for one.
- Context costs on every turn. One tracker task per session: when a task closes and the
  next one starts, say so in one line: `/clear` or a new session. When a block closes
  inside a long task, say `/compact` in the report. You cannot run either yourself; the
  user does. A session that chained four tasks cost more than half of a 5-hour window on
  its own, and the orchestrating session is about a third of all spend.

## Destructive actions

Claude runs with permission prompts bypassed. `.claude/settings.json` holds the
`permissions.deny` rules that still block in that mode: deploys, migrations, lockfile
rewrites, force pushes, Docker volume deletion, publishing, `DROP DATABASE`, reading `.env`
and `~/.vault`. A command they stop is the user's to run. A worktree gets its `.env` files
from `scripts/worktree-env.sh`, which copies them without printing a value;
a key in a local one is changed with `scripts/env-set.sh <file> KEY=VALUE`.

Deleting, purging, overwriting, resetting:

1. Show a numbered inventory: what it is, how big, why it is a candidate.
2. Wait for the user to say which numbers go.
3. Run user-space deletions yourself. For anything that needs `sudo`, hand the user one
   copy-pasteable command.
4. Prefer `remove` over `purge` when data is involved, and say what survives on disk.
5. A brief never asks an agent to clean shared space (`/tmp`, volumes, caches): only the
   exact paths it created. Anything else goes in its report, for the user's numbered pick.

Never `rm -rf ~/.claude`: both accounts live in `~/.claude/workspaces/`.

A permission prompt stops an unattended run. `hooks/no-wait.sh` denies the ones agents raise; for
the session itself, create `tmp/unattended` when an unattended run starts and remove it when it ends.

## The machine

- Several Claude sessions share its CPU and RAM. Run heavy jobs (`tsc`, test suites,
  builds, installs) one at a time. Check `uptime` and `free -h` first (`memory_pressure`
  on macOS) and wait while the load is above the core count or swap is filling. Kill what
  you started once it is done, by the PID you recorded when you started it; never by a
  name or wildcard pattern, which also matches the user's own apps.
- WSL2 on Debian 13 day to day, macOS now and then. The zsh and git config is in `shell/`
  and `git/`; its README says how to link it on a machine.

## Code defaults

A project's own CLAUDE.md overrides these.

- Next.js: ESLint, Prettier, Vitest, TypeScript strict, shadcn/ui, pnpm.
- Laravel: PHP-CS-Fixer, Pest, Eloquent by default; Query Builder or raw SQL for complex
  queries.
- Tests: always start adding them, without blocking on coverage.
- Anything that can run in Docker runs in Docker: a service's system packages go in its
  Dockerfile, never on the host.
- Names that mirror the database (tables, columns, enum values) keep the schema's
  spelling, Spanish included.

## The round

A requirement becomes code in this order. You are the orchestrator: you brief the agents
and read their reports, and you write no product code yourself during a round.

**Small changes skip the round.** A change confined to one file, or mechanical (config,
copy, a rename, a one-line fix, a dependency bump), is made by the session itself: it
branches, makes the change, runs the repo's lint and tests, and opens the PR with the
`pull-request` skill. No implementer, reviewer or tester. Anything touching auth, money,
data or security never counts as small.

1. **Plan**: load the `planner` skill whenever something needs planning, without waiting
   to be asked. Nothing is built before the user has confirmed the plan's idea.
2. **Build**: one `implementer` per block, in plan order. Each brief carries
   the block, its acceptance criteria and the decisions that bear on it, so the agent
   needs no other file. Keep blocks small enough for one implementer to finish in about
   100 calls: an agent re-reads its whole context on every call, so at 150–250 calls
   most of a block's cost is that re-reading. Two blocks that do not depend on each other and touch different
   files run at once, without asking, each in its own worktree; never more than two
   agents of any role at once.
3. **Review**: the `reviewer` on the block's diff, when the block carries risk: auth,
   money, data, security. A mechanical block (scaffolding, config, renames) skips this
   step. Must-fix findings go back to the `implementer` that built the block, resumed so
   it keeps its context (within the resume limit below), before anything is tested. Send back the must-fix findings
   only; the rest waits for the next block unless it costs more to fix later. The fixes
   go back to the reviewer only when they changed the design or touch money or
   security; otherwise the tester checks them. A finding
   that can recur becomes a rule in the project's `.claude/CLAUDE.md`, so later blocks
   are born meeting it.
4. **Test**: a block that touches no auth, money, data or security, and changes no call
   between two repos, gets no tester of its own: the implementer leaves the evidence of
   each criterion in the evidence folder, and the milestone tester checks it. Every other
   block gets the `tester`, with the implementer's report in its brief, including the
   environment it left up (services, ports, compose file), the files it touched and the
   exact test commands, so the tester starts nothing and searches for nothing. While a
   block is in test, the next block's implementer starts: a test is a wait, and a round
   that waited on every test ran 8 hours without finishing its plan. Per block it checks that block's criteria only, reusing the test environment earlier
   blocks left up. The cross-block checks (regression of earlier blocks, performance
   budgets, full suite) run once per milestone: a brief that says "milestone check" and
   lists the blocks. The plan names the milestones (an MVP, a release); without one, the
   last block of the plan is the milestone. Say "milestone closed" in that brief so the
   tester tears the environment down. A block brief never asks for the full suites or a
   render of earlier blocks: the tester's own rules already skip them, and a brief that
   asks overrides them (a round took 7 h for six blocks that way). A fix proven by its own
   red/green unit test gets a narrow re-check of that item only, not a new full test.
5. **Fix**: failures go back to an `implementer` as a brief quoting the evidence, then
   through test again, and through review under the rule in step 3. A block is closed when the reviewer approves, if it
   was reviewed, and the tester's verdict is pass.
6. **PR**: resume the `implementer` that built the block, with the tester's report in its
   brief. It proves the criteria on the last commit and opens the PR with the
   `pull-request` skill. You check that every criterion has evidence and pass on the link.
7. **Report** to the user after each block: what closed, what the tester found, the PR
   link, what is next. Merging is the user's call.

Keep your own context small: you decide with the user, the agents do the work. Ask each
agent for a short report (verdict, what fails, what is left) and read no file or diff an
agent already summarised.

Models: the session and the `reviewer` run on Opus. The `tester` runs on Sonnet (its
default), and on Opus only when the verdict is a visual or aesthetic judgment (a look, an
animation, a render's quality): pass `model: "opus"` and say why in the brief. Driving a
UI with Playwright is not a reason: Opus testers were 32% of a $218 round. You choose the
`implementer`'s model per block, starting from the plan's pick: Sonnet when the brief
settles every decision, Opus when the block carries the risks of step 3 or a judgment the
brief cannot settle. A block in doubt goes on Sonnet: Opus as the safe choice is what
puts UI and feature blocks on Opus. Sonnet does well on a detailed brief, so the precision belongs in the
plan and the brief; Opus implementers were 40% of all spend. A Sonnet block that fails
review or test twice on the same criterion goes to a fresh Opus implementer. Never launch any
agent on Fable: it bills usage credits. Name the model of each agent in the report.

Stalls: every brief gives long commands a hard `timeout 600`. An agent with no commit or
report for 30 minutes gets checked; if it is stuck, stop it and hand its pushed work to a
fresh agent. One implementer hung three hours on a render before anyone looked.

Resuming: every call of a resumed agent re-reads its whole context, so a block resumed
three to five times cost $17–28 against $1–5 for one resumed once or twice. Resume an
implementer at most twice per block (steps 3, 5 and 6 together). After that, brief a
fresh `implementer` with the branch, the criteria, the last tester or reviewer report
and the evidence to fix; it reads the diff, not the history.

Spend: `python3 scripts/usage_by_model.py <since UTC> ~/.claude/workspaces --price
--roles --session=<session id>` prices a session and its subagents per model, role and
agent, matching `/usage`'s "Total cost". At its 2026-11-16 calibration, 1% of the 5-hour
window was about $1.6. `tmp/usage/findings.md` holds the measurements.


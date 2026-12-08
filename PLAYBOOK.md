# Playbook: how a task runs, from idea to merged PR

How the author works with Claude Code every day, with the commands at each step. The
rules the agents follow are in `AGENTS.md` and the skills; this file is for the person at
the keyboard.

The one idea behind all of it: every message re-sends the whole conversation, so a
session's context is its cost. A session at 400k tokens pays three times what the same
work costs at 125k. Keep each session to one task and keep the orchestrating session
thin: it decides, the agents read and write the code.

## 1. Start: one task, one session

Open Claude Code in your home repo (this clone, or your own), not in a product repo: the
skills, agents and `REPOS.md` live here and reach every repo from here.

Name the task and its tracker link in the first message. A session that chains several
tasks carries all of them in every call; one that chained four cost more than half of a
5-hour window on its own.

## 2. Plan: `/planner`

`/planner <the requirement>`. It interviews you one question at a time, then writes a plan
of blocks, each with acceptance criteria you can check from outside (a request and its
response, a screen, a command's output). Read the plan and fix it now: a wrong decision
costs a question here and a rebuild later.

The approved plan lands in `tmp/plans/` and the tracker task points at it. From then on
the plan, not the conversation, is the source of truth: a fresh session can pick it up.

## 3. Build: the round

The session briefs one `implementer` per block, then the `reviewer` (only for auth,
money, data or security) and the `tester`, which proves every criterion from outside
with evidence. The implementer opens the PR with that evidence pasted in.

What keeps it cheap:

- **Sonnet implementers** when the plan settles every decision. Opus only for risky
  blocks. A precise plan is what makes Sonnet enough.
- **Short reports.** The session reads verdicts, not diffs.
- **Resume an agent at most twice.** A resumed agent re-reads its whole history on every
  call; after two rounds a fresh agent with the branch and the last report is cheaper.
- **At most two agents at once**, and heavy jobs (type checks, test suites, builds) one
  at a time: several sessions share the machine.

## 4. Run it unattended: `/goal`

Once the plan is approved, `/goal` lets the session work through it without you. It sets
a stop check: Claude keeps working until a separate evaluator confirms the goal is met.
One goal is active at a time, up to 500 characters; `/goal clear` drops it. It needs a
trusted workspace and hooks that are not restricted.

A good goal names four things, because the evaluator can only judge what is written:

1. **What finished means**, checkable: "every block in `tmp/plans/<plan>.md` closed with
   the tester's pass and its PR open", not "make it work".
2. **Autonomy**: "decide without asking; write each decision in the report".
3. **Spend limits**: "tests that cost nothing: no paid API calls, no generated video or
   audio".
4. **The machine**: "one heavy job at a time; stop what you started".

Example, before leaving for the night:

```
/goal Execute the whole plan in tmp/plans/billing-api-PROJ-123-outbox.md, every block,
not only the MVP. Done when each block has the tester's pass and its PR is open against
develop. Decide without asking and list the decisions in the final report. Tests must
not spend money. One heavy job at a time. I review tomorrow.
```

Read the report and the PRs in the morning. Merging stays yours.

## 5. Keep the context small while it runs

- **`/compact`** when a block closes inside a long task. The session says when.
- **`/clear`** when the task closes and the next one starts.
- **`/handoff`** when the context is large and the work is not done: it writes a file in
  `tmp/handoffs/` and gives you the line that starts the next session from it.
- `install.sh` also sets `CLAUDE_CODE_AUTO_COMPACT_WINDOW=200000`, so a session you forget
  about compacts at about 200k tokens instead of growing toward 1M.

## 6. Measure, weekly

```
python3 scripts/usage_by_model.py 2026-12-07T04:00:00 ~/.claude --price --roles
```

It prices your sessions since a UTC time, per model, role and agent. Look at three
numbers: the orchestrating session's share (about a third is healthy), Opus implementers
against Sonnet ones, and the most expensive single sessions. A session far above the rest
is almost always several tasks chained without `/clear`.

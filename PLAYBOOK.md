# Playbook: how a task runs, from idea to merged PR

How the author works with Claude Code every day, with the commands at each step. The
rules the agents follow are in `AGENTS.md` and the skills; this file is for the person at
the keyboard.

The one idea behind all of it: every message re-sends the whole conversation, so a
session's context is its cost. A session at 400k tokens pays three times what the same
work costs at 125k. Keep each session to one task and keep the orchestrating session
thin: it decides, the agents read and write the code.

The second idea: **you do not test, the AI proves.** Your job is to write acceptance
criteria clear enough that a machine can check them, before any code exists. The AI's
job is to show each one working (a request and its response, a screen, a command's
output) and paste that proof in the PR. A criterion without proof is not done, whatever
the code looks like; that is also how you review: criteria and evidence first, code only
if they hold.

## 1. Start: one task, one session

Open Claude Code in your home repo (this clone, or your own), not in a product repo: the
skills, agents and `REPOS.md` live here and reach every repo from here.

Name the task and its tracker link in the first message. A session that chains several
tasks carries all of them in every call; one that chained four cost more than half of a
5-hour window on its own.

## 2. Plan: `/planner`

`/planner <the requirement>`. It interviews you one question at a time, then writes a plan
of blocks, each with acceptance criteria you can check from outside. Read the plan and
fix it now: a wrong decision costs a question here and a rebuild later.

The criteria are the contract, so they go in the tracker task, not only in the plan.
Each one names an input and the observable result: "`POST /loans` without an amount
returns 422 with `amount` in the errors", not "validate the form". A vague criterion
lets a block pass without working. **Tests first**: the implementer writes the test that
encodes each criterion before the code that makes it pass, and the tester proves it again
from outside, on the running thing.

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

### What to say during the round

The session runs the round on its own once the plan is approved; these are the messages
that steer it. Any language works.

- **Blocks.** "Go block by block in plan order and report each one as it closes." Each
  report gives the verdict, what the tester found, the PR link and the next block. Two
  independent blocks may run at once; say "one at a time" when the machine is busy.
- **Tests per block, the full suite per milestone.** The tester checks only the block's
  own criteria. Regression, the full suite and performance run once at a milestone (an
  MVP, a release, or the last block). "Tell me when the milestone closes."
- **Test the real path.** "The end-to-end test is the one that counts": the tester
  drives the running app, the API or the CLI the way a user would, not the unit tests.
- **Evidence in the PR.** "Test the scenarios and put the evidence in the PR": every
  criterion gets a capture, a response or a command output pasted in the description.
- **Cut test time when it drags.** "Merge the blocks into bigger ones for a quick MVP",
  "minimal tests, only the main path", "skip edge cases for now". Say it explicitly: by
  default the tester is thorough.
- **Money.** "Tests must not spend money: no paid API calls, no generated media; clean up
  what you create." Paid tests wait for a day you plan them.
- **A rule the tester keeps missing** becomes a line in the project's
  `.claude/CLAUDE.md`, so every later block and tester starts with it: "write that as a
  rule".

### Reviewing PRs

"Review the open PRs in <repo>" runs `review-pr` on each. Ask it to **start from the
acceptance criteria**: a missing or unproven criterion means changes requested without
reading the code, which saves the most tokens. "Approve them yourself if every criterion
has evidence" delegates the approval; say so explicitly, or it waits for you.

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

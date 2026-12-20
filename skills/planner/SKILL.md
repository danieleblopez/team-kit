---
name: planner
description: Plan by interview. Use whenever work needs planning before code — a new requirement, a feature idea, a change with more than one way to build it.
---

# Planner

Turn the requirement into a plan the user has confirmed. Code and agents come after.

Work in plan mode: enter it (`EnterPlanMode`) before step 1 unless the session is already
in it. Its plan file is where the plan goes.

## 1. Orient

Find the project in `REPOS.md` and read its `.claude/CLAUDE.md`. Ask which tracker task
the work belongs to and read it from the tracker itself: its scope and acceptance criteria
outrank any local copy, which may be older.

Done when you can say which project this is, what is already decided there, and what the
tracker task asks for, or that there is none.

## 2. Interview

Close every branch where two builders would build different things.

Keep a **design tree**: each decision opens the decisions that hang off it. The
**frontier** is every open decision whose prerequisites are already settled. Ask only from
the frontier, so no question is made moot by an answer you have not heard yet. Each answer
moves the frontier: recompute it before the next question.

- One question per turn. Give the options with your pick first, marked as recommended,
  worded so that a plain "yes" accepts it.
- Facts are yours to find, decisions are the user's. When a question needs a fact from the
  code, the docs or the tracker, launch an Explore agent for it and keep asking the
  frontier questions that do not depend on it; only the ones downstream wait.
- Challenge an answer that is vague or contradicts an earlier one.
- When a decision passes the `adr` skill's test (hard to reverse, surprising, a real
  trade-off), ask for its reason and the options it beat right then, while they are fresh,
  and keep them in the user's own substance for the plan.

Spend the interview where a mistake costs most: the chance a decision gets redone times
what redoing it costs. Data schemas, public APIs and anything other repos call get every
question; copy, colours and layout get a default and a line in the plan.

Branches to cover: user and goal · in and out of scope · data · outside systems · limits
(deadline, stack, money, legal) · how we know it works.

Done when the frontier is empty: every branch answered or named as skipped, nothing
assumed in silence.

## 3. Play back

Restate the idea in your own words, not the user's: what it is, who it is for, what it
leaves out, what done looks like. Ask if that is the idea. A correction reopens its branch,
then a new playback.

Done when the user says the playback is right. "More or less" means ask what is off.

## 4. Write the plan

Write it to the plan file that plan mode names:

- **Idea**: the confirmed playback.
- **Out of scope**
- **Decisions**: each with its reason in one line. Mark the ones that need an ADR, with
  the reason and the rejected options as the user gave them.
- **Blocks**: tracer bullets. Each cuts through every layer it needs and leaves something
  that runs. Per block:
  - name and dependencies;
  - **tasks**: a checklist of what gets built, not how (`sessions` table, `POST
    /auth/login`), so progress can be ticked off;
  - **acceptance criteria**: what a tester can observe from outside the code (`POST
    /loans` without an amount returns 422).
  - **implementer model**: Sonnet when the tasks and decisions leave nothing to judge;
    Opus when the block carries auth, money, data or security risk, or a design choice
    the plan could not settle. One line of reason.
- **Open questions**: what is unanswered, and who can answer it.
- **Unattended block**: end every plan with one fenced `yaml` block, the plan's last, that
  mirrors the blocks. `unattended` reads it, and nothing runs if it does not validate. `model`
  is the block's implementer model; `risk` is true when the block touches auth, money, data or
  security. `base` is the integration branch, never `main`, `master` or `production`.

  ```yaml
  unattended:
    repo: /absolute/path/to/repo      # an existing git repo
    base: develop
    blocks:
      - id: login-endpoint            # kebab-case, unique
        title: Login endpoint
        depends_on: []                # ids of other blocks, no cycles
        model: opus                   # sonnet | opus
        risk: true
        criteria:                     # the block's acceptance criteria
          - POST /auth/login without a password returns 422
  ```

One block fits one implementer session. The first block tests the riskiest assumption.

Before you call it done, ask of each block: could two correct builds of it behave
differently? Would a developer need to ask a question before starting? A yes means a
decision is missing: settle it or put it in open questions.

Done when every block has acceptance criteria and a model, every interview decision is in the plan,
and you have told the user the plan file's full path.

## 5. Hand over

Ask for approval by leaving plan mode (`ExitPlanMode`). Building starts when the user
approves, and its first steps are, in order:

1. Copy the plan to `tmp/plans/<repo>-<task>-<slug>.md` in the home repo. A plan that has more
   than one file (scripts, backups, data) gets its own folder instead,
   `tmp/plans/<repo>-<task>-<slug>/`, holding `plan.md` and the rest; loose files make
   `tmp/plans/` impossible to navigate. A backup of production data goes there, locally,
   never on the server. The home repo's `tmp/plans/` (e.g.
   `billing-api-PROJ-123-event-outbox.md`) is the one place plans are kept. Plan mode can only write its own file, which lives outside the repos. `tmp/` is
   gitignored, so no product repo carries plan files.
2. Reference that path in the tracker task, in a comment that also summarises the blocks
   and their acceptance criteria. The team reads the tracker, not the local file.
3. Write the marked ADRs with the `adr` skill, from what the plan holds, without asking
   the user again.

Done when the plan is in `tmp/plans/`, the tracker task points at it, and every marked
ADR is written.

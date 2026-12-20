---
name: triage
description: Reconcile a project's production errors with the tasks on its board, decided with the user group by group.
disable-model-invocation: true
---

# Triage

Reconcile what production reports, from the sources the project's config declares, with
the tasks on the project's board, so both say the same thing. Invoked as
`/triage [window]`: the window is the argument (`/triage 3d`), else the config's default,
else 7 days.

Out of scope: choosing what to fix, writing the fix, opening PRs. The round ends when the
board is reconciled.

## The config

Each company has one config file beside this skill, `config/<company>.md`, with annexes
under `config/<company>/` when it is long. It holds every name, id, host and path this
skill needs. It is private and never exported. Product repos are not touched.

Pick it before step 1:

- One file in `config/`: use it.
- Several: ask which with `AskUserQuestion`, unless the user's request already named the
  company.
- None, or the named company has none: run the interview below for every item.

A config declares the items below. Board, Priorities, Task format and Default window are
**required**: one missing or "none", in a new config or an existing one, goes through the
interview before step 1. The other items may be "none".

- **Sources**: each issue source, with its annex in `sources/` (`sentry.md`), and per
  source its projects mapped to repos and key prefixes, legacy prefixes and legacy title
  forms included. Log sources go under Logs, not here.
- **Board** (required): the tracker, the board's coordinates (workspace, project,
  section), its custom fields with their option ids, the call that reads every task with
  its paging, the calls that create, update and close, and the tracker's write traps.
- **Priorities** (required): the values, from highest to lowest.
- **Incidents**: the incidents project and its rule.
- **Structural work**: the projects a structural task goes to.
- **Task format** (required): language, title, body template, and the markup the tracker
  accepts.
- **Deploy evidence**: per repo, what proves a commit runs in production, or "none".
- **Logs**: each log source with its annex in `sources/` (`cloudwatch.md`), its region,
  log groups, what to sweep in each, and any read-only server access (host, paths). Logs
  are read in step 2, never in step 1.
- **Default window** (required).
- **Repos**: where they live on this machine.

### The interview

1. Ask the user for every item of a new config, or, in an existing one, for each required
   item that is missing or "none".
2. Fill every id (workspace, project, section, field, enum option, source project) from a
   read-only lookup in the tracker or the source, never from memory or a guess. An id no
   lookup returns is asked of the user.
3. A source or log source with no annex in `sources/` gets one now, written as
   generically as the existing ones: no company, id or host in it.
4. Show the resulting config and **wait for the user's confirmation**. Write
   `config/<company>.md` (and any new annex) only after they confirm; a correction goes
   back to step 1 of the interview.

Steps 1–5 never start on an unconfirmed config, and the interview never runs inside them.

Done when one config is loaded, the user confirmed it if the interview ran, and every
required item has a value.

## Guardrails

- **Read-only everywhere except, after the user picks: the board, the incidents and
  structural projects the config names, and issue status in the sources.** The only other
  write is the config file in the interview, after the user confirms it. Logs are queried
  with reads only. A server the config declares is read with reads only (`ls`, `cat`,
  `zcat`, `grep`, `tail`; `sudo sh -c "…"` when a glob needs root): no writes, no
  restarts, nothing left in `/tmp` or the home. No HTTP against production hosts, no
  database access. Invoking this skill is the user's request for those reads.
- **Nothing is written before the user picks an option** (step 4). Closing a task is
  cheap to write and expensive to audit three months later.
- **An incident is not a board task.** Client impact (data lost, a company that stopped
  loading data, a screen down) goes to the config's incidents project: read that
  project's description for its severity scale and template, and offer it as an option
  in step 4. With no incidents project in the config, the incident is written nowhere: it
  goes at the top of the round's report for the user. Missing inflow is an incident even
  with zero errors.

## The match key

Every task title starts with its key in brackets, then a plain sentence in the task
language. Each source's annex says how its keys are written and expanded; the config
lists the legacy title forms, and all of them are parsed. A source that issues no ids
(logs) is matched by the `Signature:` line in the task notes.

Build the index `key → task` over **every** task in the board project, completed ones
included: a key that comes back after a close is a regression of the old task, not a new
one.

## Steps

### 1. Read the issue sources

For each issue source in the config, follow its annex for these reads:

a. **Dropped events first.** A source that drops events once its quota runs out makes
   "no new events" mean nothing for those days. Unintentional drops are a finding of
   their own, and the logs in step 2 become the only source for those days.
b. **Open and ignored issues**, with the annex's full sweep. A plain "unresolved" query
   misses issues, so the sweep ends with a safety net: every id the net finds that the
   main reads did not return must be placed as resolved or ignored; one that cannot be
   placed is a hole in the sweep and is chased before going on.
c. **Lifetime counts** for each issue you will act on: list queries count only their
   window.

Done when every id from (b) has a status and a lifetime count.

### 2. Read the logs

When the config declares logs, follow their annex. Two jobs:

- **Enrich**: for each issue you will act on, read the logs at the time of its last
  events (the app log around the exception, the web server for the request, the queue
  for a job). What you find goes into the task's "what happens".
- **Sweep**: errors the issue sources cannot see, over the window, as the config lists
  them per log group.

Done when each issue to act on has its log context or a note that the logs showed
nothing, and each sweep query has run with its result grouped by signature.

### 3. Read the board and build the diff

Read every task in the board project, completed ones included, paging until the end, with
the call the config gives.

Group before classifying: findings with the same culprit and error type are **one** task,
and a log signature that is the same failure as a source issue joins that issue's task.
Then each group falls in exactly one category:

1. **New**: open in a source or seen in the logs, no task → create
2. **Tracked**: open, with an open task → update the counter
3. **Regression**: open, but its task is completed → reopen or create citing the old one,
   and name the release that brought it back
4. **Closed and deployed**: task completed, fix in production, issue still unresolved in
   the source → resolve in the source
5. **Ignored but firing**: ignored with recent events → resolve, or back to unresolved
   with a task
6. **Resolved without a task**: check it was resolved by a fix and not by hand

Categories 4 and 5 are the ones that slip: nobody looks at them by habit.

**A closed task is not a deployed fix.** A task can close before its fix ships (the
config says when tasks close), and a release tag proves nothing unless the config says
production deploys from tags. Use only the deploy evidence the config gives for that
repo, reading the repo where the config says it lives. A repo with no evidence: report
"deploy not confirmed", and category 4 waits.

Done when every group has one category and, for category 4, its evidence or the "not
confirmed" note.

### 4. Decide with the user, group by group

First one summary line: `New: 3 · Regressions: 1 · Resolve in source: 2 · Counters: 9`.
Then `AskUserQuestion`, up to 4 groups per call, in this order: regressions, ignored that
fire, new, resolve in source, resolved without task, counters.

- Each question stands alone, because the dialog hides the chat: key, what happens to the
  user, lifetime events, last event, and the task or deploy evidence when it applies.
  `API-4F: the delivery proof fails when the photo is uploaded (312 events, last 2 h ago). What do we do?`
- `header` is the category (`New`, `Regression`, `Ignored`, `Resolve`, `Resolved`,
  `Counters`, `Incident`): the chip cuts at 12 characters.
- Your recommendation goes first with `(Recommended)` and a one-line reason.

| Category | Options |
|---|---|
| New | Create with each priority of the config (the proposal first) · Group with an existing task (name it) · File as incident · Skip this round |
| Regression | Reopen the old task · New task citing the old one · Skip |
| Closed and deployed | Resolve in the source · Leave open. Without deploy evidence, resolving is not offered: wait or investigate the deploy |
| Ignored but firing | Back to unresolved with a task · Resolve in the source · Leave ignored |
| Resolved without task | Accept the resolve · Reopen with a task · Find out who resolved it |
| Tracked | **One question for all**: update every counter · one by one · none |

Closing a board task enters as one more option of the category that triggers it
(`Close with evidence: <which>`).

Done when every group has a chosen option. Show the list of actions, one line each, and
apply without asking again.

### 5. Apply

Each action uses the tracker or source call the config or annex names.

- **Create**: one task even when it groups several keys; in the board project and section
  only, assigned to the user, and a reopened task is assigned to them too. Due date,
  priority and the event-count field are required (for a logs-only task, the count is
  the occurrences in the window). Option fields are written with the option id the config
  gives. The body follows the config's task format.
- **Update**: the counter, and the title when new keys of the same cause joined the group.
- **Close**: always with the reason and evidence in the notes: the PR and release of the
  fix, the commit plus deploy evidence, or "not in <source> for 90 days" / "not in the
  logs for 90 days".
- **Resolve in the source**: category 4, and anything just closed on the board with a
  deployed fix.
- **Incident**: create it in the incidents project following that project's description,
  and link it from the board task when there is one. With no incidents project in the
  config, write nothing: it heads the round's report.
- A structural problem (a refactor, an architecture change) is a **separate** task in the
  config's structural projects: one task added to all of them, never one per project.

Done when every chosen action is applied. Report in a few lines, incidents first: what
was created, updated, closed and resolved, with the task links, and anything left
waiting (deploy not confirmed, a hole in the sweep).

## Traps that already cost work

- **Comparing the integration branch to production events.** Get step 3's deploy
  evidence before saying "this is fixed": merged is not deployed.
- **A resolved issue that fired after its fix** was resolved again by hand: treat it as a
  regression.
- **Copying a fix from another endpoint** without checking that this endpoint's consumer
  tolerates the change.
- **Slow-query and out-of-memory issues rarely close**: no test captures "slow" without a
  real-volume dataset. They go to observation with the diagnosis and the first step
  written.
- **Ignored is a blind spot**: sources drop ignored issues from every filter people look
  at, which is why step 1 queries them explicitly.
- **Local or dev errors** are filed with the lowest priority and the environment in the
  title, so they do not compete with production.

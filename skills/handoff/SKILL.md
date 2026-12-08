---
name: handoff
description: Write a handoff so a new session picks up the work where this one stops. Use when the user asks for a handoff, to continue in a new session, or to close this one before the context runs out.
argument-hint: "What the next session is for"
---

# Handoff

A new session starts with nothing but this file and the repos. It should be able to take
the next step without asking the user what happened.

## 1. Gather the state

From the conversation and a look at the repos, not from memory:

- **Goal**: the task and its tracker link, in one or two lines. When the user passed an
  argument, it names what the next session is for: shape everything around that.
- **Where the work is**: per repo, the branch, its last commit, whether it is pushed, and
  each open PR with its link and state (waiting for approval, changes asked, merged).
  Run `git status` and `gh pr view` to check.
- **Running or left behind**: agents still running, stacks still up, worktrees, test data,
  volumes and images waiting for cleanup.
- **Decisions not written anywhere else**, each with its one-line reason.
- **Next step**: the first concrete action, then the rest in order.
- **Waiting on**: what only the user or someone else can do, and who.

Done when every item is either filled in or marked as none.

## 2. Write it

`tmp/handoffs/YYYY-MM-DD-<task>.md` in the home repo, in English, with those
sections in that order and a **Load first** line: the skills and files the next session
reads before acting (the plan file, the project's `.claude/CLAUDE.md`, `pull-request`
when a PR is next).

Point at what already exists instead of copying it: the plan file, ADRs, PR descriptions,
commits, tester evidence in `tmp/test-reports/`. The handoff holds only what lives nowhere
but in this conversation.

Secrets, keys, passwords and personal data stay out: name where they are kept instead.

Done when someone reading only the file could say what to do first and why.

## 3. Hand it over

Give the user the path and the opening message for the new session, ready to paste:

```
Read <home repo absolute path>/tmp/handoffs/<file>.md and continue from its next step.
```

Done when the user has both.

---
name: enforce-lesson
description: Turn a review finding that recurs in a repo into a deterministic check in that repo (type, lint rule, architecture check or test), so no agent has to remember it. Use when the reviewer marks a finding "recurring", or when the user says a mistake keeps coming back.
---

# Enforce a lesson

Agents copy what they see in the code and treat prompt lines as optional. A check that
fails the build is read every time; a line in a CLAUDE.md is not. This skill moves a
recurring mistake from the second to the first.

## 1. Read the pattern

Read the finding and its earlier occurrences in `docs/findings/<owner>-<repo>.md` of the
home repo (format in `docs/findings/README.md`), then the target repo's own
`.claude/CLAUDE.md`. Open the cited `file:line` of each occurrence.

Done when you can state the bad pattern in one sentence and show two real occurrences of it.

## 2. Pick the layer

Take the first layer in this list that can make the bad pattern fail:

1. The type system (a stricter type or compiler option).
2. A rule the repo's linter already ships: turn it on (ESLint `no-restricted-imports`, ruff `S` rules).
3. A rule from a maintained rule set the repo can add.
4. A custom lint rule.
5. A dependency or architecture check: forbidden imports between folders (dependency-cruiser, import-linter).
6. A test that scans or exercises the code.

A layer that cannot express the pattern is skipped; write one line in the PR on why.
A layer that expresses it only by guessing (regex on prose, for example) is skipped too:
a check with false positives gets disabled.

Done when the chosen layer is named, with the reason each earlier layer was skipped.

## 3. Write the check

Branch from the repo's integration branch. Add the check to the repo's existing lint,
type or test command so CI and the agent's local run both execute it.

The error message says what to do instead, not only what is banned: agents read it.
Example: "Do not import `src/main/` from the renderer. Expose the call through
`src/preload/` and use `window.api`."

Scope the rule to the code that must obey it (only the folder that consumes), and match
what it forbids by its full path, so a folder with a similar name elsewhere is not caught.

Done when the repo's normal check command runs the new check.

## 4. Prove it

Write a bad example and a corrected one. Run the check on both and keep both outputs: the
bad one fails with your message, the good one passes. Keep the bad example as a fixture
or test in the repo when the layer allows it, so the rule is tested too; exclude that
fixture from the repo's own lint run, or the repo's check fails on it.

Done when both outputs are captured.

## 5. Handle existing hits

Run the check over the whole repo with its normal command, and count the hits per file.

- Few hits and each fix is mechanical: fix them in the same PR.
- Otherwise: set the rule to warn, list the hits with counts per file in the PR, and add
  a cleanup item to the repo's task list. Flip the rule to error when the cleanup lands.

Done when the repo's check command is green, with the hit count stated in the PR.

## 6. Remove the prompt line

Find the line in the repo's `.claude/CLAUDE.md` (or AGENTS.md) that states the same rule
and delete it. A rule living in two places drifts and inflates its weight. When no line
exists, say so in the PR.

Done when the rule appears only in the check.

## 7. Open the PR

Open it against the integration branch with the `pull-request` skill. The body states:
the pattern, the occurrences, the layer chosen and why earlier layers were skipped, both
proof outputs, the existing hits, and the prompt line removed.

Then mark the finding in the home repo's log: append `enforced: <PR link>` to its line,
and to every earlier line with the same slug.

Done when the PR is open and the log lines carry the link.

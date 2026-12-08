---
name: writing-for-agents
description: Write or edit a document an agent reads. Use for a skill, an agent definition, an AGENTS.md or CLAUDE.md at any level, or a doc an agent is pointed at.
---

# Writing for agents

An agent reads the document on every run and does what it says. The goal is the same
process every run: it takes the same steps, stops at the same point, and reaches for the
same material at the same moment.

## 1. Pick the home

Each place costs differently, so put each piece where its cost is paid least often:

- **`AGENTS.md` / a repo's `.claude/CLAUDE.md`**: loaded every turn. Only what every task
  in that repo needs: rules, where things are, and a pointer to the rest.
- **A module's `CLAUDE.md`**: loaded when work happens in that folder. What only that
  module needs.
- **A skill**: its description is loaded every turn, its body only when it fires. A
  procedure or a body of rules needed for one kind of task.
- **An agent** (`agents/<name>.md`): a role run in its own context. Its body is the
  agent's whole briefing besides the prompt it gets.
- **A doc behind a pointer** (`docs/…`, a sibling file of a skill): loaded only when a
  line elsewhere sends the agent there. Reference that some cases need and others do not.

Done when every piece has one home, and each always-loaded line is needed by every task
that loads it.

## 2. Write the pointer

A skill's description, an agent's description, and a line that names a doc are pointers:
their wording decides whether the agent reaches the material. Start with what the
material does, then list the cases that should trigger it, one per distinct case.

- Skill the agent may fire on its own: a description with the trigger cases.
- Skill only the user runs: `disable-model-invocation: true` and a one-line description
  for the human. It costs nothing per turn, and the user has to remember it exists.
- A must-have doc behind a weak pointer gets missed: sharpen the pointer before inlining
  the doc.

Done when you can name, for each trigger case, the words a user or another skill would use
that match it.

## 3. Write the body

- **Steps** in order, each ending in a **Done when** the agent can check: "every
  criterion has a capture", not "understanding reached". A vague end invites stopping early.
- **Reference** grouped by topic: a concept's rule, reason and exceptions under one heading.
- **Say what to do.** "Write one-line comments" works; "don't write long comments" puts
  long comments in the agent's head. A hard prohibition stays only when it is a guardrail
  (never merge to `main`), and then sits beside the thing to do instead.
- **Keep the reason** for a rule that looks arbitrary, in one line: the agent applies it
  better at the edges.
- Plain English, short sentences, concrete examples (`POST /loans` without an amount
  returns 422).

Done when an agent with only this document and the repo could do the task without
asking what you meant.

## 4. Prune

Read every sentence and delete the ones that fail one of these tests:

- **Does it change behaviour?** An instruction the model already follows by default
  ("be careful", "write clean code") costs tokens and says nothing.
- **Is it said once?** One meaning, one place. A second copy goes stale and inflates
  the rule's weight.
- **Can the agent look it up?** `package.json` scripts, config, `--help`, the folder
  tree: point at them, do not copy them. Write what no file says: the convention, the
  reason, the gotcha.
- **Is it still true?** A line about code that changed is worse than no line.
- **Is it filler?** Intros, summaries of the section above, "it's important to note",
  hedges, praise of the reader.

Delete whole sentences; trimming words out of a sentence that fails a test leaves it
still failing.

Done when every remaining sentence passes all five tests.

## Mechanics

- Skill: `skills/<name>/SKILL.md` in this repo, frontmatter `name` and `description`
  (plus `disable-model-invocation` when the user runs it by hand). Supporting files sit
  beside it and are named from the body.
- Agent: `agents/<name>.md`, frontmatter `name`, `description` and optionally `model`
  and `tools`. Its description is what the orchestrator reads to decide the brief.
- A skill in an account slot (`~/.claude/workspaces/<slot>/skills/`) with the same name
  as one here wins over it. Keep one copy, here.
- English, as everything else in this repo.

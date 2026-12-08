---
name: adr
description: Record an architecture decision as an ADR. Use when a decision is hard to reverse, would surprise someone arriving later, or came out of a real trade-off, and when asked to write, number, review or supersede an ADR.
---

# ADR

An ADR records one decision and the reason for it, so nobody has to rediscover the reason
by undoing the decision.

## When one is due

Write one when at least one holds:

- **Hard to reverse**: a data schema, a public API contract, an auth model, a vendor.
- **Surprising**: it departs from what the stack, the team or an earlier document does.
- **A real trade-off**: a reasonable person would have chosen the other option.

A value that changes with one edit (a timeout, a size limit, a hashing parameter) is a note
in the architecture document.

## 1. Get the reason from who decided

The reason is the part of an ADR that cannot be derived from the code. Ask the person who
made the decision why, and what they rejected. One question per turn. Write their reason,
in substance as they gave it; a plausible reason you inferred goes in as a question to
them, never as the record.

Done when you can state the decision, its reason and each rejected option in one sentence
apiece, and the decider has confirmed them.

## 2. Write it

`docs/adr/NNNN-<decision-in-kebab-case>.md`, numbered from `0001` in the order accepted.
The title is the decision as a statement ("Staff log in with the app's own accounts"),
not a topic ("Authentication").

```markdown
# NNNN. <The decision, as a statement>

Status: accepted, YYYY-MM-DD · <tracker task, when there is one>

## Context

What forced a choice: the problem, the constraints, the facts at the time. No opinion yet.

## Decision

What we do, in the active voice, in one short paragraph.

## Alternatives

Each option that lost, and the reason it lost.

## Consequences

What this makes easier, what it makes harder, and what must now stay true. Name the work
it creates.
```

One decision per file. One page at most.

Add a line for it to `docs/adr/README.md`: number, title, status.

Done when someone who was not in the conversation could explain the decision and why the
main alternative lost.

## 3. Change a decision

An accepted ADR is a record: its text stays. A decision that changes gets a new ADR, and
the old one's status line becomes `superseded by NNNN`. Fix a typo or a broken link in
place; anything else is a new ADR.

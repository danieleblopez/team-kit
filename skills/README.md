# Skills

The skills shared by every repo this home repo reaches. They are written here, for how
this work is actually done. The writing rules in `sharing` draw on `unslop` from
`cursor/plugins` (`pstack/skills/unslop`, commit `bf0c7cd`, MIT).

Claude Code only discovers project skills at `.claude/skills/`, and Antigravity at
`.agents/skills/`, so both paths are symlinks to this folder. Every session started in the
home repo loads them, whichever account it runs under; a session started in another repo
does not.

| Skill | For | Invocation |
|---|---|---|
| `planner` | Turn a requirement into a plan both of us understand, by interview | automatic or `/planner` |
| `adr` | Record an architecture decision: when one is due, the reason from who decided, the format | automatic or `/adr` |
| `sharing` | A document to share (architecture, proposal, report, guide) as a PDF with Mermaid diagrams, written without AI tells | automatic or `/sharing` |
| `review-pr` | Review someone else's PR for the user's approval: task, proof, code, verdict and a draft | automatic or `/review-pr` |
| `pull-request` | When a PR may be opened and how it is written: proof of every acceptance criterion first, then the developer's approval | automatic or `/pull-request` |
| `run-report` | One page of everything an unattended run did: each merged PR's change outline, criteria, undo command, and what needs the user | automatic or `/run-report` |
| `handoff` | Close a session in a file the next one starts from: state, decisions, next step, what waits on whom | automatic or `/handoff` |
| `triage` | Reconcile a project's production errors (the sources its config declares) with the tasks on its board, decided with the user group by group; per-company config in `triage/config/` | `/triage` only |
| `adopt-team-kit` | Review a developer's environment and install the team-kit: what fits as is, what to adapt, what is unsafe to copy | automatic or `/adopt-team-kit` |
| `enforce-lesson` | Turn a finding that recurs in a repo into a deterministic check there (type, lint, architecture rule, test), with proof and the prompt line removed | automatic or `/enforce-lesson` |
| `writing-for-agents` | Write a skill, an agent, an AGENTS.md or CLAUDE.md, or a doc an agent reads: where it goes, its pointer, its body, pruning | automatic or `/writing-for-agents` |

A skill with `disable-model-invocation: true` in its frontmatter runs only when called by
name. Without it, the model also loads it when the description matches.

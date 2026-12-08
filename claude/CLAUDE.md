# Working rules: context and cost

Every call re-reads the whole conversation, so the size of the context is the cost.

- One task per session. When a task closes and the next one starts, say so in one line:
  `/clear` or a new session. When a block closes inside a long task, say `/compact` in the
  report. You cannot run either yourself; the user does.
- Before ending a long session, offer `/handoff` so the next one starts from a file
  instead of the history.
- Read files by the range you need, not whole. Never paste long logs or diffs into the
  conversation: grep or tail them.
- A wide search or a read across many files goes to a subagent (Explore). Keep its
  conclusion, not the files.
- Answer in two to four lines unless asked for detail. Ask each subagent for a short
  report: verdict, what fails, what is left.
- Subagent models: Sonnet for an implementer whose brief settles every decision; Opus only
  for auth, money, data or security, or a judgment the brief cannot settle.
- Resume an agent at most twice; after that, brief a fresh one. A resumed agent re-reads
  its whole history on every call.
- Never run two heavy jobs (type checks, test suites, builds, installs) at once.

# Lessons

Every rule in `AGENTS.md`, the skills and the agents came from something that went wrong.
These are the incidents behind them, without the project names. Read them to know why a
rule exists before you relax it.

## Cost and context

- **A session chained four tasks and up to six agents ran at once**: two sessions hit the
  5-hour limit in one night. → One tracker task per session, `/clear` between tasks, at
  most two agents at once.
- **A week's spend split**: implementers 46% (Opus 40%), orchestrating sessions 32%,
  testers 12%, reviewers 7%. Implementers resumed 3–5 times cost $17–28 per block against
  $1–5 for one resumed once or twice. → Opus implementers only for auth, money, data or
  security; resume at most twice, then brief a fresh agent; `/compact` after each block.
- **96% of a week's implementer spend went to Opus** because blocks in doubt got Opus as
  "the safe choice". → A block in doubt goes on Sonnet; a plan is done only when every
  block names its model.
- **An implementer spent most of 62 minutes running the full test suites**, then the
  tester ran them again. → The implementer runs only the tests its change touches; the
  full suite is the tester's.
- **Review, fix and re-review loops took 1–2 hours each.** → One review per block; a
  second pass only when the fixes change the design or touch money or security.
- **A security-heavy block built on the cheaper model, with a top-model reviewer**, cost
  about a third of its top-model siblings and still closed after two review rounds. → The
  risk is covered by the reviewer; the implementer's model follows the brief's precision,
  not the block's risk alone.

## Testing and proof

- **Testers swept generic edge cases on every criterion** and re-ran passed criteria on
  every re-test, and testing felt slow. → Edge cases only where a user can hit them
  (wider for auth, money, data deletion, security); a re-test checks only what failed and
  what the fix touched.
- **A tool passed its tests with tiny inputs** but real 300 KB files could not go through
  the client that actually calls it. → Test a tool the way its real client uses it, with
  real-sized inputs.
- **Two PRs in two repos each mocked the other side** and disagreed on a parameter's type
  (`"8s"` against `8`): every real call would have failed. → A change to a call between
  two repos carries a contract test against a copy of the callee's real schema, and the
  tester makes one call against the real callee.
- **A bug reached a paid test because the mock was looser than the real API.** → Mocks
  validate like the API: same schema, limits and error codes.
- **No ticket could be closed at the end of a sprint**: the rule asked for proof in a dev
  environment that did not have the sprint deployed. → Proof counts in dev or in a local
  run of the sprint branch; unit tests count only when the criterion itself is a test.
- **Every review round on a sandbox's security blocks found real holes** (path escapes
  through symlinks, a verdict read from the wrong message, a FIFO that hung the host). →
  Security blocks keep their review rounds until a round comes back clean; do not cut them
  to save spend.

## Money

- **A "free" probe generated a real paid image**: the provider accepted a body expected
  to be rejected. → Prefer estimate endpoints; never assume a malformed request is free.
- **An agent refused to spend because the yes was relayed by the orchestrator.** → Paid
  calls run with the person's yes in the conversation itself.

## Git and PRs

- **Merging with `--delete-branch` deleted the base of a stacked PR**, and GitHub closed
  it. → Retarget every PR based on a branch before deleting it; merge a stack one PR at a
  time, checking each base.
- **Deleting merged branches also deleted the source of an open MR to `main`.** → Before
  deleting remote branches, keep every source branch of an open PR or MR.
- **Two PRs were merged while their checks list was empty**: CI started late, then failed,
  and the integration branch went red. → An empty checks list is not green: wait for the
  runs to exist and pass.
- **Direct pushes reached `main`.** → A GitHub ruleset blocks direct push, force push and
  deletion of `main`.
- **PRs and commits came out in the wrong language** because the brief followed a default,
  or the agent copied earlier PRs. → The commit language comes from the repo's own
  CLAUDE.md; PR text is English everywhere unless the repo says otherwise; every brief
  states it.
- **Evidence screenshots were pushed to throwaway branches** in product repos. → Evidence
  images go to the tracker task or the MR's uploads, never to a branch.

## Agents running unattended

- **A sandboxed agent's output was read on the host as if it were trusted**: a branch could
  move after review, a session could change the CI workflow that judges it, and file lists
  broke on odd names. → Treat everything a sandboxed agent writes as hostile input: pin the
  commit the reviewer and tester passed and merge only that, refuse changes to CI
  workflows, read git file lists with `-z`, open files without following links or blocking.

## Lint and code quality

- **A strict rule set was switched on at error across three repos** and the scope changed
  twice mid-run (warn, then fix, then measure only) once the counts came in: from 160 errors
  in one repo to over 17,000 in another. → Measure the lint debt per repo first; the count
  decides between error with a fix plan and warn with a ratchet.

## The machine and the workspace

- **The machine froze at load 49 on 16 cores**: two builds, an extra server and another
  session at once. Later four agents bringing up full stacks froze WSL. → One heavy job at
  a time; at most two agents and only one heavy.
- **A tester killed processes by name pattern** and took down the person's own apps. →
  Stop only what you started, by the PID recorded at launch.
- **The person could not see work an agent did in a worktree**, and another time an
  agent broke the app mid-change during a live test. → Work in the repo's own folder; a
  worktree only for live tests or two agents on one repo.
- **Asked for "the demo repo", a session found an obsolete one** and rebuilt a day of
  existing work there. → Read `REPOS.md` first; search collaborator repos too, and the
  most recently pushed match wins.
- **A deny rule never matched** because of the legacy `:*` suffix. → Permission patterns
  use `*` wildcards only.
- **A production cleanup left its plan, script and backup as loose files**, and first
  tried to keep the backup in the production database. → A multi-file plan gets its own
  folder in `tmp/plans/`; a production backup is pulled there, never kept on the server.
- **A public tunnel exposed another session's page** because the local port was already
  taken. → Check the port is free and that the server returns the expected file before
  opening a tunnel to it.
- **An agent printed a user's config file to learn its format** and leaked an API token
  from another entry into the transcript. → Read a config's structure (keys, paths) with
  values masked; a secret that was printed gets reported for rotation.
- **A multi-block round crawled** because every per-block test brief asked for the full
  suites and a render, two or three times per block, on a loaded shared machine. → A block's
  tester runs only what the block touched; full suites and regression run once per
  milestone. A fix with its own red/green test gets a narrow re-check.
- **An agent hung for hours on a long command** and nobody looked. → Hard timeouts on long
  commands in every brief; an agent silent for 30 minutes gets checked and replaced.
- **Asked to clean its own temp files, an agent deleted other sessions' too.** → Agents
  delete only exact paths they created; shared space goes to the user as an inventory.
- **A round spent a third of its budget on testers running the top model** because "has a
  UI to drive" covered almost every block, and each tester rediscovered the environment the
  implementer had just built. → Top-model testers only for visual or aesthetic verdicts;
  low-risk blocks carry the implementer's own evidence to the milestone test; the tester
  brief hands over the running environment, touched files and test commands; the next
  block is built while the last one is tested; agents keep context small (ranged reads,
  trimmed output), since every call re-reads all of it.
- **An agent linked a worktree's dependencies from an older checkout** and ran its checks on
  them. → A new worktree gets its own frozen install, never linked `node_modules`.
- **Deny rules that looked complete did not hold**: `Read(**/.env)` covers only the folder the
  session starts in, and `git push*--force` misses `git -C <repo> push --force` and
  `git push origin +main`. → Anchor the path at the root (`Read(//**/.env)`), parse the command
  in a hook, and try every deny rule with a fake target. A script can still read the file: only
  a sandbox closes that.
- **An unattended agent waited on a permission prompt** that shows even with permissions bypassed
  (an `rm` on a variable that could be empty), and looked hung. → A `PreToolUse` hook refuses the
  command so the agent rewrites it, and a `PermissionRequest` hook denies any prompt raised by a
  subagent, with the reason. Neither allows anything.
- **A check on an AI's answer stopped the whole job** over one detail out of bounds, and the bound had
  never been told to the AI. → Repair or drop the detail and go on; stop only when going on costs
  money or does harm; every rule that is checked is also in the instruction.
- **A type check on the full checkout hid a broken image**: one service's test imported a file of the
  other, which its image does not contain. → Build the images before a release, and forbid imports
  between services with a lint rule.
- **Several agents running suites and builds at once took the machine down.** → Two agents at most,
  one heavy job at a time, and a memory floor checked before each one starts.

---
name: review-pr
description: Review someone else's PR for the user's approval. Use when the user names a PR to review, or a PR requests the user as a reviewer.
---

# Review a PR

Assumes GitHub with `gh` authenticated, Jira or Asana as the tracker, and the branch
flow in `AGENTS.md`. Another forge or tracker: swap the commands, keep the steps.

Only a PR that requests the user as a reviewer gets a review (`gh search prs
--review-requested=@me --state open`). One that does not, already approved by them
included, is left alone unless the user names it.

The user approves PRs. Your job is to give them a verdict they can trust without reading
the diff: does it do what its task asks, is the proof real, is anything broken. You draft;
the user decides what reaches GitHub.

## 1. Read what was asked

- The PR: `gh pr view <n> -R <owner/repo> --json title,body,author,baseRefName,headRefName,headRefOid,files,statusCheckRollup,reviewDecision`.
- The task it links (Jira, Asana): read it from the tracker. Its acceptance criteria are the
  standard; the PR description is the claim.
- The project's `.claude/CLAUDE.md` and any ADR the change touches.

Done when you can state, in one line each, what the task asks and what the PR claims to do.

## 2. Check the proof

Against the `pull-request` skill: every acceptance criterion has evidence (a command and
its real output, or a screenshot) taken on the PR's head commit; "Not proven" is honest;
the checks are green. List each criterion as proven, proven weakly, or missing.

Done when every criterion of the task has one of those three labels.

## 3. Review the code

Launch the `reviewer` agent on the PR's diff (`git diff <base>...<head>` after
`gh pr checkout <n>` in the repo's own folder, or a worktree if another agent is using it),
with the task's criteria, the project's conventions and the decisions that bear on it.
Launch the `tester` too when the PR changes behaviour a user or another system meets and
its proof is missing or weak.

Done when the reviewer has reported, and the tester when you launched one.

## 4. Give the verdict

To the user, in Spanish, short:

- **Verdict**: approve, or request changes. A PR that does not prove every acceptance
  criterion of its task (step 2: any "missing") is never approved, however good the code:
  request changes and ask for the proof of each missing criterion.
- **Must fix**: each with `file:line`, what breaks, and the fix.
- **Proof**: the criteria that are missing or weak.
- **Worth a comment**: what should not block.

Then act on the verdict, with the review written in the PR's language:

- **Approve**: post it (`gh pr review <n> --approve --body-file <file>`) only when the
  user's instructions delegate approval to you ("approve them yourself if every criterion
  has evidence"); otherwise show the user the verdict and the draft, and post it when they
  say so. Merge it only
  when the user's instructions delegate merging to you; otherwise give the user the link
  and stop. A delegated merge follows the repo's merge flow (e.g. its own review command's
  CHANGELOG step and merge method) and goes only into the PR's integration branch (often `develop`), never the
  deployed branch or `main`. Before `--delete-branch`, retarget every open PR based on that branch to the
  merged PR's base (`gh pr edit <m> --base <base>`): GitHub closes a PR whose base
  branch is deleted.
- **Request changes**: show the user the verdict and the draft, and post it
  (`--request-changes`) only when they say so.

Once the review is on GitHub, close the loop on every task the PR covers, without asking,
whether or not the merge was delegated: the comment and the state change are part of
the review the user asked for. Ask only when the verdict or the target state is unclear:

- Comment on the task, as the user, in the tracker's language: the verdict, the PRs, and
  for changes requested the must-fix list in a line each (the PR review has the detail).
  Open it with an @mention of the developer so they are notified: in Jira, an ADF body
  (`contentFormat: adf`) whose first node is `{"type":"mention","attrs":{"id":"<accountId>","text":"@Name"}}`;
  use the ticket assignee's accountId, or the PR author's when nobody is assigned.
- Move the task to match:

  - Jira, approved: to **QA**; changes requested: to **Changes Requested**. List the
    issue's transitions if a name differs.
  - Asana: it has no review states; the comment is enough.

Done when an approved PR is merged (or, without a delegated merge, the user has its link), or the user has the request-changes draft, and the
task carries the comment and the state that match the verdict.

---
name: run-report
description: One report of everything an unattended run did, so the user reviews a night's work in one read instead of PR by PR. Use at the end of an unattended run, or when the user asks what was done while they were away.
---

# Run report

An unattended run merges its own PRs into the integration branch (see `pull-request`,
"Unattended runs"). The user then judges the whole run from one page: what was asked, what
got done, how each change is shaped, what is not proven, and how to undo any of it. They
open a PR only when the page sends them there.

## 1. Collect

From the run's plan or brief: the goal, the blocks and their acceptance criteria, and the
UTC time the run started. Then, for every repo the run touched, the PRs it opened since
that time, merged or not (`gh pr list --state all --search "created:>=<start>"`, filtered
to the run's branches). For each one, take from the PR itself: why, the change outline,
the criteria with their evidence, "Not proven", the CI result and the merge commit.

Add what did not become a PR: blocks stopped or failed, with the reason and the last
evidence; and the run's spend, when the session can measure it.

Done when every block of the plan is accounted for: merged, open, or stopped with a reason.

## 2. Write

Build the page with the `sharing` template (`skills/sharing/template.html`), in the
user's language, as HTML (a PDF only if asked). Order:

1. **Masthead and brief**: the run's goal; what is done; what needs the user (a decision, a
   failed block, a risk).
2. **Numbers** (`.kpis`): PRs merged, blocks stopped, criteria not proven, spend.
3. **Needs you**: each item with what is asked and the link. Empty when nothing is.
4. **One section per merged PR**, in the order a reader understands them (dependencies
   first): one-line why, the change outline as it is in the PR, each criterion with its
   verdict in one line, "Not proven", and the undo command
   (`git revert -m 1 <merge sha>` on the integration branch), then the PR link.
5. **Stopped blocks**: what was tried, the evidence of the failure, what the next run needs.

Do not restate what the outline shows. A reader who stops after "Needs you" must know
whether the run can stand as it is.

Done when every merged PR has its outline and undo command, and every stopped block its
reason.

## 3. Deliver

Save it to `<home-repo>/tmp/docs/run-<YYYY-MM-DD>/index.html`, build it with the
`sharing` build script, and give the user the absolute path and one line on what needs
them first.

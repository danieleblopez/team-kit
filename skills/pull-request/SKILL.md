---
name: pull-request
description: When a PR may be opened and how it is written. Proof comes first. Use before every `gh pr create` and when editing an existing PR's description.
---

# Pull request

Assumes GitHub with `gh` (GitLab notes inline) and Jira or Asana for evidence
attachments. Another forge or tracker: swap the commands, keep the steps.

A PR asks the developer for approval. They decide from the description alone, without
opening the diff or re-running anything. So the proof is pasted in the PR, and it exists
before the PR does.

## 1. Prove it

When a tester ran, start from its folder, `tmp/evidence/<repo>-<branch>/` in the home
repo: `pr-evidence.md` is already written as the "Acceptance criteria" section and the
screenshots sit beside it. Check its first line names the branch's last commit, and that
no criterion run on an older sha had its code touched since; re-run those, or ask for a
new tester run. Then fill only what it lacks.

Otherwise, run the work on the branch's last commit and watch every acceptance criterion pass: the
real request against the running service, the real page in a browser, the real command.
Capture each one as you go: the command and its actual output.

The criteria come from the plan's block or the tracker task. Work that has none gets them
written first: what someone outside the code would check.

Run the project's own checks too (tests, lint, types) and capture the result.

A criterion you could not observe stops the PR. Tell the user which one and why.

Done when every criterion has a capture taken on the commit the PR will point at, or on an
earlier commit when nothing since touched that criterion's code.

## 2. Write it

Title and description in English, always, even when the repo's commits or earlier PRs are
in Spanish: a commit-language rule does not cover PRs, and earlier PRs are not a rule. Only
an explicit PR-language line in the project's `CLAUDE.md` changes it. The title is a Conventional Commit (`fix(sftp): name the host, port and
cause when the connection fails`).

Sections, in this order:

1. **Why**: what was wrong or missing, and for whom. Link the origin (Sentry issue, Asana
   task, Jira ticket). The cause in one or two sentences.
2. **What changed**: the change outline, built as `change-outline.md` (beside this file)
   says: the smallest set of views (data and contracts, types, behaviour, files, UI,
   flow) that shows the change's shape, as `diff` blocks where a shape existed. Then, as
   1–3 bullets, what a reader must not miss: what stays the same that they might assume
   changed (retries, other consumers), migrations or compatibility constraints, deliberate
   omissions, and noise in the diff (formatter, renames).
3. **Acceptance criteria**: each criterion, with its evidence directly beneath it. From a
   tester's `pr-evidence.md`, paste it as is.
4. **Not proven**: what you did not test and why. Write "Nothing" when that is true.
5. **After merge**: what still has to be checked before the task is closed (the deploy of
   `main` succeeded, the issue stopped recurring).

End with the link to the tracker task. A PR that is a cherry-pick, or carries part of the
integration branch, says so and says why.

### Evidence

A code block with the command and its real output, cut down to the lines that decide the
question. A sentence saying it worked is not evidence.

Use what fits the change:

- **A test red without the fix and green with it.** The red run shows the test catches the
  bug; the same output production showed is best.
- **New behaviour**: the response or output it now produces.
- **A deploy to dev or staging**: the link to the run, and `git log -1` on the server
  showing the commit.
- **Production before the change**: the log, query or file that shows the state today.
- **Timings**, when the proof measures something.
- **Images**, when a criterion is something a person sees (see below).

### Images

A change a user sees gets a screenshot under its criterion: a screen, a component, a
layout, a chart, an email, a PDF, an error message on a page. Before and after side by
side when the change alters something that already existed. A change with nothing on
screen (an API, a job, config, headers) goes without one.

1. Capture it on the branch's last commit with a headless browser (Playwright when the
   project has it), at the viewport the users have. Crop to the part the criterion is
   about.
2. Use dev or seeded data. A real customer's name, document or address stays out of the
   image: the PR outlives the task and more people read it.
3. Attach the images without creating any branch in the product repo (the user removed
   the `pr-assets` branches on 2026-12-06):
   - **GitLab**: upload each file with the project uploads API
     (`POST /api/v4/projects/:id/uploads`) and paste the Markdown it returns. GitLab
     renders it inline in the MR.
   - **GitHub**: attach the files to the tracker task (Jira attachment or Asana
     attachment), and under each criterion in the PR body name the file and the task
     (`Screenshot: after.png, attached to CAS-123`).
4. Under each image or file name, one sentence saying what to look at.

Done when every visual criterion has its image: inline in a GitLab MR, or attached to the task and named in a GitHub PR.

## 3. Hand it over

Every PR waits for the developer's approval. Opening it ends your part: you do not approve
it and you do not merge it. Give the user the link and one line on what to look at first.

When the developer asks for changes, push new commits, repeat step 1 on the new last
commit, and replace the evidence that changed.

### Unattended runs

When the brief or the user says the run is unattended (overnight, while they are away),
you merge your own PR instead of waiting, because the user reviews the whole run at the end
with the `run-report` skill:

- Only into the repo's integration branch, never into `main` or the deployed branch.
- Only when every criterion has its evidence in the PR and every CI check reads `pass`
  (wait with `gh pr checks <n> --watch`; an empty or pending list is not green).
- Merge with a merge commit, so the report can give one revert command per PR.
- A PR that cannot get there (a criterion not proven, CI red after one fix) stays open and
  goes in the report as stopped, with its reason.

## Signature

No tool footer and no `Co-Authored-By`.

## Merging a stack

When asked to merge stacked PRs (each one's base is the previous one's branch), merge them
one at a time: before each `gh pr merge`, check that its base is the target branch and stop
if it is not; retarget the next PR to the target before the merged branch is deleted.

## Editing a PR

`gh pr edit` can fail with the Projects (classic) error. To change the title or the body,
write the body to a file and use:

```
gh api -X PATCH repos/<owner>/<repo>/pulls/<n> -f title="..." -F body=@file.md
```

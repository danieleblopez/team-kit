# Repos

Copy this file to `REPOS.md` (gitignored, so `git pull` never touches it) and list every
repo your sessions may work in. A repo on disk but not listed here is out of scope. Skills
read it to find a project's folder, branches and tracker.

Before changing a repo, read its own `.claude/CLAUDE.md`: it has the build commands and
release flow. Feature work happens in the repo's own folder; `AGENTS.md` says when a
worktree is used instead.

Paths are relative to `~/projects/`.

| Path | Remote | What it is |
|---|---|---|
| `acme/billing-api` | `github.com/acme/billing-api` (private) · `main`, `develop`; PRs target `develop` | Billing API, Laravel. Tracker: Jira project BILL |
| `acme/web` | `github.com/acme/web` (private) · `main`, `develop`; PRs target `develop` | Customer web app, Next.js. Tracker: Jira project WEB |

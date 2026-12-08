---
name: session-replay
description: Audit Sentry Session Replays to find where users get blocked, drop off, or hit silent failures, and cross-reference findings with the codebase. Use when asked to review session replays, analyze funnel drop-offs or UX friction in Sentry, check why users are not completing a flow, or audit Replay instrumentation and PII scrubbing.
---

# Session Replay audit

Turn Sentry Session Replays into verified root causes by combining cohort counts,
event-by-event timelines, and the frontend code that produced them.

## 1. Scope the cohort

1. Resolve the Sentry organization (`find_organizations`) and project (`find_projects`),
   then map the project to its local repo in `REPOS.md`.
2. Pull the base sample with `search_replays` (`limit=100`, `sort="-started_at"`, default
   window `7d` unless the user gives another). Also pull `count_errors:>0` and
   `count_rage_clicks:>0 OR count_dead_clicks:>0` over `30d` so rare high-friction sessions
   are not missed.
3. Check `search_issues` for the same project and window so you know what Sentry already
   flags versus what fails silently.
4. Measure funnel stages with dedicated `search_replays` queries per stage URL
   (`url:*<stage>*`, `limit=100`) and intersect their replay IDs with the base sample.
   `search_replays` truncates each replay's `urls` array to three entries even when
   `urlCount` is higher, so counting stages from `replays[].urls` alone understates later
   steps.

Done when you have the cohort date range, mobile vs desktop split, accurate per-stage
counts, and replay IDs grouped by furthest stage reached.

## 2. Sample timelines across every drop-off bucket

Inspect timelines with `get_replay_details` across all buckets: longest sessions that
stopped at entry, mid-funnel drop-offs, high dead/rage-click sessions, error sessions, and
2 to 3 completed sessions as a baseline.

- Check `timeline.matchingCount` against the returned event count. For long sessions where
  events are truncated, fetch the tail with `startOffsetSeconds: -200` (or `skip`) before
  concluding where the user stopped.
- Filter out third-party analytics noise (Google Analytics, Ads, DoubleClick, Meta,
  Clarity) when scanning `failedRequests` so first-party API failures stand out.
- Separate real dead clicks from file-picker false positives: a `dead click` paired at the
  same timestamp with a `click` on `input[type="file"]` means the native OS picker or
  camera took more than 7 s before mutating the DOM, not a broken button.
- Look for split mobile sessions: consecutive replays on the same flow or token where the
  first ends on a camera/file click and the next starts with `back/forward` (Android
  reclaiming background tabs). Note them when reporting conversion rates.
- Watch for silent failures: `status: 0` on first-party API calls (network abort, timeout,
  or proxy `413`/`5xx` missing CORS headers), 4xx responses (`400`, `409`), and DOM
  selectors gaining error classes (`.is-error`) with zero network calls.

Done when every drop-off bucket has concrete timeline evidence (replay IDs, timestamps,
failing requests, or repeated UI loops).

## 3. Cross-reference with the code

Read the target repo's flow components, validation schemas, API client, and Sentry init
before naming any cause.

- Trace each timeline anomaly to exact files and line numbers (form schemas, disabled
  button conditions, file validators, `try/catch` blocks, retry timers).
- Verify whether Sentry Issues already resolved in code still appear in older replays so
  fixed bugs are not reported as open.
- Check whether `catch` blocks swallow API or validation errors without calling
  `Sentry.captureException` or `Sentry.captureMessage`.
- Audit Replay configuration for two common gaps:
  - PII leaking into rrweb navigation events (query params, emails, UUID tokens) when
    scrubbing covers `replay.urls` or `beforeBreadcrumb` but omits
    `beforeAddRecordingEvent` in `Sentry.replayIntegration()`.
  - `localhost` or dev traffic arriving under `environment: "production"`.

Done when every reported blocker cites its exact file and lines (or is explicitly marked
as a server-side hypothesis pending backend log verification).

## 4. Report and hand off

Group findings into three clear categories so technical bugs, policy rules, and normal
traffic are never mixed:

1. **Technical errors** (API failures, `status: 0` proxy/CORS errors, timeouts, unhandled
   states) — with replay IDs and whether Sentry Issues captured them.
2. **Validation and UX blockers** (rejected mobile formats, disabled buttons hiding
   missing fields, strict form rules, misleading controls).
3. **Normal drop-off and Sentry noise** (short bounces, split Android sessions,
   file-picker dead clicks, PII/environment config gaps).

Present the concise summary first, naming what was verified in code versus inferred about
the backend, and include the Sentry Replays dashboard URL. Only build a PDF report (load
the `sharing` skill) or create tracker tasks (Jira or Asana per `REPOS.md`) when the user
asks for them.

Done when the user has the prioritized findings and next options without unverified claims.

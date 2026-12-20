# Sentry as a source

Read with the Sentry MCP. The config maps each Sentry project to its repo and short-id
prefix.

## Coordinates

Start with `find_organizations`. It returns the org slug, written `<org>` below, and its
`regionUrl`; when it returns several orgs, ask the user which one. If the Sentry MCP tools
are not loaded, call its `authenticate` tool and hand the user the link.

## Keys

A Sentry key is the issue's short-id, `<PREFIX>-<ID>`. A title can carry several:
`[API-2Y/27/3J]` expands against the first prefix to `API-2Y`, `API-27`, `API-3J`.

## Dropped events

`find_dropped_events` (dataset `errors`, `statsPeriod` = the round's window,
`interval='1d'`), org-wide and then per project. Sentry drops errors once the quota runs
out, and the dropped days look quiet: they can hide days of errors. Drops with reason `rate_limited` or
`abuse` are unintentional, and a finding of their own.

## The sweep: three reads

a. Per project (an org-wide query can drop results), `search_issues`
   (`organizationSlug=<org>`) with `is:unresolved` and again with `is:ignored`,
   `period='90d'`, `sort='freq'`, `limit=100`. 90 days, not the default 30: it is also
   the window that justifies closing for inactivity.
b. Safety net: `search_errors` with `fields=['issue','project','count()']`,
   `sort='-count()'`, `period='52w'`. It really covers ~30 days and only errors (no N+1
   or `Slow DB Query`).
c. Lifetime event counts with `get_sentry_resource` on each issue you will act on;
   `search_issues` counts only the queried window.

## Resolve

`update_issue` with `status: 'resolved'`.

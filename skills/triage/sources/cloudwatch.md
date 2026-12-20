# CloudWatch Logs as a source

`aws logs` reads only, in the config's region. The environment is the one the issue
sources cover, unless the user names another. The config lists the log groups, their
streams and what to sweep in each.

## Find the groups

Start with `aws logs describe-log-groups --log-group-name-prefix <prefix>` for each prefix
in the config, plus any group it lists outside them. A listed group that does not exist
is reported as a gap in the round, not skipped in silence.

## Reading on the server

CloudWatch cuts long lines and bills per GB. When the config declares read-only server
access, read there for full lines, a specific request or the rotated files (`.1`, and
`.gz` through `zcat`/`zgrep`), under the guardrail in `SKILL.md`. Use it to enrich one
finding, not for the sweep.

## Running a query

Logs Insights bills per GB scanned: one group and the narrowest window per query.

```sh
qid=$(aws logs start-query --log-group-name <group> \
  --start-time $(date -d '-7 days' +%s) --end-time $(date +%s) \
  --query-string 'filter @logStream = "<stream>" and @message like /<pattern>/
    | stats count(*) as n, min(@timestamp) as first, max(@timestamp) as last by @message
    | sort n desc | limit 50' \
  --query queryId --output text)
aws logs get-query-results --query-id "$qid"   # repeat until status is Complete
```

Before writing a filter for a stream you have not read this session, pull 5 lines of it
(`fields @timestamp, @message | filter @logStream = "..." | limit 5`) to learn its format:
web server access logs are often in a custom format.

## Enrich an issue

Window: 5 minutes either side of the issue's last events (UTC). Read the group of the
issue's repo (app log, plus the worker and queue logs for a job), the matching request in
the web server's access log, and its error log when the issue smells of a dropped
connection or a timeout. Note the lines that explain the event, or that there were none.

## Sweep

Run the config's sweep list per group. Access logs: count 5xx by path with the query
string stripped, top 20. An error that also reached an issue source is not a log finding:
it joins that issue.

## Signature

The match key of a logs-only task: the message with the variable parts replaced (numbers,
ids, UUIDs, hex, timestamps, emails, query strings → `<n>`), trimmed to 120 characters,
prefixed by the source: `worker error: Uncaught Error: Call to a member function fetch()
on bool in /var/www/<n>/report.php:<n>`. The same signature on the board is the same task.

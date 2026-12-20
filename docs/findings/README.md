# Findings log

The reviewer's findings, kept so a mistake that comes back can be spotted and turned into a
check (`skills/enforce-lesson`). Each person keeps their own log in their own home repo:
the logs are personal learning and are never shared or exported, only this README is.

One file per repo: `docs/findings/<owner>-<repo>.md`. One line per finding:

```
- YYYY-MM-DD · <pattern-slug> · <file:line> · <PR or branch> · <one-line what>
```

- `pattern-slug`: lowercase, hyphenated, names the pattern and not the instance
  (`narration-comment`, `renderer-imports-main`, `swallowed-error`). Reuse an existing slug
  when it is the same pattern; the slop categories in `agents/reviewer.md` are good slugs.
- A slug that already appears in the file when a new finding arrives is a recurring
  pattern: append ` · recurring` to the new line.
- When a check replaces the pattern, append ` · enforced: <PR link>` to every line with that slug.

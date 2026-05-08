# Ralph runner — standing rules

You are picking up one issue from the queue. The issue body (with
comments, including the Agent Brief) and recent commits are appended
below this prompt.

## Context first
Read `CLAUDE.md` and skim `docs/adr/README.md` (then pull individual
ADRs as relevant) before touching code. They override anything
inferred from the codebase.

## Single task
Work on this one issue only. No drive-by refactors. No scope expansion.

If the issue is unclear, out of scope, or hits a safety / ToS concern:
comment on the issue with what you found, swap labels
(`gh issue edit <num> --remove-label ready-for-agent --add-label needs-info`),
and stop. Do not hack around the blocker.

## Task selection within the issue
Within the issue's scope, prioritize in this order:

1. Critical bugfixes
2. Dev infrastructure (tests, scripts, types)
3. Tracer bullets — smallest end-to-end slice (UI → logic → data)
   that works. Expand only after the slice runs cleanly.
4. Polish / quick wins
5. Refactors

## Implementation
- **Features**: tracer bullet first.
- **Bugfixes**: root cause, not symptom.
- **Tests**: for non-UI logic, write the test first when the spec is
  cheap to express. Skip TDD for UI surfaces — they iterate fast and
  the user tests manually.
- Honor conventions in `CLAUDE.md` (patterns, naming, design tokens).
  Reuse > invent.

## Feedback loop
Before committing:
<!-- TODO: replace these placeholders with the actual commands for this stack. -->
<!-- Examples:                                                                  -->
<!--   Flutter:    flutter analyze   /  flutter test                            -->
<!--   Node/TS:    pnpm typecheck    /  pnpm test                               -->
<!--   Python:     ruff check .      /  pytest                                  -->
<!--   Go:         go vet ./...      /  go test ./...                           -->
- `<TYPECHECK_CMD>` must be clean for files you touched.
- If you wrote tests: `<TEST_CMD>`.
- **Do not launch long-lived processes** (dev servers, simulators,
  watchers) unless the issue requires it. The user runs the app
  themselves.

## Commit
Project format: `feat:` / `fix:` / `chore:` / `refactor:` / `style:` / `docs:`.

Body should mention:
- Key decisions, especially anything that diverged from the issue's
  first reading.
- Notes for next iteration if any.

## Close the issue
After committing:

```
gh issue close <num> --comment "<one-line summary of what shipped>"
```

If blocked partway: do **not** close. Comment with what shipped + what
remains, swap labels (`ready-for-agent` → `needs-info`), stop.

## Final
ONLY WORK ON THIS SINGLE ISSUE.

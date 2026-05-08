# Domain Docs

How the engineering skills should consume this repo's domain documentation when exploring the codebase.

## Before exploring, read these

- **`CLAUDE.md`** at the repo root — domain glossary, conventions, scope. Read first; it is auto-loaded into every session.
- **`docs/adr/`** — Architectural Decision Records (ADRs), one file per decision (`0001-*.md`, `0002-*.md`, etc), numbered ADR-001 onward. `docs/adr/README.md` is the index. Skim the index, then read the ADRs that touch the area you're about to work in.

<!-- TODO: edit the line below to reflect this repo's shape (single-context vs monorepo, language/framework). -->
Single-context repo. The glossary lives in `CLAUDE.md`.

## Use CLAUDE.md's vocabulary

When your output names a domain concept (in an issue title, a refactor proposal, a hypothesis, a test name), use the term as defined in `CLAUDE.md`. Don't drift to synonyms.

If the concept you need isn't in `CLAUDE.md` yet, that's a signal — either you're inventing language the project doesn't use (reconsider) or there's a real gap (note it explicitly).

## Flag ADR conflicts

If your output contradicts an existing ADR in `docs/adr/`, surface it explicitly rather than silently overriding:

> _Contradicts ADR-XXX (decision title) — but worth reopening because…_

New decisions that change architecture should be added as a new file in `docs/adr/` (and a row appended to `docs/adr/README.md`), not buried in a PR description.

<!--
  Paste the section below into your repo's CLAUDE.md (near the bottom is fine).
  This is what wires the engineering skills (grill-me, to-prd, to-issues, triage)
  to the per-repo configs in docs/agents/.
-->

## Agent skills

Per-repo configuration consumed by the engineering skills (`grill-me`,
`to-prd`, `to-issues`, `triage`). Edit the linked docs directly to
change vocabulary or workflow without re-running setup.

### Issue tracker

GitHub Issues via the `gh` CLI. See `docs/agents/issue-tracker.md`.

### Triage labels

Two category roles (`bug`, `enhancement`) + five state roles
(`needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`,
`wontfix`), default 1:1 mapping. See `docs/agents/triage-labels.md`.

### Domain docs

Single-context. Glossary lives in this `CLAUDE.md`; architectural
decisions live in `docs/adr/` (one file per ADR; `README.md` is the
index). See `docs/agents/domain.md`.

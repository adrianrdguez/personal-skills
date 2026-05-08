# Claude Code engineering workflow — starter kit

Drop this into any GitHub repo to get the same `/grill-me` →
`/to-prd` → `/to-issues` → `/triage` → `ralph/run.sh` workflow that
lives in offshore2026.

## What it sets up

- **`docs/agents/`** — three files that tell the engineering skills
  how this repo is wired:
  - `issue-tracker.md` — GitHub via `gh` CLI
  - `triage-labels.md` — canonical 5 state labels + 2 category labels
  - `domain.md` — read CLAUDE.md + docs/adr/ before exploring
- **`ralph/`** — the attended runner that picks the next
  `ready-for-agent` issue and hands it to a fresh Claude Code session:
  - `run.sh` — picker / launcher
  - `prompt.md` — standing rules (with stack-specific placeholders)
- **GitHub labels** — `bug`, `enhancement`, `needs-triage`,
  `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`.

The skills themselves (`grill-me`, `to-prd`, `to-issues`, `triage`)
live globally under `~/.claude/skills/` and only need to be installed
once across all your repos.

## Install in a target repo

From the target repo's root:

```sh
/path/to/offshore2026/tools/claude-workflow-starter/install.sh
```

Re-running is safe — existing files are skipped unless you pass
`--force`. Labels that already exist are left alone.

After it runs, finish the wiring (the script prints these too):

1. Paste `templates/CLAUDE-snippet.md` into the target repo's
   `CLAUDE.md` so the skills know where `docs/agents/` is.
2. Edit `ralph/prompt.md` and replace the `<TYPECHECK_CMD>` /
   `<TEST_CMD>` placeholders with the commands for that stack.
3. Install the engineering skills globally if you haven't yet:
   ```sh
   npx -y skills add matt-pocock/skills -y
   ```

## The workflow

| Command | What it does |
|---------|--------------|
| `/grill-me` | Interview you on a plan/design; resolves decisions and lands them in `CLAUDE.md` + `docs/adr/`. |
| `/to-prd` | Synthesize the current conversation into a PRD; publish as a GitHub issue. |
| `/to-issues` | Break a PRD into vertical-slice issues, each labeled `ready-for-agent` (or `ready-for-human`). |
| `/triage` | Move issues through the state machine (`needs-triage` → `needs-info` / `ready-for-agent` / `ready-for-human` / `wontfix`). |
| `./ralph/run.sh` | Pick the lowest-numbered open `ready-for-agent` issue and hand it to a fresh Claude Code session. **Attended-only.** |

## Why ralph is attended-only

`run.sh` invokes `claude` with the local Max OAuth session. Putting
that in cron / a `while true` loop / a Docker container turns it into
unattended automated use, which violates Anthropic's consumer-plan
ToS. Run it manually, one issue at a time, and watch the output.

## Promoting this to its own repo (optional)

If you'd rather `git clone` or `curl | bash` from a dedicated repo:

```sh
cp -r tools/claude-workflow-starter ~/some-new-repo
cd ~/some-new-repo
git init && git add . && git commit -m "init"
gh repo create claude-workflow-starter --public --source=. --push
```

Then in any target repo:

```sh
curl -fsSL https://raw.githubusercontent.com/<you>/claude-workflow-starter/main/install.sh | bash -s -- /tmp/cws \
  || git clone --depth 1 https://github.com/<you>/claude-workflow-starter /tmp/cws && /tmp/cws/install.sh
```

(The `install.sh` resolves `templates/` relative to itself, so a
`git clone` then `./install.sh` is the simplest path.)

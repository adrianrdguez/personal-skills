#!/bin/bash
# Install the Claude Code engineering workflow into the current repo.
#
# What this does:
#   1. Verifies you're in a git repo with `gh` CLI authenticated.
#   2. Creates docs/agents/{issue-tracker,triage-labels,domain}.md
#   3. Creates ralph/run.sh + ralph/prompt.md (chmod +x on run.sh)
#   4. Creates the 5 state labels + 2 category labels on the GitHub repo
#      (idempotent — skips ones that already exist).
#   5. Prints next steps (CLAUDE.md snippet, prompt.md placeholders).
#
# Usage (run from the target repo's root):
#   /path/to/offshore2026/tools/claude-workflow-starter/install.sh
#
# Re-running is safe: existing files are NOT overwritten unless you pass --force.

set -euo pipefail

FORCE=0
if [ "${1:-}" = "--force" ]; then
  FORCE=1
fi

# Locate the starter kit's templates dir relative to this script.
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
TEMPLATES="$SCRIPT_DIR/templates"

if [ ! -d "$TEMPLATES" ]; then
  echo "✗ templates/ not found next to install.sh ($TEMPLATES)"
  exit 1
fi

# --- preflight -----------------------------------------------------------

if ! git rev-parse --git-dir >/dev/null 2>&1; then
  echo "✗ Not inside a git repo. cd into the target repo first."
  exit 1
fi

if ! command -v gh >/dev/null 2>&1; then
  echo "✗ gh CLI not installed. https://cli.github.com/"
  exit 1
fi

if ! gh auth status >/dev/null 2>&1; then
  echo "✗ gh CLI not authenticated. Run: gh auth login"
  exit 1
fi

REPO_ROOT="$(git rev-parse --show-toplevel)"
cd "$REPO_ROOT"

echo "→ Installing into: $REPO_ROOT"
echo

# --- copy files ----------------------------------------------------------

copy_template() {
  local src="$1" dst="$2"
  if [ -f "$dst" ] && [ "$FORCE" != "1" ]; then
    echo "  skip  $dst (exists; pass --force to overwrite)"
    return
  fi
  mkdir -p "$(dirname "$dst")"
  cp "$src" "$dst"
  echo "  wrote $dst"
}

echo "→ Copying templates"
copy_template "$TEMPLATES/docs/agents/issue-tracker.md" "docs/agents/issue-tracker.md"
copy_template "$TEMPLATES/docs/agents/triage-labels.md" "docs/agents/triage-labels.md"
copy_template "$TEMPLATES/docs/agents/domain.md"        "docs/agents/domain.md"
copy_template "$TEMPLATES/ralph/run.sh"                 "ralph/run.sh"
copy_template "$TEMPLATES/ralph/prompt.md"              "ralph/prompt.md"
chmod +x ralph/run.sh
echo

# --- GitHub labels -------------------------------------------------------

ensure_label() {
  local name="$1" color="$2" desc="$3"
  if gh label list --json name --jq '.[].name' | grep -qx "$name"; then
    echo "  ok    $name (exists)"
  else
    gh label create "$name" --color "$color" --description "$desc" >/dev/null
    echo "  added $name"
  fi
}

echo "→ Ensuring GitHub labels"
ensure_label "bug"             "d73a4a" "Something isn't working"
ensure_label "enhancement"     "a2eeef" "New feature or request"
ensure_label "needs-triage"    "fbca04" "Maintainer needs to evaluate this issue"
ensure_label "needs-info"      "fef2c0" "Waiting on reporter for more information"
ensure_label "ready-for-agent" "0e8a16" "Fully specified, ready for an AFK agent"
ensure_label "ready-for-human" "1d76db" "Requires human implementation"
ensure_label "wontfix"         "ffffff" "Will not be actioned"
echo

# --- next steps ----------------------------------------------------------

cat <<EOF
✓ Done. Next steps (manual):

  1. Append the contents of:
       $TEMPLATES/CLAUDE-snippet.md
     into this repo's CLAUDE.md (or AGENTS.md). It tells the skills
     where docs/agents/ lives.

  2. Edit ralph/prompt.md and replace the <TYPECHECK_CMD> /
     <TEST_CMD> placeholders with the right commands for this stack.

  3. Skills: install once globally if you don't already have them
     (these live under ~/.claude/skills/, shared across all repos):

       npx -y skills add matt-pocock/skills -y

     Then run /setup-matt-pocock-skills inside this repo if you want
     the skill to verify the wiring matches its expectations.

  4. Workflow:
       /grill-me   → stress-test a plan; decisions land in CLAUDE.md / docs/adr/
       /to-prd     → publish a PRD as a GitHub issue
       /to-issues  → break a PRD into ready-for-agent slices
       /triage     → groom the queue
       ./ralph/run.sh  → pick the next ready-for-agent issue (attended only)
EOF

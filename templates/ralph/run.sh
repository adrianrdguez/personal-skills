#!/bin/bash
# Pick the next ready-for-agent issue from GitHub and hand it to Claude Code.
# Run manually, attended. One issue per invocation. Never put this in cron / a
# loop / Docker — that turns the Max OAuth session into automated use, which
# violates Anthropic's consumer-plan ToS.

set -euo pipefail

cd "$(dirname "$0")/.."

issue=$(gh issue list --label ready-for-agent --state open --json number,title \
  --jq 'sort_by(.number) | .[0]')

if [ -z "$issue" ] || [ "$issue" = "null" ]; then
  echo "Queue empty — no issues with label ready-for-agent."
  exit 0
fi

num=$(echo "$issue" | jq -r '.number')
title=$(echo "$issue" | jq -r '.title')
echo "→ #$num: $title"

body=$(gh issue view "$num" --comments)
commits=$(git log -n 5 --format="%h %ad %s" --date=short)
standing=$(cat ralph/prompt.md)

claude --permission-mode acceptEdits "$standing

## Recent commits
$commits

## Issue #$num
$body"

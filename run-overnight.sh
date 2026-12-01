#!/usr/bin/env bash
# Start an unattended run from the repo root:  ./run-overnight.sh
# Headless mode (-p) can't show permission prompts, so anything not on the
# allow list is refused instead of waiting all night for a yes.
# Output goes to .claude/overnight.log so you can see what happened in the morning.

BASE="003-openai-image-provider"

cd "$(dirname "$0")" || exit 1

# Start from a clean, up-to-date base branch.
if [ -n "$(git status --porcelain)" ]; then
  echo "You have uncommitted changes. Commit or stash them first." >&2
  exit 1
fi
git checkout "$BASE" && git pull --ff-only || exit 1

claude -p "Work through TASKS.md from top to bottom, following CLAUDE.md. Start by creating a claude/ branch from $BASE. Don't stop until every task is checked off or marked blocked." \
  --output-format text \
  > .claude/overnight.log 2>&1

echo "Run finished. See .claude/overnight.log, NOTES.md and TASKS.md."

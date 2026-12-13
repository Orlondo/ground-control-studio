#!/usr/bin/env bash
# Stop hook: if TASKS.md still has unchecked items, send Claude back to work.
# Exit code 2 blocks the stop and feeds stderr back to Claude as instructions.
# Items marked "- [!]" (blocked) don't count.
# Loop cap: if Claude tries to stop 5 times in a row without finishing a task,
# let it stop, so a stuck run can't burn usage all night.

MAX_STUCK=5
TASKS_FILE="$CLAUDE_PROJECT_DIR/TASKS.md"
STATE_FILE="$CLAUDE_PROJECT_DIR/.claude/.stop-state"

# No task file = nothing to enforce.
[ -f "$TASKS_FILE" ] || exit 0

open=$(grep -cE '^[[:space:]]*- \[ \]' "$TASKS_FILE")

if [ "$open" -eq 0 ]; then
  rm -f "$STATE_FILE"
  exit 0
fi

# State file holds: "<open count last time> <stops in a row with no progress>"
last_open=-1; stuck=0
[ -f "$STATE_FILE" ] && read -r last_open stuck < "$STATE_FILE"

if [ "$open" -lt "$last_open" ]; then
  stuck=1          # progress since last stop: reset the streak
else
  stuck=$((stuck + 1))
fi

if [ "$stuck" -gt "$MAX_STUCK" ]; then
  echo "- $(date '+%Y-%m-%d %H:%M') Stop hook gave up: $open task(s) open with no progress after $MAX_STUCK tries." >> "$CLAUDE_PROJECT_DIR/NOTES.md"
  rm -f "$STATE_FILE"
  exit 0
fi

echo "$open $stuck" > "$STATE_FILE"
echo "TASKS.md still has $open unchecked item(s). Continue with the next one. If an item is truly blocked, mark it '- [!]' with a one-line reason and move on. (Try $stuck of $MAX_STUCK without progress.)" >&2
exit 2

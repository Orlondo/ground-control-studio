#!/usr/bin/env bash
# PreToolUse guard: blocks dangerous actions no matter how the command is spelled.
# Runs before Bash, Read, Edit and Write. Exit code 2 = block, and stderr goes back to Claude.
# Uses only grep, so it works on a stock Mac (no jq needed).

# Branches Claude must never push or commit to directly. Space-separated.
# Update this when the base branch changes (keep it in sync with CLAUDE.md).
PROTECTED="main master 003-openai-image-provider"
PROTECTED_RE=$(echo "$PROTECTED" | tr ' ' '|')

input=$(cat)

block() {
  echo "BLOCKED by guard.sh: $1. Don't retry this. Find another way, or mark the task '- [!]' with the reason and move on." >&2
  exit 2
}

# Secrets: any mention of a .env file (except .env.example / .env.sample).
if printf '%s' "$input" | grep -Eq '\.env([^.a-zA-Z_]|\.[a-zA-Z]|$)' \
   && ! printf '%s' "$input" | grep -Eq '\.env\.(example|sample)'; then
  block "reading or editing .env files is off limits"
fi

# The rest only applies to shell commands.
printf '%s' "$input" | grep -q '"tool_name":[[:space:]]*"Bash"' || exit 0

# Merging.
printf '%s' "$input" | grep -Eq '(git[[:space:]]+merge|gh[[:space:]]+pr[[:space:]]+merge)' \
  && block "merging needs Orlondo's approval"

# Force pushes, in any spelling.
printf '%s' "$input" | grep -Eq 'git[[:space:]]+push.*(--force|[[:space:]]-[a-zA-Z]*f([[:space:]"]|$)|[[:space:]]\+)' \
  && block "force-pushing is not allowed"

# Pushing to a protected branch, in any spelling (origin main, HEAD:main, -u origin main, refs/heads/main).
printf '%s' "$input" | grep -Eq "git[[:space:]]+push.*([[:space:]:/])($PROTECTED_RE)([[:space:]\"]|\$)" \
  && block "pushing to a protected branch ($PROTECTED) is not allowed; push your claude/ branch instead"

# A bare `git push` or `git commit` while sitting on a protected branch.
branch=$(git -C "${CLAUDE_PROJECT_DIR:-.}" rev-parse --abbrev-ref HEAD 2>/dev/null)
if printf '%s' " $PROTECTED " | grep -q " $branch "; then
  printf '%s' "$input" | grep -Eq 'git[[:space:]]+(push|commit)' \
    && block "you're on $branch; create a claude/<task> branch first"
fi

# Recursive deletes.
printf '%s' "$input" | grep -Eq '(^|[[:space:];&|"])rm[[:space:]]+-[a-zA-Z]*[rR]' \
  && block "recursive deletes are not allowed"

exit 0

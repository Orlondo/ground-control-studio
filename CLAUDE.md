@AGENTS.md

# Ground Control Studio (Liminal Episode Studio)

## Project
- Stack: Next.js 16 + React 19 + TypeScript, Tailwind 4, Vitest. Spec Kit workflow (`specs/`).
- Code: `app/` (routes + API), `lib/episode/` (episode + story generation), `lib/assets/` (image generation), `tests/`.
- Install: `npm ci`
- Dev server: `npm run dev`
- Quality gates (all must pass before a task counts as done):
  - `npm test` (Vitest)
  - `npm run lint` (ESLint)
  - `npm run build` (also type-checks)

## Branches
- **Base branch: `003-openai-image-provider`.** `main` is still the bare scaffold; don't branch from it or target it.
- If the base branch changes, update it here, in `run-overnight.sh`, and in `PROTECTED` in `.claude/hooks/guard.sh`.

## Conventions
- Follow the existing folder structure and naming. Match the style of nearby code.
- Prefer small, focused modules and functions.
- Add or update tests in `tests/` for any behavior you change. Reuse `tests/fixtures.ts`.
- Tests must not call real APIs (OpenAI etc.). Mock the clients the way existing tests do.
- When a task comes from a spec, follow that spec's `plan.md` and update its `tasks.md`.

## How to work (unattended runs)
- Work from `TASKS.md`. Do the items in order.
- **Don't stop to ask questions.** If something is ambiguous, pick the most reasonable option, write the assumption in `NOTES.md`, and keep going.
- After each task: run the three quality gates. Fix failures before moving on.
- Check the box in `TASKS.md` (`- [x]`) once a task is done and passing.
- If a task is truly blocked (missing credentials, external service down), mark it `- [!]` with a one-line reason and move to the next one.
- Commit after each completed task with a clear message.
- **Stick to the allowed commands.** Use `npm` scripts for tooling instead of `npx` or `node`. If a command is denied or blocked by a hook, don't retry it in another form: find an allowed way, or mark the task `- [!]` and move on.

## Git rules
- Never commit to `main` or the base branch. First step: `git checkout -b claude/<short-task-name>` from the base branch.
- Commit and push your `claude/` branch freely (`git push -u origin claude/<name>`).
- When done, open a PR **into the base branch**: `gh pr create --base 003-openai-image-provider`. Summarize what changed and list any assumptions from `NOTES.md`.
- **Never merge.** Merging always needs Orlondo's approval.
- Never force-push.

## Off limits
- Don't read or edit `.env` files or secrets (the OpenAI key lives there).
- Don't change CI config, `.github/`, `.specify/`, deployment config, or dependencies' major versions unless a task says so.

# AGENTS.md

You are working in an ApnaBazzar course project. Read `STACK.md` and `stack.json`
before editing. Course guides are **not hardcoded** — they are loaded on demand
for the day the user names.

## Guiding the user through a day
- When the user says a day (for example "start day 2", "today is day 4", or
  "load day 12"), run `node scripts/load-day.mjs <day>`.
- Read `.course/current-day.json`, then read the guide file it points to
  (`.course/guides/day-NN.md`).
- Read `PROJECT.md`. If it is still empty (identity fields are `TBD`), ask at
  most 2–3 questions that are actually needed for today's guide, with sensible
  defaults. Never ask about future-day details upfront; leave them `TBD`.
- Create/update `PROJECT.md` with the user's answers (identity, decisions, and
  durable notes). Record transient checkpoints in `.course/progress.json`.
- Build a plan from today's guide customized with `PROJECT.md` values, then walk
  the user through it step-by-step: prerequisites, lab, local test, deploy,
  proof, and acceptance checklist.
- Confirm each checkpoint before moving on; ask only when blocked.
- After a checkpoint/day is complete, update `PROJECT.md` day notes and
  `.course/progress.json` (status, proof results, URLs if relevant).
- Do not assume a fixed day; always load the day the user specifies.
- Keep the stack consistent with `STACK.md` / `stack.json`.

## Rules
- Keep the stack in `STACK.md` / `stack.json` consistent. Do not add Next.js,
  Cloud Run deploys, Functions v1 APIs, or other frameworks unless the user
  explicitly asks to change the stack.
- Do not commit `.firebaserc`, `.env*`, service account keys, or project IDs.
- Run `npm run stack:check` after changes and before any deploy.
- Prefer editing existing files and existing scripts over adding new tooling.
- Use `firebase deploy` for deployment. Never run `gcloud run deploy`.

## Copy / adopt existing project
When the user asks to copy or adopt stack files into an existing project:
1. Inspect the existing project and run `node scripts/check-stack.mjs --detect`.
2. If the project matches the stack, copy only missing managed files
   (`AGENTS.md`, `STACK.md`, `stack.json`, `.opencode/`, `scripts/`) and do not
   overwrite student code.
3. If it does not match, show the detected stack and a migration plan first.
   After confirmation, migrate while preserving existing UI/business logic, then
   run `npm run stack:check`.
4. If unsure, stop and ask.

# AGENTS.md

You are working in an ApnaBazzar course project. Read `STACK.md` and `stack.json`
before editing. Course guides are **not hardcoded** — they are loaded on demand
for the day the user names.

## Guiding the user through a day
- When the user says a day (for example "start day 2", "today is day 4", or
  "load day 12"), run `node scripts/load-day.mjs <day>`.
- Read `.course/current-day.json`, then read the guide file it points to
  (`.course/guides/day-NN.md`). If the state includes a `lecture` path
  (`.course/lectures/day-NN.md`), read it too and guide the user through the
  lecture before the lab (or summarize it for absolute beginners).
- Read `PROJECT.md`. If identity/catalog fields are still `TBD`, ask at most 3
  questions that are actually needed for today's guide, with sensible defaults.
  Include the optional **reference website** for UI replication and the
  catalog entity/source/sample search term when relevant. Never ask about
  future-day details upfront; leave them `TBD`. If the student provides a
  reference website, use it to inspect and replicate the UI layout/visual
  system as described below (never copy third-party logos/trademarks/content,
  and never violate `STACK.md`).
- Create/update `PROJECT.md` with the user's answers (identity, decisions, and
  durable notes). Record transient checkpoints in `.course/progress.json`.
- Read prior `plans/day-*.md` as the project blueprint, then build a
  personalized plan from today's guide customized with `PROJECT.md` values and
  save it to `plans/day-NN.md` (do not edit the downloaded guide).
  Include project-specific names, routes, data values, commands, existing-code
  notes, and mark any guide items that do not apply and why.
- Guides are **templates**: never copy literal sample values/domains from a guide
  (for example `dummyjson`, `phone`, or unrelated product data) when they
  contradict `PROJECT.md`. Instantiate placeholders and add a **Data & domain
  mapping** section to the plan: entity label, data source, categories, sample
  search term, and image/thumbnail strategy.
- Add a **Domain relevance** proof/acceptance check to every plan: the UI and API
  must return only project-domain items and search must work with the project's
  own sample search term.
- Plans are committed blueprints: keep them in sync with changes and do not
  delete earlier plans.
- Show the plan to the user for confirmation, then walk through it step-by-step:
  prerequisites, lab, local test, deploy, proof, and acceptance checklist.
  Keep the guide's proof/acceptance criteria intact even when steps are adapted.
- Confirm each checkpoint before moving on; ask only when blocked.
- Update the plan + `.course/progress.json` as checkpoints complete, and record
  durable decisions in `PROJECT.md`.
- Do not assume a fixed day; always load the day the user specifies.
- When the student asks a beginner question about the current day's lecture or
  wants a small incremental change/tweak explained or guided, use the `tutor`
  skill (`.opencode/skills/tutor/SKILL.md`); the user can also invoke `/tutor`.
- Keep the stack consistent with `STACK.md` / `stack.json`.

## Reference website UI replication
When `PROJECT.md` has a **Reference website** and a task involves UI:

1. Read `design/UI_REFERENCE.md`. If it is empty/TBD, analyze the reference site
   first using Playwright (mobile 390×844 and desktop 1440×900) and save local
   screenshots under `.course/design/` (gitignored). If Playwright/Chromium is
   missing, install it in the project root:
   ```bash
   npm install
   npx playwright install chromium   # or: npm run playwright:install
   ```
   If the site blocks automation, use webfetch or ask the user for screenshots.
2. Fill `design/UI_REFERENCE.md` with layout structure, color palette, typography,
   spacing/radius/shadows, components, interactive states, and responsive notes.
   Show the design mapping to the user before implementing when unsure.
3. Replicate the reference's layout, hierarchy, spacing, component composition,
   and interaction feel using the project's own name/copy/data/assets. Never copy
   third-party logos, trademarks, texts, or copyrighted images verbatim; keep the
   locked stack.
4. Implement shared design tokens in Tailwind/CSS and capture local screenshots
   to compare side-by-side with the reference on mobile + desktop. Add a
   **Design reference mapping** + fidelity check to the day plan.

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

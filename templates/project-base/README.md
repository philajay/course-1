# ApnaBazzar Project

This is your ApnaBazzar course project. Build and deploy from this folder.

## Start here — load your day's guide

Today's guide is not hardcoded. Tell OpenCode the day you are on:

```text
Start day 2
```

Or run:

```bash
node scripts/load-day.mjs 2
```

The agent downloads `day-NN/README.md` into `.course/guides/day-NN.md` and the
day's beginner lecture (when available) into `.course/lectures/day-NN.md`,
records them in `.course/current-day.json`, fills in only the project details
needed for that day in `PROJECT.md` (asking at most 3 questions the first time,
including an optional reference website for design inspiration), and
generates a project-specific plan at `plans/day-NN.md` (committed as the
project's evolving blueprint).
For UI days, the agent analyzes the reference website (using Playwright, installed
if missing) and records the design blueprint in `design/UI_REFERENCE.md`; you can
also run `/design` to refresh it.
You can ask the `tutor` skill (or `/tutor`) any beginner question about the
day's lecture, or ask it to guide you through a small incremental change.
It then guides you through that plan — lab, proof, and acceptance checklist —
adapting generic guide steps to your project's values while keeping the
required outcomes intact.

- **All days / syllabus:**
  https://github.com/philajay/course-1#syllabus

## Project stack

- Frontend: Vite + React + Tailwind CSS (`frontend/`)
- Backend: Express on Cloud Functions for Firebase (2nd Gen) (`backend/`)
- Hosting: Firebase Hosting serving `frontend/dist` with `/api/**` → `api`
- Firebase project must be on the **Blaze** plan
- See `STACK.md` and `stack.json` for the full rules

## Workflow

```bash
npm run stack:check     # verify the project matches the stack
npm run course:update   # pull latest course/stack updates
firebase deploy         # deploy from this project
```

Open this folder in OpenCode. `AGENTS.md`, `STACK.md`, and `opencode.json`
load the project rules and stack guardian agent.

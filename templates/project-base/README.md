# ApnaBazzar Project

This is your ApnaBazzar course project. Build and deploy from this folder.

## Start here — today's guide

- **Current lab (Day 2, combined Day 2–3):**
  https://github.com/philajay/course-1/blob/main/day-02/README.md
- **All days / syllabus:**
  https://github.com/philajay/course-1#syllabus

Read the day guide before starting each session.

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

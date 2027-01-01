# Course

A hands-on coding course where each day builds on the previous one, but every day
lives in its own self-contained directory and runs independently.

## How this repo works

- One top-level directory per day: `day-01/`, `day-02/`, ...
- Every day directory is a complete, runnable project with its own dependencies,
  config, and lockfile. Nothing is shared between days in code.
- Each new day is created by copying the previous day (`cp -R day-01 day-02`) and
  making that day's changes. Never edit earlier days to fix newer ones.
- Shared material (syllabus, stack, conventions) lives in `docs/`.

## Running a day

```bash
cd day-01
npm install
npm run dev
```

## Syllabus

| Day | Topic | Code | Deployment |
| --- | ----- | ---- | ---------- |
| 01  | Empty Folder → Live Global HTTPS App | [day-01](./day-01) | Firebase Hosting |
| 02  | Day 2–3 combined: Vite + React Storefront → Live Express API + Debounced Search | [day-02](./day-02) | Firebase Hosting + Cloud Functions (2nd Gen) |
| 04  | Day 4–5 combined: Resilient Catalog + Cart Drawer & Live Events | [day-04](./day-04) | Firebase Hosting + Cloud Functions (2nd Gen) |
| 06  | Day 6–7 combined: Git Savepoints, Branching & Live Preview URL + Free-Delivery Bar | [day-06](./day-06) | Firebase Hosting + Preview Channel |
| 08  | Day 8–9 combined: Time Travel & Undo + GitHub Pull Requests & Merge Conflicts | [day-08](./day-08) | Firebase Hosting + GitHub PRs |

## Common docs

- [Instructor notes](./docs/instructor-notes.md) — student setup scripts + OpenCode Desktop download/subscription
- [Software stack](./docs/software-stack.md) — the stack the course builds on
- [Conventions](./docs/conventions.md) — how days are structured and created
- [Course details](./docs/course-details.md) — full 60-day / 12-week blueprint

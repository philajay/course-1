# AGENTS.md

You are working in an ApnaBazzar course project. Read `STACK.md` and `stack.json`
before editing. Daily lab instructions live in the reference repo; see the links
in `README.md`.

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

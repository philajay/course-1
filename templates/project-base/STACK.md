# STACK.md — ApnaBazzar project stack contract

This project uses the course stack below. Do not introduce alternatives without an
explicit instruction to change the stack.

## Frontend
- Vite + React + Tailwind CSS
- Build output: `frontend/dist`
- Firebase Hosting serves the built SPA

## Backend
- Node.js 20+
- Express app in `backend/`
- Exported to Firebase as a 2nd-gen Cloud Function named `api`
  using `onRequest` from `firebase-functions/v2/https`
- Firebase Hosting rewrites `/api/**` to the `api` function

## Platform
- Firebase Hosting + Cloud Functions for Firebase (2nd Gen)
- Firebase project must be on the **Blaze** plan (Functions deploys are blocked on Spark)
- Keep Functions bounded: `minInstances: 0`, `maxInstances: 2`, `memory: "256MiB"` unless instructed otherwise
- Package manager: npm (one lockfile per package)
- Deploy command: `firebase deploy`

## Not allowed
- Next.js, Remix, SvelteKit, Gatsby, Nuxt, or other frontend meta-frameworks
- Cloud Run deploys (`gcloud run deploy`) or Docker-based production deploys
- Firebase Functions v1 (`firebase-functions` v1 API), or separate per-route functions for the Express API
- Committing `.firebaserc`, `.env*`, service account keys, or project-specific IDs

## Project rules
- `.firebaserc` is local-only and gitignored.
- One Express `api` Function handles all `/api/**` routes.
- Always run `npm run stack:check` before deploy.

# Software Stack

The common stack the course builds on. Each day's app uses the parts it needs
from this list; not every day touches every layer.

## Frontend
- Vite + React
- Tailwind CSS

## Backend
- Node + Express
- Cloud Functions for Firebase (2nd Gen, deployed with Firebase CLI)
- Firebase Hosting rewrites `/api/**` to the Express function

## Database
- Data Connect
- Cloud SQL

## Serverless
- Cloud Pub/Sub
- Cloud Functions for Firebase (2nd Gen event workers)

## Tooling
- Firebase Auth
- Playwright
- GitHub Actions

The Firebase project must be on the **Blaze plan** from Day 2 onward (required
for Cloud Functions deploys). One stack, built up one week at a time — every
layer deployed live.

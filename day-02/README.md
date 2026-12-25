# Day 02 (Combined Day 2–3) — Vite + React Storefront → Live Express API on Cloud Functions (2nd Gen) + Debounced Search

> **Blaze plan required:** Day 2 deploys a 2nd-gen Cloud Function. New Firebase
> projects default to Spark, which blocks Functions deploys. Upgrade the
> `course-1` project to the **Blaze plan** and set budget alerts at **$5 / $10 /
> $20** before starting today. Keep Function guardrails low
> (`maxInstances: 2`, `memory: "256MiB"`, `minInstances: 0`).

## Goal

Upgrade the Day 1 static storefront into a modular **Vite + React** app backed by
a live **Node.js Express API** on **Cloud Functions for Firebase (2nd Gen)**. The
API proxies live products from `dummyjson.com`, and the UI searches them with a
300ms debounce.

## Daily Gain

Hardcoded HTML → Vite + React storefront + live Express API serving 30+ products
with photos, prices, stock, and debounced search (~80% fewer wasted API calls).

## What changed today

- Day 1 `public/index.html` → Vite + React + Tailwind app in `frontend/`.
- No backend → Express API in `backend/` exported as 2nd-gen Function `api`.
- 6 hardcoded items → `GET /api/items?q=` proxying `https://dummyjson.com/products`
  and returning clean `{ id, title, price, category, thumbnail, stock }`.
- Search → 300ms debounce with loading skeletons and one API call per settled
  query.

## Ships Today

- `frontend/` — Vite + React + Tailwind storefront, builds to `frontend/dist`
- `backend/server.js` — Express app with `GET /api/items?q=`
- `backend/index.js` — exports `api = onRequest(app)` (Cloud Functions 2nd Gen)
- `firebase.json` — Functions source `backend`, Hosting public `frontend/dist`,
  `/api/**` rewrite to function `api`, SPA fallback to `/index.html`
- Live URL on Firebase Hosting backed by live Functions API

## Before You Start — Blaze plan

Complete these before the lab:

1. Open the `course-1` Firebase project in the Firebase Console.
2. Upgrade from **Spark** to **Blaze** (Billing → Modify plan).
3. Set GCP budget alerts at **$5 / $10 / $20** — see
   [Instructor Ops](../docs/course-details.md#-instructor-ops-student-access--billing-guardrails-setup-before-day-1).
4. Confirm Firebase CLI login and project targeting:

   ```bash
   firebase login
   firebase use --add   # select your project (for example course-1-14415)
   ```

5. Keep Functions inexpensive and bounded in `backend/index.js`:

   ```js
   exports.api = onRequest(
     { maxInstances: 2, memory: "256MiB", minInstances: 0 },
     app
   );
   ```

## Project inputs

Use the values in `PROJECT.md` when building today's plan and UI:

- **Store name / tagline** → header branding, page title, empty states
- **Currency / locale** → product price formatting
- **Catalog focus** → default search hint, sample categories/filters
- **Reference website** (optional) → use only as visual/UX inspiration for
  layout, color feel, and typography; do not copy branding/content, and keep the
  required Vite + React + Tailwind stack

Keep the proof and acceptance criteria below intact; adapt names, labels, and
sample values to the student's project.

## Schedule (90 min)

| Time | Phase | What |
| ---- | ----- | ---- |
| 0–10 min | Kickoff | Blaze check, what changes vs Day 1, goal for today |
| 10–60 min | Lab | Vite + React storefront + Express API on Functions + debounced search |
| 60–70 min | Test & Deploy | Build frontend, test emulators, `firebase deploy --only functions,hosting` |
| 70–90 min | Proof | Prove live API, redeploy Functions only, verify single debounced API call |

## Grading Readiness

- Do not use an active paid billing account belonging to another student.
- Never put Firebase/Google credentials in the repo or in `frontend/`.
- Keep `maxInstances: 2` and `memory: "256MiB"` unless the instructor says
  otherwise.

## Lab

Run terminal steps from `day-02/`. Build and deploy through **OpenCode Desktop**
like Day 1.

### 1. Confirm Firebase target

```bash
firebase login
firebase use --add   # select your project (for example course-1-14415)
```

### 2. Build the Vite + React storefront

Prompt OpenCode Desktop:

> Port the Day 1 storefront UI from `day-01/public/index.html` into a Vite +
> React + Tailwind app in `frontend/` with components, loading skeletons, product
> thumbnails, and a 300ms debounced search.

Requirements:

- Vite + React + Tailwind build to `frontend/dist`
- Mobile-first layout (360–390px wide)
- ApnaBazzar header, product cards with thumbnail, price, category, stock
- Search input debounced by 300ms; render skeletons while loading
- Dark mode toggle persists across reloads
- No console errors

### 3. Create the Express API on Cloud Functions (2nd Gen)

Prompt OpenCode Desktop:

> Create `backend/server.js` and `backend/index.js`. `GET /api/items?q=` should
> proxy `https://dummyjson.com/products` (and `/search?q=...` when `q` is
> provided), returning only `{ id, title, price, category, thumbnail, stock }`.
> Export the Express app as a 2nd-gen Firebase Function named `api` using
> `onRequest` with `maxInstances: 2`, `memory: "256MiB"`, `minInstances: 0`.

### 4. Wire `firebase.json`

Hosting rewrites `/api/**` to the `api` function (before the SPA fallback):

```json
{
  "hosting": {
    "public": "frontend/dist",
    "ignore": ["firebase.json", "**/.*", "**/node_modules/**"],
    "rewrites": [
      { "source": "/api/**", "function": "api" },
      { "source": "**", "destination": "/index.html" }
    ]
  },
  "functions": {
    "source": "backend",
    "runtime": "nodejs20"
  }
}
```

### 5. Test locally

```bash
cd frontend
npm install
npm run build
cd ../backend
npm install
cd ..
firebase emulators:start --only functions,hosting
```

Open the Hosting emulator URL, search for `phone`, and verify skeletons,
thumbnails, and results render with no console errors.

### 6. Deploy

Use OpenCode Desktop:

> Deploy Functions and Hosting with `firebase deploy --only functions,hosting`.
> Give me the live Hosting URL and the live `/api/items?q=phone` URL, and show
> any errors.

Approve the command OpenCode runs, then open the live URL.

## Proof (30 min)

1. Hit `/api/items?q=phone` on the live Hosting URL in Chrome and confirm clean
   JSON products with `id`, `title`, `price`, `category`, `thumbnail`, `stock`.
2. Edit an item or query in `backend/server.js`, redeploy Functions only:

   ```bash
   firebase deploy --only functions
   ```

   Refresh the phone/live UI and prove it updates **without touching `frontend/`**.
3. Type "phone" in the live search while watching DevTools → Network: prove
   **1** API call fires after the 300ms debounce instead of 5 per-keystroke calls.
4. Open the live URL on a phone over cellular data and confirm products,
   thumbnails, skeletons, search, and dark mode work.

## Acceptance checklist

- [ ] `course-1` project upgraded to **Blaze** with budget alerts at $5/$10/$20
- [ ] `frontend/` Vite + React + Tailwind app builds to `frontend/dist`
- [ ] `backend/server.js` + `backend/index.js` export 2nd-gen Function `api`
- [ ] `firebase.json` rewrites `/api/**` to `api` and SPA fallback to `/index.html`
- [ ] Live `/api/items?q=phone` returns clean product JSON
- [ ] UI shows thumbnails + loading skeletons
- [ ] 300ms debounced search fires 1 API call per settled query
- [ ] Editing `backend/server.js` + redeploying Functions updates live UI
- [ ] Live URL loads on a phone over cellular data with no console errors

# Day 02 (Combined Day 2–3) — {{StoreName}} Vite + React Storefront → Live Express API on Cloud Functions (2nd Gen) + Debounced Search

> **This is a template guide.** The agent must instantiate every `{{...}}`
> placeholder from `PROJECT.md` before guiding the user. Never run literal
> examples from this guide unless `PROJECT.md` explicitly selects them.
>
> **Beginner lecture (read/download):**
> [LECTURE.md](https://github.com/philajay/course-1/blob/main/day-02/LECTURE.md)
> — the agent downloads it to `.course/lectures/day-02.md` and walks you
> through it before the lab. Ask the `tutor` skill (or `/tutor`) any questions
> about the lecture or for help with a small incremental change.

> **Blaze plan required:** Day 2 deploys a 2nd-gen Cloud Function. New Firebase
> projects default to Spark, which blocks Functions deploys. Upgrade the
> student's Firebase project to the **Blaze plan** and set budget alerts at
> **$5 / $10 / $20** before starting today. Keep Function guardrails low
> (`maxInstances: 2`, `memory: "256MiB"`, `minInstances: 0`).

## Agent: how to instantiate this template

1. Read `PROJECT.md`. If required fields are `TBD`, ask at most 3 questions needed
   for today (with defaults) and update `PROJECT.md` first. Never ask future-day
   details.
2. Fill the placeholder table below.
3. If `{{ReferenceWebsite}}` is set, inspect it (Playwright mobile + desktop; see
   Lab step 2) and fill `design/UI_REFERENCE.md` before implementing UI.
4. Write the personalized plan to `plans/day-02.md` including a **Data & domain
   mapping** section, a **Design reference mapping** section, and **Domain
   relevance** + **visual fidelity** verification steps.
5. Walk the user through the personalized plan step-by-step.

| Placeholder | Meaning | Source |
| --- | --- | --- |
| `{{StoreName}}` | Project/brand name | `PROJECT.md` Identity |
| `{{Tagline}}` | Project tagline | `PROJECT.md` Identity |
| `{{CurrencyLocale}}` | Currency + locale (e.g. `INR / en-IN`) | `PROJECT.md` Identity |
| `{{EntityLabel}}` / `{{EntityPlural}}` | What a catalog item is called in this project (product, tour, package, course, …) | `PROJECT.md` Catalog |
| `{{CatalogSource}}` | `local seed JSON` or `external API` (API name/URL) | `PROJECT.md` Catalog |
| `{{Categories}}` | 3+ realistic categories for this project | `PROJECT.md` Catalog |
| `{{SampleSearchTerm}}` | A real project-domain search term (e.g. `bali`, `adventure`, `headphones`) | `PROJECT.md` Catalog |
| `{{ReferenceWebsite}}` | Reference website to inspect and replicate UI layout/visual system | `PROJECT.md` Identity |

**Domain rules**
- Never keep placeholder/demo data that contradicts the project's catalog
  focus (for example, phone/beauty products in a tours project).
- `dummyjson.com` is **only** an optional recipe for retail-product projects that
  choose an external demo API. For other projects, or when no API is selected,
  use `local seed JSON`: create `backend/data/catalog.json` with **30+ realistic
  `{{EntityPlural}}`** covering `{{Categories}}` and `{{SampleSearchTerm}}`.
- Keep the API item contract stable: `{ id, title, price, category, thumbnail,
  stock }`, interpreted as domain slots (name/title, price, category/theme,
  image, availability/stock).
- Reference website: inspect it and replicate its layout/visual system using
  project-owned branding/content. Never copy third-party logos/trademarks/
  images/text verbatim, and never change the locked stack.
- Playwright: the project declares `playwright` as a dev dependency. If
  Playwright or Chromium is missing, install it in the project root before
  capturing the reference: `npm install` then `npx playwright install chromium`
  (or `npm run playwright:install`).

## Goal

Upgrade the project storefront into a modular **Vite + React** app for
**{{StoreName}}** backed by a live **Node.js Express API** on **Cloud Functions
for Firebase (2nd Gen)**. The API serves 30+ project-domain `{{EntityPlural}}`
from **{{CatalogSource}}**, and the UI searches them with a 300ms debounce.

## Daily Gain

Hardcoded UI → Vite + React storefront + live Express API serving 30+
`{{EntityPlural}}` with images, prices, categories, availability, and debounced
search (~80% fewer wasted API calls).

## What changed today

- Existing Day 1 UI (if present) → Vite + React + Tailwind app in `frontend/`.
- No backend → Express API in `backend/` exported as 2nd-gen Function `api`.
- Static/catalog data → `GET /api/items?q=` serving project-domain
  `{{EntityPlural}}` with `{ id, title, price, category, thumbnail, stock }`.
- Search → 300ms debounce with loading skeletons and one API call per settled
  query.

## Ships Today

- `frontend/` — Vite + React + Tailwind storefront themed for `{{StoreName}}`,
  builds to `frontend/dist`
- `backend/server.js` — Express app with `GET /api/items?q=`
- `backend/data/catalog.json` — 30+ realistic `{{EntityPlural}}` (when using
  local seed JSON)
- `backend/index.js` — exports `api = onRequest(app)` (Cloud Functions 2nd Gen)
- `firebase.json` — Functions source `backend`, Hosting public `frontend/dist`,
  `/api/**` rewrite to function `api`, SPA fallback to `/index.html`
- Live URL on Firebase Hosting backed by live Functions API

## Before You Start — Blaze plan

Complete these before the lab:

1. Open the student's Firebase project in the Firebase Console.
2. Upgrade from **Spark** to **Blaze** (Billing → Modify plan).
3. Set GCP budget alerts at **$5 / $10 / $20** — see
   [Instructor Ops](../docs/course-details.md#-instructor-ops-student-access--billing-guardrails-setup-before-day-1).
4. Confirm Firebase CLI login and project targeting:

   ```bash
   firebase login
   firebase use --add   # select the student's own project
   ```

5. Keep Functions inexpensive and bounded in `backend/index.js`:

   ```js
   exports.api = onRequest(
     { maxInstances: 2, memory: "256MiB", minInstances: 0 },
     app
   );
   ```

## Schedule (90 min)

| Time | Phase | What |
| ---- | ----- | ---- |
| 0–10 min | Kickoff | Blaze check, instantiate template from `PROJECT.md`, confirm plan |
| 10–60 min | Lab | Vite + React storefront + Express API on Functions + debounced search |
| 60–70 min | Test & Deploy | Build frontend, test emulators, `firebase deploy --only functions,hosting` |
| 70–90 min | Proof | Live API, Functions-only redeploy, single debounced call, domain relevance |

## Grading Readiness

- Do not use an active paid billing account belonging to another student.
- Never put Firebase/Google credentials in the repo or in `frontend/`.
- Keep `maxInstances: 2` and `memory: "256MiB"` unless the instructor says
  otherwise.

## Lab

Run terminal steps from the project root. Build and deploy through OpenCode.

### 1. Confirm Firebase target

```bash
firebase login
firebase use --add   # select the student's own project
```

### 2. Analyze the reference website (if provided)

If `{{ReferenceWebsite}}` is set, capture and analyze it before coding UI:

1. If needed, install Playwright in the project root:
   ```bash
   npm install
   npx playwright install chromium   # or: npm run playwright:install
   ```
2. Capture the reference at mobile `390×844` and desktop `1440×900` into
   `.course/design/` (local, gitignored). If automation is blocked, use webfetch
   or ask the user for screenshots.
3. Fill `design/UI_REFERENCE.md`: layout structure, colors, typography,
   spacing/radius/shadows, components, states, responsive behavior, and
   replicate-vs-adapt notes.
4. Confirm the design mapping with the user before implementing.

### 3. Build the Vite + React storefront

If a Day 1 storefront exists, port it; otherwise build fresh. Use
`design/UI_REFERENCE.md` to replicate the reference's layout and visual system
with **{{StoreName}}**'s own branding/content.

Prompt OpenCode:

> Build a Vite + React + Tailwind app in `frontend/` for {{StoreName}}
> ({{Tagline}}), replicating the layout/visual system documented in
> `design/UI_REFERENCE.md` (from {{ReferenceWebsite}}) with our own branding and
> content. Show {{EntityPlural}} with thumbnail, title, price in
> {{CurrencyLocale}}, category, and availability. Add loading skeletons, dark
> mode persisted across reloads, and a 300ms debounced search.

Requirements:

- Vite + React + Tailwind build to `frontend/dist`
- Mobile-first layout (360–390px wide)
- Header uses **{{StoreName}}** + **{{Tagline}}**
- Cards show `{{EntityLabel}}` title, thumbnail, category, price formatted with
  `{{CurrencyLocale}}`, and stock/availability
- Search input debounced by 300ms; skeletons while loading
- Dark mode toggle persists across reloads
- No console errors

### 4. Create the Express API on Cloud Functions (2nd Gen)

Prompt OpenCode:

> Create `backend/server.js` and `backend/index.js`. `GET /api/items?q=` serves
> 30+ {{EntityPlural}} for {{StoreName}} from {{CatalogSource}}, filtered by
> query, returning `{ items, total, query }` where each item has exactly
> `{ id, title, price, category, thumbnail, stock }`. If no API is configured,
> create `backend/data/catalog.json` with 30+ realistic {{EntityPlural}} across
> {{Categories}} (including matches for "{{SampleSearchTerm}}") and serve from
> it. Export the Express app as the 2nd-gen Function `api` using `onRequest`
> with `maxInstances: 2`, `memory: "256MiB"`, `minInstances: 0`.

### 5. Wire `firebase.json`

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

### 6. Test locally

```bash
cd frontend
npm install
npm run build
cd ../backend
npm install
cd ..
firebase emulators:start --only functions,hosting
```

Open the Hosting emulator URL, search for `{{SampleSearchTerm}}`, and verify
skeletons, thumbnails, and project-domain results render with no console
errors.

### 7. Deploy

Use OpenCode:

> Deploy Functions and Hosting with `firebase deploy --only functions,hosting`.
> Give me the live Hosting URL and the live `/api/items?q={{SampleSearchTerm}}`
> URL, and show any errors.

Approve the command OpenCode runs, then open the live URL.

## Proof (30 min)

1. **Domain relevance:** Home shows only `{{EntityPlural}}` matching
   `{{StoreName}}`'s catalog focus ({{Categories}}); no unrelated demo/placeholder
   data appears.
2. Hit `/api/items?q={{SampleSearchTerm}}` on the live Hosting URL in Chrome and
   confirm clean JSON items with `id`, `title`, `price`, `category`, `thumbnail`,
   `stock` relevant to `{{StoreName}}`.
3. Edit an item or query in `backend/server.js` (or catalog data), redeploy
   Functions only:

   ```bash
   firebase deploy --only functions
   ```

   Refresh the live UI and prove it updates **without touching `frontend/`**.
4. Type "{{SampleSearchTerm}}" in the live search while watching DevTools →
   Network: prove **1** API call fires after the 300ms debounce instead of 5
   per-keystroke calls.
5. Open the live URL on a phone over cellular data and confirm
   `{{EntityPlural}}`, thumbnails, skeletons, search, and dark mode work.
6. **Visual fidelity:** compare local mobile + desktop screenshots with the
   reference site; confirm layout/hierarchy/components mirror
   `design/UI_REFERENCE.md`, with project-owned branding/content only.

## Acceptance checklist

- [ ] Template instantiated from `PROJECT.md`; plan includes Data & domain mapping and Design reference mapping
- [ ] Reference website analyzed into `design/UI_REFERENCE.md` (Playwright installed if needed)
- [ ] Student Firebase project upgraded to **Blaze** with budget alerts at $5/$10/$20
- [ ] `frontend/` Vite + React + Tailwind app builds to `frontend/dist`
- [ ] `backend/server.js` + `backend/index.js` export 2nd-gen Function `api`
- [ ] `firebase.json` rewrites `/api/**` to `api` and SPA fallback to `/index.html`
- [ ] Live `/api/items?q={{SampleSearchTerm}}` returns relevant project-domain JSON
- [ ] UI shows thumbnails + loading skeletons + domain-relevant `{{EntityPlural}}`
- [ ] UI layout/visual fidelity matches the reference blueprint on mobile + desktop
- [ ] No third-party logos/trademarks/content copied
- [ ] 300ms debounced search fires 1 API call per settled query
- [ ] Editing backend + redeploying Functions updates live UI
- [ ] Live URL loads on a phone over cellular data with no console errors

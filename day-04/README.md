# Day 04 (Combined Day 4–5) — {{StoreName}} Resilient Catalog + Cart Drawer & Live Events

> **This is a template guide.** The agent must instantiate every `{{...}}`
> placeholder from `PROJECT.md` before guiding the user. Never run literal
> examples from this guide unless `PROJECT.md` explicitly selects them.
>
> **Beginner lecture (read/download):**
> [LECTURE.md](https://github.com/philajay/course-1/blob/main/day-04/LECTURE.md)
> — the agent downloads it to `.course/lectures/day-04.md` and walks you
> through it before the lab. Ask the `tutor` skill (or `/tutor`) any questions
> about the lecture or for help with a small incremental change.

> **Blaze plan required:** Functions deploys need the student's Firebase project
> on the **Blaze plan** with budget alerts at **$5 / $10 / $20**. Keep Function
> guardrails low (`maxInstances: 2`, `memory: "256MiB"`, `minInstances: 0`).

## Agent: how to instantiate this template

1. Read `PROJECT.md` and prior blueprints (`plans/day-02.md`). If required catalog
   fields are `TBD`, ask at most 3 questions needed for today and update
   `PROJECT.md` first.
2. Fill the placeholder table below. Keep the Day 02–3 app working and build on
   it; adapt labels to the project domain.
3. If the UI reference exists, read `design/UI_REFERENCE.md` and refresh with
   Playwright first if the new filter/cart patterns need it (install Playwright
   in the project root if missing: `npm install` then
   `npx playwright install chromium`).
4. Write the personalized plan to `plans/day-04.md` including **Data & domain
   mapping**, **Design reference mapping**, **Resilience mapping**, and
   **Domain relevance + visual fidelity + reliability** proof checks.
5. Walk the user through the personalized plan step-by-step.

| Placeholder | Meaning | Source |
| --- | --- | --- |
| `{{StoreName}}` | Project/brand name | `PROJECT.md` Identity |
| `{{Tagline}}` | Project tagline | `PROJECT.md` Identity |
| `{{CurrencyLocale}}` | Currency + locale (e.g. `INR / en-IN`) | `PROJECT.md` Identity |
| `{{EntityLabel}}` / `{{EntityPlural}}` | What a catalog item is called in this project | `PROJECT.md` Catalog |
| `{{CatalogSource}}` | `local seed JSON` or `external API` | `PROJECT.md` Catalog |
| `{{Categories}}` | 3+ realistic categories for filter pills | `PROJECT.md` Catalog |
| `{{SampleSearchTerm}}` | A real project-domain search term | `PROJECT.md` Catalog |
| `{{CartLabel}}` | What the cart is called (Cart / Trip plan / Booking bag; default `Cart`) | Derived in plan from project context |
| `{{CacheKey}}` | Unique localStorage cache key for this project (e.g. slug + `-catalog-v1`) | Derived in plan |
| `{{ReferenceWebsite}}` | Reference website design blueprint | `PROJECT.md` Identity |

**Domain & design rules**
- Never ship unrelated placeholder/demo data; all `{{EntityPlural}}`, category
  pills, and cart items must match `{{StoreName}}`'s catalog focus.
- Keep the API item contract `{ id, title, price, category, thumbnail, stock }`
  interpreted as domain slots.
- Replicate layout/visual patterns from `design/UI_REFERENCE.md` with project
  branding/content; never copy third-party logos/trademarks/text/images.
- Keep the locked stack in `STACK.md` / `stack.json`.

## Goal

Make the `{{StoreName}}` catalog **resilient** (never a blank/broken screen when
the network or backend fails) and **interactive** (category filter pills, a
slide-out `{{CartLabel}}` drawer with quantities + subtotal, instant add/update,
and live structured cart event logs).

## Daily Gain

- **Day 4:** Broken UI on offline/slow/500 → 0% crash rate with **<15ms cached
  fallback** + red “Live updates paused” Retry banner.
- **Day 5:** Browse-only catalog → interactive `{{EntityPlural}}` with category
  pills, 0ms Add-to-`{{CartLabel}}` updates, and real-time structured event logs.

## What changed today

- Day 2–3 catalog + search → resilient loading:
  - 3-second `AbortController` request timeout
  - localStorage snapshot cache rendered immediately on load/offline/failure
  - `?fail=true` simulated 500 switch in the backend
  - red “Live updates paused” banner + Retry button; zero uncaught console errors
- Browse-only UI →
  - category filter pills across `{{Categories}}`
  - slide-out `{{CartLabel}}` drawer with `+` / `−`, quantities, subtotal in
    `{{CurrencyLocale}}`
  - instant 0ms UI updates on add/update/remove
  - `POST /api/cart-events` structured JSON logging in Cloud Functions logs

## Ships Today

- `backend/server.js`:
  - `GET /api/items?fail=true` returns HTTP 500 JSON (simulated failure)
  - normal `GET /api/items?q=` still serves project-domain `{{EntityPlural}}`
  - `POST /api/cart-events` accepts JSON cart actions and logs structured JSON
- `frontend/`:
  - cached catalog snapshot in `localStorage` (`{{CacheKey}}`)
  - 3s timeout + cached fallback + red “Live updates paused” Retry banner
  - category filter pills
  - slide-out `{{CartLabel}}` drawer (+/− quantity, subtotal, empty state)
  - instant add-to-cart UI + best-effort cart event POSTs
- Deployed Functions + Hosting via `firebase deploy --only functions,hosting`
- Proof: offline + `?fail=true` fallback in <15ms, filters work, cart works at
  0ms, and structured cart events appear in Cloud logs.

## Before You Start — Blaze + Firebase target

1. Confirm the student's Firebase project is on **Blaze** with budget alerts at
   $5 / $10 / $20.
2. Confirm CLI login/project:
   ```bash
   firebase login
   firebase use --add   # select the student's own project
   ```
3. Keep Function options bounded in `backend/index.js`:
   ```js
   exports.api = onRequest(
     { maxInstances: 2, memory: "256MiB", minInstances: 0 },
     app
   );
   ```

## Schedule (90 min)

| Time | Phase | What |
| ---- | ----- | ---- |
| 0–10 min | Kickoff | Instantiate `PROJECT.md` context, review Day 4–5 plan + design blueprint |
| 10–35 min | Lab A | Backend: `?fail=true`, `POST /api/cart-events` |
| 35–65 min | Lab B | Frontend: snapshot cache + timeout + Retry banner + pills + cart drawer |
| 65–75 min | Test & Deploy | Build frontend, emulator test, `firebase deploy --only functions,hosting` |
| 75–90 min | Proof | Offline/fail fallback <15ms, filter, cart 0ms, live cart event logs |

## Grading Readiness

- Do not use another student's billing account or credentials.
- Never commit `.firebaserc`, `.env*`, project IDs, or secrets.
- Keep `maxInstances: 2` and `memory: "256MiB"` unless instructed otherwise.

## Lab

Run terminal steps from the project root. Build and deploy through OpenCode.

### 1. Confirm Firebase target

```bash
firebase login
firebase use --add   # select the student's own project
```

### 2. Refresh design blueprint if needed

Read `design/UI_REFERENCE.md` (already filled on Day 02). If filter pills or the
cart drawer need reference details, capture the reference with Playwright
(`npm install`, `npx playwright install chromium`) and update the blueprint
before coding. Replicate the layout/patterns with project branding/content.

### 3. Harden the Express API (Day 4)

Prompt OpenCode:

> Update `backend/server.js`: if `GET /api/items` has `fail=true`, return HTTP
> 500 JSON before reading the catalog. Keep the normal query behavior. Add
> `express.json()` and a `POST /api/cart-events` endpoint that accepts a cart
> action payload, validates it minimally, returns `{ ok: true }`, and logs one
> structured JSON object per event (action, itemId, title, price, quantity,
> subtotal, timestamp). Never crash on bad input — return 400 JSON.

Requirements:
- `GET /api/items?fail=true` → `500` with JSON error
- Normal `GET /api/items?q={{SampleSearchTerm}}` still returns project-domain items
- `POST /api/cart-events` logs structured JSON (single-line JSON) for add,
  increment, decrement, remove, clear
- Invalid body returns 400 JSON; Function remains bounded

### 4. Add resilience to the frontend (Day 4)

Prompt OpenCode:

> Update the `frontend/` catalog to cache the last successful API response in
> `localStorage` under `{{CacheKey}}` and render cached items immediately on
> load. Fetch with a 3-second `AbortController` timeout. On offline, timeout,
> non-OK response, or network error, keep cached items visible and show a red
> “Live updates paused” banner with a Retry button. If no cache exists, show a
> friendly retry state. No uncaught console errors.

Requirements:
- Cached snapshot is parsed and rendered before/when network is slow or fails
- Offline, timeout (3s), and `?fail=true` all show cached items + red banner
- Retry re-fetches and clears the banner on success
- Empty cache still renders a graceful error/retry state

### 5. Add category filters, cart drawer, and cart events (Day 5)

Prompt OpenCode:

> Add category filter pills for {{Categories}} (with an All pill) and a
> slide-out {{CartLabel}} drawer to `frontend/`. Cards include an add button
> that updates the UI immediately (0ms). The drawer supports +/− quantities,
> remove, empty state, and a subtotal formatted in {{CurrencyLocale}}. On every
> cart change, send `POST /api/cart-events` with a structured payload; cart
> failures must never block the UI or create uncaught console errors. Follow
> `design/UI_REFERENCE.md` for layout/visual patterns with {{StoreName}}
> branding.

Requirements:
- Category pills visibly filter `{{EntityPlural}}` without page reload
- Drawer opens from header/cart button; +/− updates line totals and subtotal
- Add-to-cart UI updates instantly (no waiting for network)
- Each cart action fires `POST /api/cart-events`
- Cart event errors are caught and ignored for UX (optionally console.warn)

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

Verify:
- Normal load shows project-domain `{{EntityPlural}}` + skeletons
- `/api/items?fail=true` or DevTools Offline shows cached items immediately +
  red “Live updates paused” banner; Retry recovers
- Category pills filter; cart add/+/− updates immediately
- Emulator/function logs show structured `cart-events` JSON

### 7. Deploy

Use OpenCode:

> Deploy Functions and Hosting with `firebase deploy --only functions,hosting`.
> Give me the live Hosting URL and show any errors.

Approve the command and open the live URL.

## Proof (30 min)

1. **Domain relevance:** Home shows only `{{EntityPlural}}` for `{{StoreName}}`
   ({{Categories}}); no unrelated demo data.
2. Click a category pill → only that category is shown.
3. Add 2 `{{EntityPlural}}` to the {{CartLabel}} → drawer opens with items and
   subtotal in {{CurrencyLocale}}; click `+`/`−` and see totals update
   instantaneously (0ms UI wait).
4. Load the live site once to populate cache; toggle DevTools Offline and reload
   → cached items render in **<15ms** with the red “Live updates paused” Retry
   banner and **zero uncaught console errors**.
5. Open `/api/items?fail=true` in Chrome → HTTP 500 JSON; on the live site while
   failing, cached items still render with the banner; Retry after failure clears
   recovers.
6. Watch Google Cloud/Firebase Functions logs while shopping on a phone → see
   structured `POST /api/cart-events` JSON entries arrive in real time.
7. Open the live URL on a phone over cellular data: all above works with no
   console errors.

## Acceptance checklist

- [ ] Template instantiated from `PROJECT.md`; plan includes domain + design +
      resilience mapping and proof checks
- [ ] Domain-relevant `{{EntityPlural}}` throughout UI/API/cart
- [ ] UI matches `design/UI_REFERENCE.md` on mobile + desktop
- [ ] `GET /api/items?fail=true` returns 500 JSON
- [ ] 3s timeout + localStorage snapshot cache render cached items immediately
- [ ] Offline / timeout / 500 shows cached items + red “Live updates paused”
      Retry banner, zero uncaught console errors
- [ ] Retry recovers when network/API returns
- [ ] Category filter pills filter `{{EntityPlural}}` correctly
- [ ] {{CartLabel}} drawer supports add, +/−, subtotal, empty state at 0ms
- [ ] Every cart action posts `POST /api/cart-events`
- [ ] Live Cloud logs show structured JSON cart events
- [ ] Deployed via `firebase deploy --only functions,hosting`; live URL works on
      phone over cellular data

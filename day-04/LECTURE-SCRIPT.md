# Day 04 Lecture — Instructor Delivery Script

> Companion talk-track for [`LECTURE.md`](./LECTURE.md).
> Audience: absolute beginners, non-technical background.
> Target time: **20–25 minutes** (extend to 30 minutes with questions/demo).
> Goal: help the learner explain **why** reliability and interactivity matter
> before they touch the Day 04–05 lab.

## Before class (2-minute prep)

- Open `day-04/LECTURE.md` (or project the diagrams) so `[Show diagram]` cues
  are easy to project.
- Have one real project example ready from `PROJECT.md`:
  - `{{StoreName}}` (e.g. *Tours and Travels*)
  - `{{EntityPlural}}` (e.g. *tours*)
  - `{{Categories}}` (e.g. *Beach, Adventure, City*)
  - `{{CartLabel}}` (e.g. *Trip plan*)
  - `{{CurrencyLocale}}` (e.g. *USD / en-US*)
- Remind yourself: **do not read the glossary table line-by-line**. Teach through
  the story and diagrams; define words when they appear.

## Delivery style

- Speak in short sentences. Pause after each question.
- Use the restaurant analogy consistently.
- After each diagram, say **one sentence** summarizing it, then ask a check
  question.
- Replace `{{...}}` with the actual student's project values when possible, or
  use *Tours and Travels* as the running example.

---

## Run sheet

| Segment | Time | Main idea |
| --- | --- | --- |
| 0. Opening hook | 1 min | Today is about trust, not just new features |
| 1. The problem | 4 min | Live catalog still breaks when network/server fails; browse-only is not enough |
| 2. Big picture | 3 min | Cache = backup menu, timeout = 3s promise, cart/events = tray + notepad |
| 3. Vocabulary | 2 min | Cache, snapshot, localStorage, timeout, AbortController, Retry |
| 4. Resilience flow | 4 min | Cache-first load, failure modes, red banner, no blank screens |
| 5. `?fail=true` | 2 min | Safely practice failure without unplugging the internet |
| 6. Pills + cart drawer | 3 min | Instant 0ms interaction, subtotal, project-specific labels |
| 7. Cart events + logs | 3 min | Fire-and-forget POST, structured JSON logs, visibility |
| 8. Project + design | 1.5 min | Everything adapts to `PROJECT.md` and `design/UI_REFERENCE.md` |
| 9. Build → deploy → proof | 1.5 min | Deploy is not proof; seven proof checks |
| 10. Mini-check + wrap | 2 min | Students explain back in one sentence each |

---

## 0. Opening hook (1 min)

**Say:**
> “Yesterday your page could show a live catalog. Great. Today I want to ask a
> harder question: what happens when the internet is bad, or the server is down,
> or the kitchen doesn’t answer? If the page goes blank, users leave. Today we
> make the app *trustworthy* — and we make it *interactive*.”

**Ask:** “Has anyone ever opened an app while on a train or weak signal and seen
it spin forever or show a blank screen?”  
**Transition:** “That is the problem we are solving first.”

---

## 1. The problem: what if the kitchen stops answering? (4 min)

**Say:**
> “Remember our restaurant: the page is the dining room, the API is the waiter,
> the catalog source is the pantry. On Day 2–3, everything worked when the
> kitchen was open and fast.”

Read the four scenarios from the lecture like a story:

1. “A customer is on a train — weak signal — the request never answers.”
2. “The cloud kitchen briefly breaks and returns an error called a 500.”
3. “The backend is slow — the page waits, and waits.”
4. “Another customer likes three items and wants to keep them together, change
   quantities, and see the total.”

**Say:**
> “So we have two gaps. Gap one: fragility — when the API or network fails, the
> page can go blank. Gap two: passive experience — you can browse, but you can’t
> pick items or keep a cart, and the business can’t see what people are doing.”

**[Show: two-gap diagram in LECTURE.md section 1]**

**Say:**
> “Our two upgrades: **resilience** — remember the last good catalog and show it
> instantly with a clear ‘Live updates paused’ notice and Retry. And
> **interactivity + visibility** — filter pills, a cart drawer, and live event
> logs.”

**Ask:** “If the live data fails, what would you prefer: a blank page, or the
last known menu with a note and a Retry button?”  
**Expected answer:** “The last known menu.”

**Transition:** “To build that, we need three new restaurant ideas.”

---

## 2. The big picture: a more prepared restaurant (3 min)

**Say:**
> “Imagine the restaurant prepares for a kitchen outage.”

- **Cache:** “A backup menu on every table. If the kitchen can’t answer, guests
  can still read the last known menu.”
- **Timeout + AbortController:** “The waiter promises: if the kitchen doesn’t
  answer in three seconds, I stop waiting and tell you it’s delayed. In code,
  that cancel button is called `AbortController`.”
- **Cart + events:** “A tray where guests collect items, and a notepad where the
  waiter writes every action — ‘added item’, ‘removed item’ — into the kitchen
  log.”

**[Show: big-picture architecture diagram in section 2]**

**Say (pointing at diagram):**
> “Notice the browser keeps a copy in `localStorage`; the page can read it
> instantly. It still asks the API for fresh items. And whenever someone changes
> the cart, the page sends a small message to the API, which writes a line to
> the cloud logs.”

**Check question:** “Where does the backup menu live: on the server or in the
browser?”  
**Expected answer:** “In the browser — `localStorage`.”

---

## 3. Vocabulary sprint (2 min)

**Say:**
> “You don’t need to memorize everything. These are the words you’ll hear in
> the lab.”

Say each term in plain words (do not read the full table):

- **Cache** — saved copy you keep nearby.
- **Snapshot** — the saved catalog at one moment (like a photo of today’s menu).
- **localStorage** — a small notebook in the browser that survives reloads.
- **Offline** — no internet.
- **Timeout** — stop waiting after a set time (ours is 3 seconds).
- **AbortController** — the browser tool that cancels a slow request.
- **500 error** — the server itself reports a failure.
- **Retry** — try the request again.
- **Degraded mode** — the app still works in a limited way using cached data.

**Ask:** “If the cached menu is a little old, should we hide that from the user
or tell them honestly?”  
**Expected answer:** “Tell them — show the ‘Live updates paused’ banner.”

**Say:** “We’ll meet POST, structured logs, and fire-and-forget when we reach
the cart.”

---

## 4. Resilience: showing the backup menu instantly (4 min)

### 4a. Three ways a request can fail

**[Show: failure decision diagram in section 4]**

**Say:**
> “When the page asks for live items, four things can happen:”
1. Everything works → show fresh items and save a new snapshot.
2. Offline → keep cached snapshot, show red banner.
3. Server slow (>3s) → cancel request with `AbortController`, keep cached
   snapshot, show banner.
4. Server returns 500 → never crash, keep cached snapshot, show banner.

**Ask:** “In three of those four paths, what is the user still looking at?”  
**Expected answer:** “The cached items.”

### 4b. Cache-first flow

**[Show: sequence diagram in section 4]**

**Say while tracing the arrows:**
> “When the visitor opens the site, the very first thing the frontend does is
> read the snapshot from localStorage. That is local — no network — so it renders
> in under 15 milliseconds. Then, in the background, it asks the API with a
> 3-second timeout. If the API answers, we update the items, save the fresh
> snapshot, and hide the banner. If not, we keep the cached items visible and
> show the red ‘Live updates paused’ banner with a Retry button.”

**Say:**
> “Why 15 milliseconds? Because reading local memory is nearly instant. Users
> see something useful immediately instead of a spinner.”

**Ask:** “Why keep the red banner if we already show cached items?”  
**Expected answer:** “The data may be old; the banner is honest and offers Retry.”

**State the rules clearly:**
- Never show a blank screen if a snapshot exists.
- Never let an error become an uncaught browser error.
- If no snapshot exists yet, show a friendly message + Retry — still no crash.
- When Retry succeeds, replace the snapshot and hide the banner.

---

## 5. `?fail=true`: safe failure practice (2 min)

**Say:**
> “How do we test failure without unplugging Wi-Fi or breaking the cloud? We add
> a switch to the API: `GET /api/items?fail=true`.”

**[Show: normal vs simulated failure diagram in section 5]**

**Say:**
> “Normal request `/api/items?q=bali` returns 200 OK with items. The `?fail=true`
> switch makes the backend return a 500 on purpose. That lets us practice the
> failure path safely on any device, including the live URL.”

Walk through the drill out loud:

1. “Load the live site once while the API works → snapshot saves.”
2. “Open `/api/items?fail=true` in the browser → you see the 500.”
3. “Make the frontend request fail (fail switch or DevTools Offline) → cached
   items remain, red banner appears.”
4. “Clear the failure and tap Retry → live data comes back.”

**Check question:** “Why would a backend deliberately return an error?”
**Expected answer:** “So we can test our fallback safely.”

---

## 6. Filter pills and the cart drawer (3 min)

### Pills

**Say:**
> “Instead of scrolling through everything, show category pills: All, Beach,
> Adventure, City — or whatever categories the student’s project has.”

**Ask:** “When I tap Beach, do we need to ask the server again?”
**Expected answer:** “No — the page can filter the visible items in the browser
instantly.”

### Cart drawer

**Say:**
> “A drawer is a panel that slides in from the side — like a tray.”

**[Show: cart flow diagram in section 6]**

**Say:**
> “When the user taps Add, the UI updates immediately — zero milliseconds wait.
> We do **not** wait for the server before showing the cart item. Then the
> drawer shows the item; pressing plus or minus changes quantity and the
> subtotal recalculates.”

**Explain subtotal with a quick example:**
> “One tour is $899, two tours is $1,798. If they add a $499 tour, subtotal is
> $2,297. Always show it in the project’s currency format — for the student’s
> project that comes from `PROJECT.md`.”

**Say:**
> “Name labels to fit the project. A travel app might say ‘Add to trip’ and
> ‘Trip plan’ instead of ‘Add to cart’ and ‘Cart’. The mechanics are identical.”

**Check question:** “Should the cart wait for the network before showing the
item?”  
**Expected answer:** “No — update UI at 0ms, network happens in the background.”

---

## 7. Cart events and live logs (3 min)

**Say:**
> “Every cart action also tells the backend what happened. We send a POST
> request to `/api/cart-events` with a small JSON body.”

Show the JSON example briefly, reading only key fields:

```json
{ "action": "add", "itemId": 12, "title": "Bali Beach Escape", "price": 899, "quantity": 2, "subtotal": 1798 }
```

**[Show: cart event sequence diagram in section 7]**

**Say while tracing:**
> “The visitor taps Add. The UI updates immediately. In the background the page
> sends POST `/api/cart-events`. The backend validates the payload, writes one
> structured JSON line to the logs, and replies OK. The UI never waits for this.”

**Say:**
> “Important scope note: resilience today covers the catalog request
> `GET /api/items` only. The cart is intentionally simple: local UI plus a
> fire-and-forget event log. Cart API failure handling — retry, offline queue,
> recovery, persistence — is not built yet and is left for the student to add
> later.”

**Ask:** “What if the log request fails today? Should the add-to-cart stop
working?”  
**Expected answer:** “No — it’s fire-and-forget; UI keeps updating, but no
retry/recovery for cart events yet — that’s future student work.”

**Say why it matters:**
> “Visibility: the business can see what people add or remove in real time.
> Debugging: logs tell the story when something looks wrong. Foundation: later
> days — checkout, orders, real-time dispatcher — grow from this event idea.”

**List actions:** `add`, `increment` (+), `decrement` (−), `remove`, `clear`.
Each sends one event with quantity and subtotal.

---

## 8. Project-specific and on-design (1.5 min)

**Say:**
> “This guide is a template. Everything must fit the student’s project — values
> from `PROJECT.md`: store name, entity name, categories, currency, catalog
> source, sample search term.”

**Ask:** “What should a Tours project show — tours, or random phone products?”
**Expected answer:** “Tours only — domain relevance.”

**Say:**
> “For the new pills and drawer, follow `design/UI_REFERENCE.md`. If the
> reference site needs a fresh look, Playwright — the browser robot — captures
> phone and desktop screenshots. We replicate layout and visual patterns using
> our own brand and content; we never copy another company’s logo, text, or
> images.”

---

## 9. Build → test → deploy → prove (1.5 min)

**[Show: pipeline diagram in section 9]**

**Say:**
> “The sequence is simple: update backend, update frontend, build, deploy, and
> prove it on the live URL and on a phone.”

**Say strongly:**
> “A successful deploy is **not** proof. Proof means you actually verified the
> seven checks:”

1. Only the project’s `{{EntityPlural}}` appear (domain relevance).
2. Offline/failure fallback renders cached items in <15ms with red banner +
   Retry.
3. `/api/items?fail=true` returns 500 and the UI keeps cache visible.
4. Category pill filters items immediately.
5. Cart add/+/− updates quantity and subtotal at 0ms.
6. Structured `POST /api/cart-events` JSON appears in Cloud logs while shopping
   on a phone.
7. No uncaught console errors anywhere.

**Ask:** “Why doesn’t a successful deploy prove the app is reliable?”
**Expected answer:** “We have to test failure paths and the live behavior.”

---

## 10. Mini-check + wrap (2 min)

Ask students to answer in **one plain sentence** each (pick 4–5):

| Question | Expected simple answer |
| --- | --- |
| Why can a live app still show a blank screen? | Network/server can fail while the page has no saved copy. |
| What is a cached snapshot and where does it live? | Last good catalog saved in browser `localStorage`. |
| Why 3-second timeout + AbortController? | Don’t wait forever for a slow server; cancel and show fallback. |
| What does `?fail=true` test? | A safe simulated server failure to prove the fallback. |
| Why show a red “Live updates paused” banner? | Cached data may be stale; tell the user honestly and offer Retry. |
| What does a filter pill do? | Filters the visible items by category in the browser. |
| How does the cart update at 0ms? | Update local UI state immediately; log to backend in background. |
| What does `POST /api/cart-events` do? | Sends one cart action payload; backend writes structured JSON log. |
| Why must cart event failures not break UI? | Logging is best-effort/fire-and-forget; shopping must continue. |

**Closing script:**
> “Today we learned that a reliable app doesn’t panic when the network fails —
> it shows a backup menu in under 15ms, tells the truth with a banner, and lets
> the user Retry. And it makes browsing interactive with filters and a cart that
> feels instant, while quietly logging structured events in the cloud. In the lab
> you’ll build exactly that for your own project.”

---

## Common student questions — quick answers

**“Why not fetch everything and store it in a normal JavaScript file?”**
That is still static and requires a redeploy for every change; a live API
separates the catalog from the page and serves only what is needed.

**“Why localStorage and not cookies or a database?”**
`localStorage` is a simple browser notebook — perfect for a fallback snapshot. A
database is the shared source of truth on the server later.

**“What does 500 mean?”**
The server itself reports it failed while processing the request. Our frontend
must treat it like any other failure and fall back to cache.

**“Why 3 seconds?”**
Short enough that users don’t wait forever, long enough for normal requests.
The lab fixes 3s for consistency.

**“Should the cart be saved on the server?”**
Not in this lesson. Today the cart is client-side UI state; every action logs an
event so we can observe it. Later days introduce persistence/checkout.

**“What if the user has never loaded the site before and is offline?”**
There is no cache yet, so show a friendly error message and a Retry button —
never a blank or crashed page.

**“Why fire-and-forget for cart events?”**
Because the customer’s UI must feel instant and keep working even if logging is
slow or fails.

---

## 30-second recap (say if short on time)

> “When the kitchen fails, show the backup menu instantly from localStorage with
> a red Retry banner. Simulate failure with `?fail=true` to prove it. Filter
> pills narrow categories instantly. The cart updates at 0ms and logs every
> action as structured JSON to the backend. And everything — names, currency,
> categories, design — follows the student’s `PROJECT.md` and reference design
> blueprint. That’s Day 04–05.”

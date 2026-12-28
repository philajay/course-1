# Day 04 Lecture — Making an App Reliable and Interactive

> **Who this is for:** complete beginners, no technical background needed.
> **Time:** about 15–20 minutes to read.
> **Goal:** understand why a live app must survive network/server failures, how
> a cart and event logs work, and what you will build in the Day 04–05 lab.

---

## 1. The Problem: What If the Kitchen Stops Answering?

On Day 02–03, you built a live catalog. The page asks the backend API for
`{{EntityPlural}}`, and shows results. That works great — **when everything is
online and healthy**.

But real life is messy. Imagine:

- A customer is on a train with weak mobile signal → the request never answers.
- The cloud kitchen is briefly down or returns an error (`500`).
- The owner opens the site while the backend is slow → the page waits, waits…
- Or a customer likes three items and wants to keep them together, change
  quantities, and see the total before deciding.

Two big problems appear:

1. **Fragility:** If the API fails or the network drops, the page can go blank or
   show an ugly error. A blank screen makes users leave.
2. **Passive experience:** A catalog you can only look at is not enough. Users
   want to pick items, adjust quantities, see a running total, and the business
   wants a record of what people are doing.

```mermaid
flowchart LR
    P1["Fragility:<br/>network or API failure can<br/>leave a blank / broken page"]
    P2["Passive experience:<br/>browse-only catalog<br/>no cart, no action visibility"]
```

Before we design fixes, let's look carefully at **how an API request can fail**.

---

## 2. How Can the API Fail?

A normal request travels from the page, over the network, to the backend API,
which reads the catalog and sends items back.

```mermaid
flowchart LR
    Browser["Browser page"] -->|"GET /api/items?q=..."| Network["Network"]
    Network -->|"request"| API["Backend API"]
    API --> Catalog["Catalog source"]
    Catalog --> API
    API -->|"JSON response"| Network
    Network --> Browser
```

Now here are the common ways that request can fail:

```mermaid
flowchart TD
    A["Page asks the API for {{EntityPlural}}"] --> B{"What happens?"}
    B -->|"Works normally"| OK["200 OK<br/>fresh items arrive"]
    B -->|"Offline / no network"| OFF["Request never reaches the server<br/>No response at all"]
    B -->|"Server is slow (>3s)"| SLOW["Page waits, and waits...<br/>No answer in time"]
    B -->|"Server error (500)"| ERR["Server replies with an error status<br/>API failed"]
```

What can the user see because of each failure?

- **Offline / weak signal:** the request never reaches the server; no response
  comes back. The page may spin forever or break.
- **Slow server:** the request is sent but takes too long. What is a reasonable
  time to wait? What should the page do while waiting?
- **API error (for example 500):** the server did reply, but with an error
  status. The catalog was not returned. (Later, when login exists, `401
  Unauthorized` is another example of a server error response.)
- **Result for the user:** blank content, endless spinner, or an ugly error
  message — and they do not know whether to retry or leave.

Now that we know what can go wrong, let's design the safety net.

---

## 3. The Suggestion: Cache the Last Good Catalog

Remember our restaurant analogy?

- **Frontend** = dining room
- **Backend API** = waiter/kitchen
- **Catalog source** = pantry/recipe book

How does a prepared restaurant survive a kitchen hiccup? It keeps a **backup
menu** on the table.

- **Cache** = a **backup menu** kept on the table. If the kitchen can’t answer
  right now, guests can still read the last known menu instead of staring at an
  empty table.
- **Snapshot** = the saved catalog at one moment — like a photo of today’s menu.
- **localStorage** = a small notebook inside the browser that survives page
  reloads. That is where the snapshot lives.
- **Timeout** = the waiter promises: “If the kitchen doesn’t answer in **3
  seconds**, I’ll stop waiting and tell you it’s delayed.” We use a browser tool
  called **AbortController** to cancel the waiting request.
- **Retry** = let the user ask again when they are ready.

```mermaid
flowchart TB
    subgraph Browser["Browser (phone / laptop)"]
        UI["Frontend UI<br/>catalog + 'Live updates paused' banner"]
        CACHE["localStorage<br/>last good catalog snapshot"]
    end

    subgraph Cloud["Firebase (Blaze plan)"]
        API["Functions API<br/>GET /api/items"]
    end

    SRC["Project catalog source<br/>local seed JSON or API"]

    UI <--> CACHE
    UI -->|"GET /api/items<br/>(3s timeout)"| API
    API --> SRC
    SRC --> API
    API -->|"items JSON"| UI
```

> **In plain English:** if the live kitchen fails, show the backup menu
> instantly and tell the guest “Live updates paused” with a Retry button.

We will also add **interactivity** — category filter pills, a cart drawer, and
cart event logs — after the resilience flow.

---

## 4. Plain-English Glossary (New Words Today)

| Word | Plain meaning | Restaurant analogy |
| --- | --- | --- |
| Cache | A saved copy kept nearby so you don’t need to fetch again | Backup menu on the table |
| Snapshot | The saved catalog data at one moment | A photo of today’s menu |
| localStorage | A small notebook inside the browser that survives page reloads | Notes kept in the dining room |
| Offline | No internet connection | Phone line is dead |
| Timeout | Stop waiting after a set time | Waiter gives up after 3 seconds |
| AbortController | Browser tool that cancels a request | Waiter cancels the kitchen order |
| 500 error | Server failed to do its job | Kitchen says “we broke something” |
| Retry | Try the request again | Send the waiter back to the kitchen |
| Degraded mode | App still works in a limited way when live data fails | Serving the backup menu |
| Filter pill | Rounded button that filters items by category | “Show only Beach tours” sign |
| Cart drawer | Side panel collecting chosen items | Guest’s tray |
| State | The current values the UI remembers (items, cart, banner, loading) | What’s happening right now |
| Event | A record of something that happened (`add`, `remove`) | Waiter’s note |
| POST | A request that sends new info **to** the server | Handing an order slip to the waiter |
| Structured log | A machine-readable JSON log line | Standard order slip with boxes |
| Fire-and-forget | Send the event without blocking the UI waiting for reply | Dropping note in tray as you keep walking |

---

## 5. Cache-First Flow, Step by Step

```mermaid
sequenceDiagram
    actor User as Visitor
    participant UI as Frontend
    participant Cache as localStorage
    participant API as Backend API

    User->>UI: opens the site
    UI->>Cache: read last good snapshot
    Cache-->>UI: saved items (if any)
    UI-->>User: show saved items immediately (<15ms)
    UI->>API: GET /api/items (with 3s timeout)

    alt API answers OK
        API-->>UI: fresh items JSON
        UI->>Cache: save fresh snapshot
        UI-->>User: update items, hide banner
    else Offline / timeout / 500
        UI-->>User: keep cached items, show red banner + Retry
    end

    User->>UI: taps Retry
    UI->>API: GET /api/items again
```

**Why <15ms?** Reading a saved snapshot from the browser’s own memory/notebook
is nearly instant. Users see a useful page right away instead of a spinner or
blank screen.

**Why keep the red banner?** Honesty matters. The cached menu might be slightly
old, so we tell the user “Live updates paused” and give them a Retry button.

**Rules that keep it safe**

- Never show a blank screen if you have a cached snapshot.
- Never let an error escape as an uncaught browser error.
- If there is no cache yet, show a friendly message and Retry — still no crash.
- When network returns and Retry succeeds, replace cache and hide the banner.

---

## 6. `?fail=true`: Safe Failure Practice

How do you practice a failure without unplugging the internet? We add a switch
to the API: `GET /api/items?fail=true`.

```mermaid
flowchart LR
    N["Normal request<br/>/api/items?q=bali"] --> OK["200 OK<br/>returns catalog items"]
    F["Simulated failure<br/>/api/items?fail=true"] --> E["500 error<br/>JSON error message"]
```

This simulator lets you prove the fallback works on any device, including the
live URL. It also makes the frontend’s error path testable:

1. Load the live site once with the API working → snapshot gets cached.
2. Open `/api/items?fail=true` in the browser → see the 500.
3. Make the frontend request fail (use the switch or DevTools Offline) → cached
   items stay visible + red Retry banner appears.
4. Clear/fix the failure and tap Retry → live data returns.

---

## 7. Interactivity: Filter Pills and the Cart Drawer

### Category filter pills

Instead of scrolling through everything, users can tap a pill:

```text
[ All ]  [ {{Category 1}} ]  [ {{Category 2}} ]  [ {{Category 3}} ]
```

Tapping a pill filters the visible `{{EntityPlural}}` instantly in the browser.
No page reload, no extra network request needed.

### Cart drawer

A **slide-out drawer** is like a tray that slides in from the side:

```mermaid
flowchart LR
    A["User taps Add"] --> B["UI updates instantly<br/>0ms"]
    B --> C["Drawer shows item"]
    C --> D["User taps + or −"]
    D --> E["Quantity + subtotal recalculated"]
    E --> F["Subtotal shown in<br/>{{CurrencyLocale}}"]
```

Key points:

- **Instant (0ms) UI:** do not wait for the server before showing the item in
  the cart. Update the screen right away, then send the log/event in the
  background.
- **Quantity math:** each line has `price × quantity`; the **subtotal** is the
  sum of all lines, formatted in `{{CurrencyLocale}}` (for example `$1,798`).
- **Empty state:** when the cart is empty, show a friendly “Your {{CartLabel}}
  is empty” message.
- **Labels follow your project:** for a tours project, “Add to cart” might become
  “Add to trip” and Cart might be “Trip plan” (stored as `{{CartLabel}}` in the
  plan). The mechanics stay the same.

---

## 8. Cart Events and Live Logs

Every cart action also tells the backend what happened. We send:

```text
POST /api/cart-events
```

with a small **JSON** body, for example:

```json
{
  "action": "add",
  "itemId": 12,
  "title": "Bali Beach Escape",
  "price": 899,
  "quantity": 2,
  "subtotal": 1798,
  "timestamp": "2026-01-01T10:00:00.000Z"
}
```

The backend writes one **structured JSON log line** per event.

```mermaid
sequenceDiagram
    actor User as Visitor
    participant UI as Frontend
    participant API as Backend API
    participant Log as Cloud Functions logs

    User->>UI: taps Add (0ms UI update)
    UI--)API: POST /api/cart-events<br/>fire-and-forget
    API->>API: validate payload
    API->>Log: console.log(JSON.stringify(event))
    API-->>UI: 200/202 { ok: true }
    Note over UI: UI never blocks on this request
```

**Why events/logs?**

- **Visibility:** the business can see what people add/remove in real time.
- **Debugging:** when something feels wrong (“why did the cart clear?”), logs
  tell the story.
- **Foundation for later days:** checkout, orders, and real-time dispatcher
  notifications will grow from this event idea.

**Important scope rule:** cart logging is **fire-and-forget**. The UI updates
locally at 0ms and does not wait for the cart-event request. Cart API failure
handling — retry, offline queue, conflict recovery, persistence — is **not**
implemented today and is intentionally left for the student to add later.

**What counts as an action?** `add`, `increment` (tap +), `decrement` (tap −),
`remove`, and `clear`. Each sends one event with the current quantity and
subtotal.

---

## 9. Keeping It Project-Specific and On-Design

This guide is a template. Everything must fit `{{StoreName}}`:

- Use `{{EntityPlural}}`, `{{Categories}}`, `{{CurrencyLocale}}`,
  `{{CatalogSource}}`, and `{{SampleSearchTerm}}` from `PROJECT.md`.
- A travel project must show tours, not random phone products.
- Follow `design/UI_REFERENCE.md` for how filter pills, cards, and the drawer
  should look and move.
- If you need a fresh look at the reference website, Playwright (installed if
  missing) captures mobile and desktop screenshots; we replicate layout/visual
  patterns with our own brand and content, never copying third-party logos,
  trademarks, text, or images.

---

## 10. Build → Test → Deploy → Prove

```mermaid
flowchart LR
    A["Update backend<br/>fail switch + cart events"] --> B["Update frontend<br/>cache + banner + pills + drawer"]
    B --> C["Build frontend<br/>npm run build"]
    C --> D["Deploy<br/>firebase deploy --only functions,hosting"]
    D --> E["Proof on live URL + phone"]
```

A successful deploy is not proof. Your proof must show:

1. **Domain relevance:** only `{{StoreName}}`'s `{{EntityPlural}}` appear.
2. **Offline/failure fallback:** cached items render in <15ms with the red
   “Live updates paused” banner and a working Retry.
3. **Simulated failure:** `/api/items?fail=true` returns 500 and the UI keeps the
   cached list visible.
4. **Filters:** tapping a category pill filters the items immediately.
5. **Cart:** add, +/− change quantity and subtotal instantly (0ms).
6. **Logs:** structured `POST /api/cart-events` JSON appears live in Cloud logs
   while you shop on a phone.
7. **No uncaught console errors** anywhere in these flows.

---

## 11. Mini-Check: Can You Explain These?

Try each in one plain sentence:

- [ ] What are the ways an API request can fail?
- [ ] Why a working live app can still show a blank screen
- [ ] What a cached snapshot is and where it lives
- [ ] Why we use a 3-second timeout and `AbortController`
- [ ] What `?fail=true` lets us test
- [ ] Why the UI shows a “Live updates paused” banner instead of hiding the cache
- [ ] What a category filter pill does
- [ ] How the cart drawer updates at 0ms
- [ ] What `POST /api/cart-events` sends and where it is recorded
- [ ] Which failures are covered by resilience today (catalog API only)
- [ ] What cart failure handling is intentionally left for a later update

If any answer feels fuzzy, re-read that section before starting the lab.

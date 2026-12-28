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

We need two upgrades:

- **Resilience:** remember the last good catalog and keep showing it instantly,
  with a clear “Live updates paused” notice and a Retry button.
- **Interactivity + visibility:** category filter pills, a slide-out cart, and
  live event logs that record cart actions.

```mermaid
flowchart LR
    subgraph Problem["Two gaps after Day 02–03"]
        P1["Network or server fails<br/>→ blank / broken page"]
        P2["Catalog is browse-only<br/>→ no cart, no action visibility"]
    end
    P1 --> S1["Solution 1: Cache + timeout<br/>+ Retry banner"]
    P2 --> S2["Solution 2: Filter pills +<br/>Cart Drawer + event logs"]
```

---

## 2. The Big Picture: A More Prepared Restaurant

Remember our restaurant analogy?

- **Frontend** = dining room
- **Backend API** = waiter/kitchen
- **Catalog source** = pantry/recipe book

Today we add three new ideas:

- **Cache** = a **backup menu** kept on the table. If the kitchen can’t answer
  right now, guests can still read the last known menu instead of staring at an
  empty table.
- **Timeout** = the waiter promises: “If the kitchen doesn’t answer in **3
  seconds**, I’ll stop waiting and tell you it’s delayed.” We use a tool called
  **AbortController** to cancel the waiting request.
- **Cart & events** = a **tray** where guests collect items, plus a **notepad**
  where the waiter writes each action (`added item`, `removed item`) into the
  kitchen log.

```mermaid
flowchart TB
    subgraph Browser["Browser (phone / laptop)"]
        UI["Frontend UI<br/>filters + cart drawer + banner"]
        CACHE["localStorage<br/>last good catalog snapshot"]
    end

    subgraph Cloud["Firebase (Blaze plan)"]
        API["Functions API<br/>GET /api/items • POST /api/cart-events"]
        LOGS["Cloud Functions logs<br/>structured JSON events"]
    end

    SRC["Project catalog source<br/>local seed JSON or API"]

    UI <--> CACHE
    UI -->|"GET /api/items"| API
    API --> SRC
    SRC --> API
    API -->|"items JSON"| UI
    UI -.->|"best-effort POST /api/cart-events"| API
    API --> LOGS
```

---

## 3. Plain-English Glossary (New Words Today)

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

## 4. Resilience: Showing the Backup Menu Instantly

### The three ways a request can fail

```mermaid
flowchart TD
    A["Page asks for live {{EntityPlural}}"] --> B{"What happens?"}
    B -->|"Works normally"| OK["Show fresh items<br/>and save snapshot to localStorage"]
    B -->|"Offline / no network"| OFF["Keep cached snapshot visible<br/>show red 'Live updates paused' banner"]
    B -->|"Server is slow (>3s)"| TO["AbortController cancels request<br/>show cached snapshot + banner"]
    B -->|"Server returns 500 error"| ERR["Do not crash<br/>show cached snapshot + banner"]
    OFF --> R["User taps Retry → try again"]
    TO --> R
    ERR --> R
```

### Network error vs API failure (401/500)

A failed request is not always the same thing. Sometimes the request **never
reaches the server** (network error). Other times the request **does reach the
server**, and the server replies with an error status such as **401** or **500**.

```mermaid
flowchart TD
    Start["Frontend sends request<br/>GET /api/items?q=..."] --> Reach{"Does the request<br/>reach the server?"}

    Reach -->|"No: offline, DNS failure,<br/>connection refused"| NET["Network error<br/>No HTTP response<br/>Server logs show nothing"]
    NET --> NETUI["Show cached snapshot +<br/>'Live updates paused'<br/>+ Retry button"]

    Reach -->|"Yes"| Reply{"API replies with<br/>HTTP status"}
    Reply -->|"200 OK"| OK["Fresh JSON items<br/>Update UI + save snapshot"]
    Reply -->|"401 Unauthorized"| AUTH["Server replied:<br/>authentication/session problem"]
    AUTH --> AUTHUI["Do not treat as offline:<br/>prompt sign-in or refresh session;<br/>keep cached view if available"]
    Reply -->|"500 Server Error"| SRV["Server replied:<br/>API failed internally"]
    SRV --> SRVUI["Show cached snapshot +<br/>'Live updates paused'<br/>+ Retry button"]

    Start -.->|"Client timeout after 3s<br/>(AbortController cancels waiting)"| TMO["No completed response<br/>treat as unavailable"]
    TMO --> NETUI
```

**How to tell them apart**

- **Request never reaches the server (network error):** the browser gets a
  network failure (offline, DNS failure, connection refused, or the client
  cancels on timeout). There is **no HTTP response/status** to inspect, and the
  server logs show nothing for that request. Show the cached snapshot + “Live
  updates paused” + Retry.
- **Request reaches the server, API replies 401 or 500:** the HTTP response
  exists; `response.ok` is false and `response.status` tells us what happened.
  - **401 Unauthorized:** the API says the user/session is not authenticated
    (login/security comes in later days). Do not blindly retry as if it were a
    network outage; prompt sign-in/session refresh and keep cached content if
    safe.
  - **500 Server Error:** the API itself failed. Keep the cached snapshot,
    show the red banner, and let the user Retry. Our `?fail=true` switch creates
    this exact case on purpose.

```mermaid
sequenceDiagram
    actor User as Visitor
    participant UI as Frontend
    participant Net as Network
    participant API as Backend API

    rect rgb(255, 235, 235)
        User->>UI: opens site
        UI->>Net: GET /api/items
        Net-->>UI: network error — never reached API
        Note over UI,API: No server log; UI shows cache + banner + Retry
    end

    rect rgb(255, 245, 220)
        User->>UI: opens site (again)
        UI->>API: GET /api/items
        API-->>UI: 500 Internal Server Error
        Note over UI,API: API replied with error status; UI shows cache + banner + Retry
    end

    rect rgb(235, 245, 255)
        User->>UI: opens site (again)
        UI->>API: GET /api/items
        API-->>UI: 401 Unauthorized
        Note over UI,API: API replied: authentication problem; prompt sign-in / refresh session
    end
```

### Cache-first flow, step by step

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

## 5. `?fail=true`: Safe Failure Practice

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

## 6. Interactivity: Filter Pills and the Cart Drawer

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

## 7. Cart Events and Live Logs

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

**Important UX rule:** cart logging is **fire-and-forget**. If the log request
fails, the customer must still be able to add and change items normally; catch
errors cleanly so there are no uncaught console errors.

**What counts as an action?** `add`, `increment` (tap +), `decrement` (tap −),
`remove`, and `clear`. Each sends one event with the current quantity and
subtotal.

---

## 8. Keeping It Project-Specific and On-Design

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

## 9. Build → Test → Deploy → Prove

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

## 10. Mini-Check: Can You Explain These?

Try each in one plain sentence:

- [ ] Why a working live app can still show a blank screen
- [ ] What a cached snapshot is and where it lives
- [ ] Why we use a 3-second timeout and `AbortController`
- [ ] What `?fail=true` lets us test
- [ ] Why the UI shows a “Live updates paused” banner instead of hiding the cache
- [ ] What a category filter pill does
- [ ] How the cart drawer updates at 0ms
- [ ] What `POST /api/cart-events` sends and where it is recorded
- [ ] Why cart event failures must not break the shopping UI

If any answer feels fuzzy, re-read that section before starting the lab.

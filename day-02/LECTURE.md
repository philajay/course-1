# Day 02 Lecture — From a Static Page to a Living App

> **Who this is for:** complete beginners, no technical background needed.
> **Time:** about 15–20 minutes to read.
> **Goal:** understand the words and moving parts you will use in the Day 02
> lab before you touch any code.

---

## 1. The Problem: Why a Static Page Is Not Enough

Meet the owner of **Tours and Travels**. On Day 1, you made a nice-looking static
page. Everything is already written into that page: tour names, prices, photo
links, categories.

Now imagine the first week of real business:

- A tour price changes.
- Two tours sell out; one gets new seats.
- The owner adds 20 new tours.
- A customer wants to search for **“bali”**.

With a static page, every one of those needs creates a problem:

1. **Every catalog change needs a developer and a redeploy.** To change a price,
   someone edits the page code, rebuilds, and deploys again. The business owner
   cannot simply update their catalog.
2. **The page gets heavy.** If all 30+ tours must be inside the page, every
   visitor downloads all of them. With hundreds of tours, phones would slow
   down.
3. **Search is limited to what was baked into the page.** Every visitor would
   download the entire catalog just to search a few items.
4. **Different devices can drift.** A phone, a laptop, and a second page can
   hold different stale copies. There is no single live source of truth.
5. **Some jobs need privacy and safety.** Passwords, admin actions, and price
   calculations should not happen in code that anyone can read in the browser.

**Pause and think:** if a price changes 5 times today, what *should* happen?
Ideally, someone updates **one catalog entry once**, and the next visitor sees
the new price — without rebuilding the page.

We need a helper that sits between the page and the catalog. The page should be
able to **ask for exactly what it needs**, and the helper fetches/searches the
real catalog and answers. That helper is an **API**.

```mermaid
flowchart LR
    subgraph Old["Without an API: static page"]
        A["Catalog data written<br/>inside the page"] --> B["Change a price?<br/>edit page → rebuild → deploy"]
        A --> C["30+ items?<br/>whole catalog in every page load"]
    end

    Old --> P["Problem:<br/>slow changes, heavy pages,<br/>stale copies on different devices"]
    P --> S["Solution:<br/>a live API between the page and the catalog"]
    S --> R["Page asks:<br/>GET /api/items?q=bali<br/>and gets only matching tours"]
    S --> T["Catalog changes without<br/>rewriting the page"]
```

**Why an API is the right solution:**

- **One doorway:** the page asks `/api/items?q=bali`; it does not need to know
  where or how the catalog is stored.
- **Only what is needed:** the backend filters the catalog and returns just the
  matching items as clean JSON, so the page stays small and fast.
- **Separate jobs:** the frontend handles what people see; the backend handles
  data and rules. You can change the catalog source later without rebuilding the
  whole page.
- **One source for everyone:** phones, laptops, and future features all ask the
  same API and see the same data.
- **Safer:** the backend can keep secrets/credentials private and validate
  actions; the browser only receives safe results.
- **Ready for later days:** cart, checkout, login, and admin features all build
  on this same API idea.

In Day 02, we make this real with one endpoint:
`GET /api/items?q=<search term>`. Later days replace the sample catalog with a
real database, but the page still asks the same kind of API.

---

## 2. The Big Picture: A Website Is Like a Restaurant

Imagine opening a small restaurant.

- **Frontend** = the **dining room and menu** that customers see and touch.
- **Backend** = the **kitchen**. Customers do not walk into the kitchen; they
  send an order from the dining room.
- **API** = the **waiter / order counter** that carries requests between the
  dining room and the kitchen.
- **Catalog data** = the **pantry / recipe book** where the kitchen gets items.
- **Hosting** = the **building’s public address** on the internet.
- **Cloud Function** = a **cloud kitchen** that wakes up only when an order
  arrives and sleeps when nobody needs it.

```mermaid
flowchart LR
    U["Visitor on phone or laptop"] --> F["Frontend<br/>what people see"]
    F -->|"asks for data<br/>GET /api/items?q=bali"| A["API<br/>waiter"]
    A --> B["Backend logic<br/>kitchen"]
    B --> D["Catalog data<br/>pantry / recipe book"]
    D --> B
    B --> A
    A -->|"JSON response"| F
```

> **In plain English:** Today we replace a paper menu (hardcoded page) with a
> real kitchen that can fetch live items from a catalog and send them back to
> the page.

---

## 3. Plain-English Glossary

| Word | Plain meaning | Restaurant analogy |
| --- | --- | --- |
| Frontend | The part of the app people see and click | Dining room + menu |
| Backend | The part that does work behind the scenes | Kitchen |
| API | A way for two programs to talk to each other | Waiter / order counter |
| Request | A message asking for something | “One plate of pasta, please” |
| Response | The answer sent back | The plate of pasta |
| Endpoint | A specific address for one job | Specific counter: “orders here” |
| JSON | A simple text format for structured data | Printed order slip |
| Query parameter | Extra detail attached to a web address, after `?` | Note on the order: “no onions” |
| Express | A popular tool for writing a backend in JavaScript | Kitchen workflow |
| Function (Cloud Function) | Backend code that runs on demand in the cloud | Cloud kitchen that wakes up on orders |
| Deploy | Publish code so anyone can use it | Open the restaurant to the public |
| Build | Convert source files into files browsers can run | Prep ingredients before service |
| Debounce | Wait until typing pauses before acting | Waiter waits 0.3 seconds before running to the kitchen |
| Hosting | The public web address that serves the frontend | Restaurant address |
| Rewrite | Send a path to a different destination | “All kitchen orders go through this side door” |
| CORS | Browser rule about whether one address can call another | Security check at the door |
| Cold start | First request after a quiet period takes a little longer | Waking up the kitchen |
| Blaze plan | Firebase’s paid-as-you-go plan | Utilities plan needed to run the cloud kitchen |

---

## 4. What We Are Building Today

On Day 1 you made a single static page: it looked nice, but everything was
already written into the page.

Today we add a **live catalog**:

```mermaid
flowchart TB
    subgraph Browser["Browser on phone / laptop"]
        UI["Frontend<br/>Vite + React + Tailwind<br/>built into frontend/dist"]
    end

    subgraph Firebase["Firebase project (Blaze plan)"]
        H["Firebase Hosting<br/>public website"]
        FN["Cloud Function named 'api'<br/>Express app: GET /api/items?q="]
        RW["Rewrite rule:<br/>/api/** goes to 'api'"]
    end

    subgraph Data["Your project catalog"]
        SRC["Catalog source<br/>local seed JSON or external API"]
    end

    UI -->|"load the page"| H
    UI -->|"search: /api/items?q=..."| RW
    RW --> FN
    FN --> SRC
    SRC --> FN
    FN -->|"JSON items"| UI
```

**Key idea:** your website still lives at one address. Requests to `/api/...`
are quietly sent to your backend Function, so the browser never has to call a
different address (which avoids a common browser security issue called CORS).

---

## 5. Your Project Is the Blueprint

Every project is different. The Day 02 guide is a **template**, not a fixed
e-commerce recipe.

Before building, the agent reads `PROJECT.md` and asks only the missing details:

- **Store name / tagline** — what appears in the header and page title.
- **Currency / locale** — how prices are shown.
- **Catalog entity** — what one item is called: product, tour, package, course…
- **Catalog data source** — local seed JSON or an external API.
- **Categories** — the groups your items belong to.
- **Sample search term** — a real word your users would type.
- **Reference website** — a site whose layout/visual style we study and adapt
  with your own branding and content.

The API uses one stable shape for an item, but each field is a **slot** whose
meaning follows your project:

| Field | Meaning in a shop | Meaning in a travel project |
| --- | --- | --- |
| `id` | Product number | Tour number |
| `title` | Product name | Tour/package name |
| `price` | Price | Package price |
| `category` | Product category | Travel theme (Beach, Adventure, City) |
| `thumbnail` | Product photo URL | Destination/tour photo URL |
| `stock` | How many are available | Available seats / availability |

> **In plain English:** the plumbing stays the same, while the contents fit
> your project. A travel app must not show random phone products.

---

## 6. Piece 1: Vite + React + Tailwind (The Frontend)

Think of building a page with LEGO blocks:

- **React** lets us build reusable blocks: `Header`, `SearchBar`, `Card`, etc.
- **Vite** is the tool that assembles those blocks into files a browser can run
  (`frontend/dist`). It also gives you a fast local preview while working.
- **Tailwind** is a box of pre-made style utilities (colors, spacing, rounded
  corners) so we can match a design quickly.

```mermaid
flowchart LR
    S["Source code<br/>frontend/src/*.jsx"] --> V["Vite build<br/>npm run build"]
    V --> D["frontend/dist<br/>HTML + CSS + JS files"]
    D --> H["Firebase Hosting<br/>serves these files to visitors"]
```

The browser only ever receives the **built** files, never your raw source code.

---

## 7. Piece 2: Express API and Search (The Waiter)

When a visitor types a search word, the frontend asks the backend:

```text
GET /api/items?q=bali
```

- `/api/items` is the **endpoint** (which job).
- `?q=bali` is a **query parameter** (the search word).
- The backend filters the catalog and sends back **JSON**, like:

```json
{
  "items": [
    {
      "id": 1,
      "title": "Bali Beach Escape",
      "price": 899,
      "category": "Beach",
      "thumbnail": "https://example.com/bali.jpg",
      "stock": 12
    }
  ],
  "total": 1,
  "query": "bali"
}
```

**Express** is the tool that lets us say “when someone requests `/api/items`,
run this code.” The code is written once and reused for every search.

---

## 8. Debounce: Wait for the Typing to Pause

Imagine the waiter ran to the kitchen after every single letter you typed.

- Typing `bali` = 4 letters = 4 kitchen trips.
- Most of those trips are wasted while you are still typing.

**Debounce** means: wait until typing stops for **300 milliseconds**
(about 0.3 seconds), then send **one** request.

```mermaid
sequenceDiagram
    actor User as Visitor
    participant Box as Search box
    participant Timer as 300ms timer
    participant API as Backend API

    User->>Box: types "b"
    Box->>Timer: restart timer
    User->>Box: types "a"
    Box->>Timer: restart timer
    User->>Box: types "l"
    Box->>Timer: restart timer
    User->>Box: types "i"
    Box->>Timer: restart timer
    Note over User,Box: user pauses typing
    Timer-->>API: after 300ms, send one request<br/>GET /api/items?q=bali
    API-->>Box: returns matching items
    Box-->>User: shows results
```

You can prove this in the lab with the browser’s **Network** tab: type slowly
and see **one** request instead of one per keystroke.

---

## 9. Piece 3: Firebase Hosting + Cloud Functions

- **Firebase Hosting** stores and serves your frontend files at a public HTTPS
  address, like `https://your-project.web.app`.
- **Cloud Functions (2nd Gen)** runs your Express backend in Google’s cloud.
  You do not manage a server; Google starts it when a request arrives and stops
  it when idle.
- **Rewrite rule**: in `firebase.json`, `/api/**` is sent to the Function named
  `api`.

```mermaid
flowchart LR
    B["Browser"] -->|"/ (website files)"| H["Firebase Hosting"]
    B -->|"/api/items?q=bali"| H
    H -->|"rewrite /api/**"| F["Cloud Function 'api'"]
    F -->|"read/search catalog"| D["Catalog source"]
    D --> F
    F -->|"JSON"| H
    H --> B
```

**Why not call the Function directly?** Calling another address from a web page
can trigger browser security blocks (CORS). Keeping everything behind the same
website address is simpler for beginners and avoids that problem.

**Cold start:** the first request after a quiet period may take a moment while
the cloud kitchen wakes up. Later requests are fast.

**Blaze plan:** Functions deploys require Firebase’s Blaze plan. To keep costs
tiny, our Function is capped: it runs at most 2 instances, uses 256 MB memory,
and scales to 0 when idle.

---

## 10. Where Do the Items Come From?

You have two choices in `PROJECT.md`:

```mermaid
flowchart TD
    Q{"Do we have a reliable<br/>project catalog source?"}
    Q -->|"Yes: API"| A["Backend fetches from external API<br/>and maps results to item slots"]
    Q -->|"No / simple class project"| B["Create backend/data/catalog.json<br/>with 30+ project-domain items"]
    A --> R["GET /api/items?q= returns<br/>clean JSON items"]
    B --> R
```

- **External API:** good when it is stable and matches your project domain.
- **Local seed JSON (recommended default):** a file in `backend/data/` with 30+
  realistic items for your project. It is fast, free, offline-friendly, and
  always on-topic.

**Domain relevance rule:** whatever source you choose, the app’s results must
match your project. A tours project should search and show tours, not mobile
phones.

---

## 11. Replicating the Reference Website’s UI

If `PROJECT.md` has a reference website, we use it as a **design blueprint**.

- **Playwright** is a browser robot that opens a website, behaves like a real
  visitor, and takes screenshots at different screen sizes (phone and desktop).
- We record the layout, spacing, colors, typography, and component patterns in
  `design/UI_REFERENCE.md`.
- We recreate those **patterns** using our own brand name, text, images, and
  content — we never copy another company’s logo, text, or copyrighted assets.

```mermaid
flowchart LR
    R["Reference website"] --> P["Playwright browser robot<br/>screenshots at phone + desktop sizes"]
    P --> N["design/UI_REFERENCE.md<br/>layout, colors, fonts, components"]
    N --> F["Our frontend<br/>own brand + content, same layout feel"]
    F --> C["Compare local screenshots<br/>with reference and refine"]
```

If Playwright is not installed yet, the agent installs it in the project:

```bash
npm install
npx playwright install chromium
```

---

## 12. Build, Deploy, and Prove It Works

```mermaid
flowchart LR
    S1["Write source<br/>frontend/ + backend/"] --> S2["Build frontend<br/>npm run build"]
    S2 --> S3["Deploy<br/>firebase deploy --only functions,hosting"]
    S3 --> S4["Live URL<br/>Hosting + Functions"]
    S4 --> S5["Proof checks<br/>API JSON, search, debounce, phone load"]
```

The proof is the important part — we do not just trust that deploy worked:

1. Home page shows **your project’s** items.
2. `/api/items?q=<your search term>` returns clean JSON.
3. Edit backend item/query → deploy **Functions only** → live site updates
   without touching the frontend build.
4. Typing a search term fires **one** API call after 300ms.
5. Open the live URL on a phone over cellular data — no console errors.

---

## 13. What the Agent Does vs What You Do

```mermaid
flowchart TD
    A["You say: Start day 2"] --> B["Agent loads the Day 02 template guide"]
    B --> C{"Is PROJECT.md filled?"}
    C -->|"No"| D["Agent asks 2–3 simple questions<br/>and saves answers"]
    C -->|"Yes"| E["Agent reads your project details"]
    D --> E
    E --> F["Agent writes plans/day-02.md<br/>a plan customized for your project"]
    F --> G["You approve the plan"]
    G --> H["Agent builds + tests with you step by step"]
    H --> I["You deploy and complete proof checks"]
```

You do not need to memorise commands — the agent guides each step and confirms
before moving on. Your job is to answer the project questions and follow the
proof checks so we know everything truly works.

---

## 14. Mini-Check: Can You Explain These?

After reading, try saying each in one sentence without looking:

- [ ] Why a static page cannot easily handle a live catalog + search
- [ ] Frontend vs backend
- [ ] What an API request and response are
- [ ] What `?q=bali` means
- [ ] Why we debounce search input
- [ ] Why `/api/**` is rewritten to a Cloud Function
- [ ] What “deploy” does
- [ ] Why catalog items must match the project domain
- [ ] What Playwright is used for in this course

If any of these feel unclear, re-read that section before starting the lab — the
lab will make much more sense.

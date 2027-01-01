# Day 06 Lecture — Savepoints, Branches & Safe Experiments

> **Who this is for:** complete beginners, no technical background needed.
> **Time:** about 15–20 minutes to read.
> **Goal:** understand how Git saves versions of your app, how branches let you
> test risky ideas safely, and how a Preview URL protects your live site while
> you build the Free-Delivery progress bar and Flash Deals banner.

---

## 1. The Problem: Changes Can Break a Live App

Your {{StoreName}} app is live. Customers are using the catalog and
{{CartLabel}}.

Now you want to add new things:

- A **Free-Delivery progress bar** in the {{CartLabel}} drawer.
- A **Flash Deals countdown banner** for a short promotion.

Two worries appear:

1. **No undo:** If you edit files directly and a change breaks the app, how do
   you go back to the last working version?
2. **Risky experiments on live:** If you try a Flash Deals banner straight on
   the live app and it looks wrong, every user sees the mistake.

We need two safety tools:

- **Savepoints** — snapshots of your work you can return to.
- **A safe copy for experiments** — try changes away from the live app, then
  show them at a private URL before touching production.

In software, those tools are **Git commits** and **Git branches**.

```mermaid
flowchart LR
    P1["No undo<br/>one bad edit can break the app"] --> S1["Git commits<br/>savepoints you can return to"]
    P2["Risky feature<br/>on live site puts users at risk"] --> S2["Git branch + Preview URL<br/>test away from production"]
```

---

## 2. What Git Looks Like: The `main` Timeline and Branches

Git is a **timeline of savepoints**. The main timeline is called `main`.
Every dot on a line is a **commit** — a saved version of the project. From any
commit, you can start a **branch**: a side timeline for an experiment.

```mermaid
gitGraph
    commit id: "start"
    commit id: "day 2 catalog"
    commit id: "day 4 cache + cart"
    branch feature/flash-deals
    checkout feature/flash-deals
    commit id: "flash-deals banner"
    checkout main
    commit id: "free-delivery bar"
    branch feature/reviews
    checkout feature/reviews
    commit id: "reviews experiment"
    checkout main
```

> **How to read this:** time moves left to right. `main` is the stable
> timeline customers use. Each commit is a savepoint you can return to.
> Branches (`feature/flash-deals`, `feature/reviews`) split off from `main`
> without changing it. Later, a branch can be merged back into `main` when it
> is ready.

---

## 3. The Big Picture: A Restaurant with Savepoints

Think of your live app as a busy restaurant.

- **`main` branch** = the **live dining room** customers use every day.
- **Commit** = a **numbered recipe-book snapshot**: “this exact version of the
  kitchen worked.”
- **Staging area** = the **counter** where you place exactly the changes that
  will go into the next snapshot.
- **Branch** = a **parallel test kitchen** where you can try a new dish without
  touching the live dining room.
- **Preview Channel** = a **private tasting table** for the test-kitchen dish —
  a separate URL that only people with the link can see.
- **Production URL** = the main public restaurant. It stays untouched until you
  intentionally publish there.

```mermaid
flowchart TB
    subgraph Live["Production (main branch)"]
        MAIN["main commits<br/>working app"]
        PROD["Production URL<br/>public customers"]
    end

    subgraph Safe["Safe experiment"]
        BR["feature/{{FlashDealsChannel}}<br/>test branch"]
        PREV["Firebase Hosting Preview Channel<br/>/preview URL"]
    end

    SUB1["Free-Delivery progress bar<br/>committed on main"] --> MAIN
    MAIN --> PROD
    MAIN -->|"create branch"| BR
    BR -->|"deploy preview"| PREV
```

---

## 4. Plain-English Glossary

| Word | Plain meaning | Restaurant analogy |
| --- | --- | --- |
| Git | A tool that saves versions of your project | Recipe-book time machine |
| Repository (repo) | The project folder tracked by Git | The whole recipe book |
| Working Directory | The files you are editing right now | Prep table |
| Staging Area | Changes chosen for the next snapshot | Counter holding next recipe version |
| Commit | A saved snapshot with a message | Numbered page in the recipe book |
| `HEAD` | “You are here” pointer in Git history | Bookmark |
| Branch | A movable line of work/versions | Parallel test kitchen |
| `main` | The default main branch | Live dining room |
| `git switch` / `git checkout` | Move to another branch | Walk into the other kitchen |
| `git log` | List saved snapshots | Read recipe-book history |
| `git diff` | Show exact changes since last commit | Compare recipe versions line-by-line |
| `.gitignore` | Files Git should never track | “Do not copy” list |
| Preview Channel | A separate temporary live URL for a branch | Private tasting table |
| Progress bar | Visual fill showing how close you are to a goal | “Almost full tray” gauge |
| Countdown banner | Top strip showing time left in a deal | Limited-time menu sign |

---

## 5. Git Savepoints: The Three Zones

Think of your changes moving through three states: edited files → staged
changes → saved commit.

```mermaid
stateDiagram-v2
    [*] --> Working
    Working --> Staging: git add
    Staging --> Committed: git commit -m "message"
    Committed --> Working: edit files again

    state "Working Directory<br/>files you edited" as Working
    state "Staging Area<br/>changes chosen for next commit" as Staging
    state "Repository history<br/>saved snapshots" as Committed
```

> **How to read this:** `Working Directory` is your edits; `git add` moves the
> chosen changes into `Staging Area`; `git commit` locks them into
> `Repository history` as a savepoint. After a commit, you edit files again and
> the cycle repeats.

### Step-by-step story

1. **Edit files** → they change in the **Working Directory**.
2. **`git status`** → shows what changed and what is waiting.
3. **`git add`** → choose exactly which changes go into the next snapshot
   (**Staging Area**).
4. **`git commit -m "message"`** → seal them into the **Repository history** as
   a permanent savepoint.
5. **`git diff`** → review changes before committing; **`git log`** → see all
   savepoints.

**Why stage separately?** It lets you pick *which* changes belong together in a
snapshot. A clean commit tells a clear story: “this snapshot adds the
Free-Delivery progress bar.”

**Why `.gitignore`?** Some files must never be saved in Git:

- `node_modules/` (large downloaded packages — anyone can reinstall)
- `.firebaserc`, `.env*` (local project IDs / secrets)
- `.course/` (local downloaded guides/lectures/progress)
- `.firebase/`, `frontend/dist/` (local build/preview output)

```mermaid
flowchart LR
    subgraph Track["Tracked by Git"]
        SRC["frontend/src<br/>backend/server.js<br/>STACK.md, plans, design"]
    end
    subgraph Ignore["Ignored by .gitignore"]
        IGN["node_modules<br/>.env / .firebaserc<br/>.course / dist / .firebase"]
    end
```

---

## 6. Branching: A Safe Copy for Experiments

A **branch** is a movable pointer to a commit. `HEAD` points to the branch you
are currently on. The Git graph below shows the same project evolving on two
lines:

```mermaid
gitGraph
    commit id: "baseline v0.1"
    commit id: "free-delivery bar"
    branch feature/flash-deals
    checkout feature/flash-deals
    commit id: "flash-deals banner"
    checkout main
    checkout feature/flash-deals
```

> **How to read this:** each dot is a commit (savepoint). `main` moves on as you
> commit the Free-Delivery bar. When you create
> `feature/{{FlashDealsChannel}}`, a second line begins. Commits on the feature
> line do not change `main`. In your project the branch is
> `feature/{{FlashDealsChannel}}`.

### What happens when you switch branches?

- **`git switch -c feature/{{FlashDealsChannel}}`** → starts a new branch from
  your current commit and moves `HEAD` there.
- You edit files and commit the Flash Deals banner on that branch.
- **`git switch main`** → your files return to the `main` snapshot. The banner
  disappears — but it is **not lost**: it still lives on the feature branch.
- **`git switch feature/{{FlashDealsChannel}}`** → the banner returns.

**Why is this safe?** Production still serves what is on `main`. Your
experiment lives on the branch; if it goes wrong, `main` is unaffected.

---

## 7. Preview URL: Showing the Branch Without Touching Production

Building the branch locally is useful, but how do you show it on a real phone?

Firebase Hosting **Preview Channels** create a separate temporary URL for your
branch build. Watch the order of events:

```mermaid
sequenceDiagram
    actor Dev as Student
    participant Git as Git branches
    participant H as Firebase Hosting
    participant Prod as Production URL
    participant Prev as Preview URL
    participant Phone as Phone / laptop

    Note over Git: main = stable production app
    Dev->>Git: build main + firebase deploy --only hosting
    Git->>H: publish main build
    H-->>Prod: update production site
    Prod-->>Phone: customers see normal app

    Dev->>Git: git switch feature/{{FlashDealsChannel}}
    Dev->>H: build branch + hosting:channel:deploy {{FlashDealsChannel}}
    H-->>Prev: publish branch build
    Prev-->>Phone: you test Flash Deals safely

    Note over Prod,Phone: Production URL stays unchanged
```

> **How to read this:** production is updated only from `main`. The branch
> build goes to a separate Preview URL, so customers keep seeing the stable
> production app while you test the Flash Deals banner.

- `firebase deploy --only hosting` publishes the **main** production site.
- `firebase hosting:channel:deploy {{FlashDealsChannel}}` publishes a **preview
  URL** for the branch.
- Production customers never see the branch experiment unless you later merge
  and deploy `main`.

**Today, do not merge the branch yet.** Merge conflict/undo practice comes on
Day 08.

---

## 8. Feature 1: Free-Delivery Progress Bar + Savings Breakdown

In the {{CartLabel}} drawer, show a **progress bar** toward free delivery.

The math is simple:

- Subtotal = sum of `price × quantity` in the {{CartLabel}}.
- Goal = `{{FreeDeliveryThreshold}}` (for example ₹499, formatted in
  {{CurrencyLocale}}).
- Progress = `min(subtotal / {{FreeDeliveryThreshold}}, 100%)`.

Example: if the threshold is ₹499:

- Subtotal ₹200 → about 40% filled → “Add ₹299 more for free delivery”
- Subtotal ₹499 or more → 100% filled → “Free delivery unlocked”

Also show a **savings breakdown** (for example item savings and delivery
savings) clearly formatted in {{CurrencyLocale}}.

```mermaid
flowchart LR
    A["Cart subtotal"] --> B{"Subtotal >= {{FreeDeliveryThreshold}}?"}
    B -->|"No"| C["Show partial progress bar<br/>'Add X more for free delivery'"]
    B -->|"Yes"| D["Show 100% bar<br/>'Free delivery unlocked'"]
    C --> E["Show savings breakdown"]
    D --> E
```

This is a **frontend-only UI addition** (no backend API change today), commit it
on `main`, deploy Hosting, and verify on a phone.

---

## 9. Feature 2: Flash Deals Countdown Banner (On a Branch)

On the feature branch, add a small **top banner** with a live countdown:

- Sits at the top of the {{StoreName}} page.
- Shows a deal message and `HH:MM:SS` countdown updating every second.
- Matches `design/UI_REFERENCE.md` visual patterns with our own brand/content.
- Must not break the catalog, {{CartLabel}}, or search.

Because this banner is a **promotion experiment**, build it on
`feature/{{FlashDealsChannel}}`, commit it there, and deploy only to the preview
channel. Production `main` stays as it was.

```mermaid
sequenceDiagram
    actor Dev as Student
    participant G as Git
    participant H as Firebase Hosting
    participant Phone as Phone browser

    Dev->>G: commit baseline v0.1 on main
    Dev->>G: commit Free-Delivery bar on main
    Dev->>H: firebase deploy --only hosting
    H-->>Phone: production URL shows progress bar
    Dev->>G: git switch -c feature/{{FlashDealsChannel}}
    Dev->>G: commit Flash Deals banner
    Dev->>H: firebase hosting:channel:deploy {{FlashDealsChannel}}
    H-->>Phone: preview URL shows banner
    Note over Phone: production URL still has NO banner
```

---

## 10. Keeping It Project-Specific and On-Design

This guide is a template. Everything must fit `{{StoreName}}`:

- Use `{{EntityPlural}}`, `{{Categories}}`, `{{CurrencyLocale}}`,
  `{{CartLabel}}`, `{{FreeDeliveryThreshold}}`, and `{{FlashDealsChannel}}`
  from `PROJECT.md` / your plan.
- A travel project should show travel packages, not random phone products.
- Follow `design/UI_REFERENCE.md` for progress bar and banner styling.
- If you need a fresh look at the reference website, Playwright (installed if
  missing) captures phone + desktop screenshots; replicate layout/visual
  patterns with your own brand/content, never copying third-party logos, text,
  or images.

---

## 11. What We Can Prove Today

```mermaid
flowchart LR
    A["Baseline commit v0.1"] --> B["Free-Delivery commit on main"]
    B --> C["Deploy Hosting<br/>live progress bar"]
    B --> D["Branch feature/{{FlashDealsChannel}}"]
    D --> E["Flash Deals commit"]
    E --> F["Preview Channel URL"]
```

Proof checklist:

1. **Git history:** `git log --oneline --decorate --graph --all` shows baseline,
   Free-Delivery commit, and branch commit; you can explain Working Directory →
   Staging → Commit.
2. **Live progress:** On the production URL on a phone, add items to the
   {{CartLabel}} and watch the Free-Delivery progress bar fill and savings
   breakdown update in {{CurrencyLocale}}.
3. **Branch isolation:** Switch `main` ↔ `feature/{{FlashDealsChannel}}`; the
   banner appears only on the branch and no work is lost.
4. **Preview vs production:** Preview URL shows Flash Deals; production URL does
   not.
5. **No console errors** in production, preview, or local branch build.
6. **Domain + design relevance:** only {{StoreName}}'s {{EntityPlural}} appear
   and UI matches `design/UI_REFERENCE.md`.

---

## 12. Mini-Check: Can You Explain These?

Try each in one plain sentence:

- [ ] Why a live app still needs savepoints
- [ ] Working Directory vs Staging Area vs Commit
- [ ] What `git diff` and `git log` show
- [ ] Why `.gitignore` must include `.env*`, `.firebaserc`, and `node_modules/`
- [ ] What a branch is and what `HEAD` points to
- [ ] Why switching branches did not delete your Flash Deals work
- [ ] What a Hosting Preview Channel is used for
- [ ] How the Free-Delivery progress percentage is calculated
- [ ] Why we do **not** merge the Flash Deals branch yet

If any answer feels fuzzy, re-read that section before starting the lab.

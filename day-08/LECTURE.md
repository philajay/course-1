# Day 08 Lecture — Time Travel, Undo & Working Together on GitHub

> **Who this is for:** complete beginners, no technical background needed.
> **Time:** about 20–25 minutes to read.
> **Goal:** recover safely from mistakes with `git restore` / `reset`, merge
> `feature/{{FlashDealsChannel}}` live, then collaborate on GitHub with
> branches, merges, and a real merge conflict.

---

## 1. The Problem: Mistakes Happen — and Now a Partner Is Editing Too

You are about to show your {{StoreName}} app:

- You commit a backend change that breaks `/api/items` before pushing.
- Your `feature/{{FlashDealsChannel}}` branch holds the Flash Deals banner,
  waiting to go live.
- Then **{{Partner}}** joins. You build **Sort-by-Price**; your partner builds
  **Low-Stock Badges**. Both change the same file, `{{CatalogComponent}}`.

Two kinds of danger:

1. **Mistakes in your own work** → you need the right undo tool.
2. **Two people editing the same lines** → you need a shared remote, branches,
   and a safe way to resolve conflicts without deleting someone’s work.

```mermaid
flowchart LR
    P1["Mistake in uncommitted edits"] --> U1["git restore"]
    P2["Bad local commit"] --> U2["git reset --hard (local only)"]
    P3["Two people, same file"] --> U3["GitHub origin + branches +<br/>conflict resolution"]
```

---

## 2. Recap: Commits, `HEAD`, and Branches

Git is a **timeline of savepoints**. `main` is the main timeline; each dot is a
**commit**. **`HEAD`** is your “you are here” bookmark.

```mermaid
gitGraph
    commit id: "baseline v0.1"
    commit id: "free-delivery bar"
    branch feature/flash-deals
    checkout feature/flash-deals
    commit id: "flash-deals banner"
    checkout main
```

- `HEAD` = current commit.
- `HEAD~1` = one commit back (parent).
- `HEAD~2` = two commits back (grandparent) — two steps before current `HEAD`,
  not “the second-last commit”.
- A branch is a movable pointer to a commit; production serves `main`.

---

## 3. Undo Tool #1 — `git restore` (Uncommitted Edits)

Use when you edited files but have **not committed** yet.

```mermaid
flowchart LR
    A["Edited App.jsx<br/>(uncommitted)"] -->|"git restore frontend/src/App.jsx"| B["File back to last commit<br/>timeline unchanged"]
```

```bash
git status
git diff frontend/src/App.jsx
git restore frontend/src/App.jsx
git status   # clean again
```

- Does **not** move the timeline or `HEAD`.
- Permanently discards uncommitted edits — check the file name first.
- To unstage only: `git restore --staged file`.

---

## 4. Undo Tool #2 — `git reset --hard` (Local Commits Only)

Use when you want to **discard local commits and their changes** — only for
commits that have **not** been pushed/shared.

```mermaid
flowchart LR
    A["Bad local commit(s)"] -->|"git reset --hard HEAD~1"| B["Branch/HEAD moves back<br/>those changes are DELETED"]
```

```bash
git reset --hard HEAD~1   # delete the last local commit and its changes
git reset --hard HEAD~2   # delete the last two local commits and changes
```

- `HEAD~1` = one commit back; `HEAD~2` = two commits back.
- `--hard` deletes the commit from the branch **and** deletes those file changes.
- It rewrites local history — never use it on commits already pushed/shared;
  coordinate with your team before changing shared history.

**Rule:** use `git reset --hard` only on local work you fully intend to discard,
before pushing.

---

## 5. Choose the Right Undo Tool

```mermaid
flowchart TD
    Q1{"Mistake in uncommitted edits?"}
    Q1 -->|"Yes"| R["git restore file"]
    Q1 -->|"No — already committed locally"| RES["git reset --hard HEAD~N"]
```

| Tool | Timeline changed? | Use for |
| --- | --- | --- |
| `git restore` | No | Discard local edits / unstage |
| `git reset --hard` | **Yes** | Discard local commits + changes before pushing |

---

## 6. Finish the Local Job: Merge Flash Deals & Deploy

After recovery drills, merge the waiting branch and verify it live:

```mermaid
gitGraph
    commit id: "baseline v0.1"
    commit id: "free-delivery bar"
    branch feature/flash-deals
    checkout feature/flash-deals
    commit id: "flash-deals banner"
    checkout main
    merge feature/flash-deals id: "merge flash deals"
```

```bash
git switch main
git merge feature/{{FlashDealsChannel}}
cd frontend && npm run build && cd ..
firebase deploy --only hosting
```

Production URL now shows Flash Deals + Free-Delivery progress bar together.

---

## 7. Sharing with GitHub: `origin`, Push & Pull

Now share the project and let **{{Partner}}** join.

```mermaid
sequenceDiagram
    actor You as You
    participant Local as Local Git repo
    participant Origin as GitHub origin/main
    actor Partner as {{Partner}}

    You->>Local: merge feature/{{FlashDealsChannel}} into main
    You->>Origin: git push -u origin main
    Origin-->>Partner: clone / pull repo
    Partner->>Origin: push feature branch after commits
    Origin-->>You: pull latest main from origin
```

```bash
git remote -v
git remote add origin {{GitHubRepoUrl}}
git push -u origin main

# partner:
git clone {{GitHubRepoUrl}}
```

**`origin`** is simply the default name for your remote GitHub repository.

| Word | Plain meaning |
| --- | --- |
| Remote / `origin` | Repo stored on another server (GitHub) |
| `git push` | Send your commits to the remote |
| `git pull` | Fetch remote commits and merge locally |
| `git clone` | Copy a remote repo to a new machine |
| Collaborator | A person allowed to work on the repo |

---

## 8. Merging Branches and a Real Merge Conflict

You and {{Partner}} branch from the same `main` at the same time:

```mermaid
gitGraph
    commit id: "main baseline"
    branch feature/sort-price
    checkout feature/sort-price
    commit id: "sort by price"
    checkout main
    branch feature/stock-badges
    checkout feature/stock-badges
    commit id: "low-stock badges"
    checkout main
    merge feature/sort-price id: "sort-price merged"
    merge feature/stock-badges id: "stock-badges resolved"
```

Both branches edit the **same lines** of `{{CatalogComponent}}`, so the second
branch conflicts after `feature/sort-price` is merged into `main`:

```mermaid
sequenceDiagram
    actor A as You (sort-price)
    actor B as {{Partner}} (stock-badges)
    participant GH as GitHub origin

    A->>A: feature/sort-price commit
    B->>B: feature/stock-badges commit
    A->>GH: merge sort-price into main + push origin main
    B->>GH: git fetch origin
    B->>B: git merge origin/main
    Note over B: conflict markers in {{CatalogComponent}}
    B->>B: VS Code Merge Editor: keep BOTH features
    B->>B: git add + commit resolution
    B->>GH: switch main, pull, merge stock-badges, push
```

Conflict markers in the file:

```text
<<<<<<< HEAD
// low-stock badge code (your branch)
=======
// sort-by-price code (from main / sort-price)
>>>>>>> origin/main
```

- `<<<<<<< HEAD` → start of **your branch’s** version
- `=======` → divider
- `>>>>>>> origin/main` → end of **incoming** version

Resolve by **keeping both features** — sort dropdown **and** low-stock badge —
plus existing search, pills, and {{CartLabel}}. Never drop a partner’s feature
just to remove markers.

```mermaid
flowchart TD
    A["git merge origin/main"] --> B{"Same lines<br/>changed?"}
    B -->|"No"| M["Git auto-merges"]
    B -->|"Yes"| C["Conflict markers in {{CatalogComponent}}"]
    C --> D["Open VS Code Merge Editor"]
    D --> E["Keep BOTH features"]
    E --> F["npm run stack:check + build"]
    F --> G{"Green?"}
    G -->|"No"| D
    G -->|"Yes"| H["git add + commit<br/>merge branch into main"]
```

---

## 9. The Two Features

### Feature A — Sort-by-Price dropdown
Add a dropdown: `Default`, `Price: Low to High`, `Price: High to Low`.
Re-sorts visible `{{EntityPlural}}` instantly; works with pills/search/cart;
prices formatted in `{{CurrencyLocale}}`.

### Feature B — “Only X left!” low-stock badge

```mermaid
flowchart LR
    S["Item stock"] --> Q{"stock == 0?"}
    Q -->|"Yes"| OUT["Show out-of-stock state"]
    Q -->|"No"| Q2{"stock <= {{LowStockThreshold}}?"}
    Q2 -->|"Yes"| LOW["Show 'Only X left!' badge"]
    Q2 -->|"No"| NONE["Show normal card"]
```

Both live in `{{CatalogComponent}}` — which is why the conflict is real and why
resolving it means keeping both features.

---

## 10. Project-Specific + Design + Deploy Proof

- Use `{{StoreName}}`, `{{EntityPlural}}`, `{{Categories}}`,
  `{{CurrencyLocale}}`, `{{CatalogComponent}}`, `{{Partner}}`,
  `{{LowStockThreshold}}`, `{{FlashDealsChannel}}`, `{{FreeDeliveryThreshold}}`.
- A travel project sorts and badges tours, not random products.
- Follow `design/UI_REFERENCE.md`; refresh with Playwright if needed; no copying
  third-party logos/text/images.
- Never commit `.firebaserc`, `.env*`, `.course/`, `node_modules/`, or builds.

```mermaid
flowchart LR
    A["Undo drills pass"] --> B["Merge Flash Deals<br/>+ deploy Hosting"]
    B --> C["Push main to origin<br/>add {{Partner}}"]
    C --> D["feature/sort-price<br/>merged into main"]
    D --> E["feature/stock-badges<br/>merge main → resolve conflict"]
    E --> F["Merge stock-badges into main<br/>+ pull/build"]
    F --> G["Deploy Hosting<br/>phone proof"]
```

**Proof checklist**

1. Explain restore vs reset; timed `<30s` recovery drill.
2. Show `git restore` recovered the scrambled file in under 30 seconds; history unchanged.
3. Show merged Flash Deals branch; live URL shows Flash Deals + Free-Delivery.
4. Show `git log --oneline --graph --decorate` with both feature branches merged;
   show the conflict markers and explain how they were resolved.
5. Live phone: sorting works, low-stock badges appear only when
   `0 < stock <= {{LowStockThreshold}}`, pills/search/cart still work.
6. `git remote -v`, `git log --oneline --graph --decorate`; no console errors.

---

## 11. Mini-Check: Can You Explain These?

- [ ] `git restore` vs `git reset`
- [ ] What `HEAD~1` and `HEAD~2` mean
- [ ] When `reset` is safe vs unsafe
- [ ] What `origin`, push, pull, and clone do
- [ ] Why we work on feature branches and merge them into `main`
- [ ] What caused the conflict in `{{CatalogComponent}}`
- [ ] What `<<<<<<<`, `=======`, `>>>>>>>` mean
- [ ] Why we keep both features and run `stack:check` + build after resolving
- [ ] What is live on production after today’s deploy

If any answer feels fuzzy, re-read that section before starting the lab.

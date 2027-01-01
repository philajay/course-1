# Day 08 Lecture — Time Travel, Undo & Working Together on GitHub

> **Who this is for:** complete beginners, no technical background needed.
> **Time:** about 20–25 minutes to read.
> **Goal:** recover safely from mistakes with `git restore` / `reset` / `revert`,
> merge `feature/{{FlashDealsChannel}}` live, then collaborate on GitHub with
> Pull Requests and resolve a real merge conflict.

---

## 1. The Problem: Mistakes Happen — and Now a Partner Is Editing Too

You are about to show your {{StoreName}} app:

- You scramble `frontend/src/App.jsx` by accident — not committed yet.
- You commit a backend change that breaks `/api/items` — maybe already pushed.
- Your `feature/{{FlashDealsChannel}}` branch holds the Flash Deals banner,
  waiting to go live.
- Then **{{Partner}}** joins. You build **Sort-by-Price**; your partner builds
  **Low-Stock Badges**. Both change the same file, `{{CatalogComponent}}`.

Two kinds of danger:

1. **Mistakes in your own work** → you need the right undo tool.
2. **Two people editing the same lines** → you need a shared remote, Pull
   Requests, and a safe way to resolve conflicts without deleting someone’s
   work.

```mermaid
flowchart LR
    P1["Mistake in uncommitted edits"] --> U1["git restore"]
    P2["Bad local commit"] --> U2["git reset (local only)"]
    P3["Bad shared commit"] --> U3["git revert (safe undo)"]
    P4["Two people, same file"] --> U4["GitHub origin + PRs +<br/>conflict resolution"]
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

## 4. Undo Tool #2 — `git reset` (Local Commits Only)

Use when you committed locally and **have not pushed/shared** the commit.

```mermaid
flowchart TD
    A["Move branch/HEAD back<br/>git reset HEAD~N ..."] --> B{"Which option?"}
    B -->|"--soft"| S["Changes stay STAGED<br/>ready to recommit"]
    B -->|"--mixed (default)"| M["Changes stay in Working Directory<br/>unstaged"]
    B -->|"--hard"| H["Changes are DELETED<br/>careful!"]
```

```bash
git reset --soft HEAD~1   # undo last commit, keep changes staged
git reset HEAD~1          # undo last commit, keep edits in working tree
git reset --hard HEAD~2   # delete last two commits AND their changes (danger)
```

Why `HEAD~2`? The last two local commits were messy attempts; `--soft HEAD~2`
lets you redo them as one clean commit. Or `--hard HEAD~1` discards a failed
local experiment.

**Rule:** `git reset` rewrites history. Use only **before pushing**. On shared
history use `git revert`.

---

## 5. Undo Tool #3 — `git revert` (Safe for Shared History)

Use when a bad commit is already pushed/shared. Git adds a **new commit** that
reverses the bad one.

```mermaid
gitGraph
    commit id: "baseline v0.1"
    commit id: "good feature"
    commit id: "bad backend change"
    commit id: "revert bad change"
```

```bash
git revert HEAD --no-edit
```

```mermaid
sequenceDiagram
    actor Dev as Student
    participant Git as Local Git
    participant Remote as GitHub origin

    Dev->>Git: commit bad change
    Dev->>Remote: git push
    Remote-->>Git: partner pulls bad change
    Dev->>Git: git revert HEAD --no-edit
    Dev->>Remote: git push revert commit
    Note over Remote: Everyone pulls the safe undo
```

- History keeps both the bad commit and the undo commit.
- Nobody’s history is rewritten; everyone can pull safely.

---

## 6. Choose the Right Undo Tool

```mermaid
flowchart TD
    Q1{"Mistake in uncommitted edits?"}
    Q1 -->|"Yes"| R["git restore file"]
    Q1 -->|"No, committed"| Q2{"Pushed / shared?"}
    Q2 -->|"No — local only"| RES["git reset [--soft/--mixed/--hard] HEAD~N"]
    Q2 -->|"Yes — shared"| REV["git revert commit"]
```

| Tool | Timeline changed? | Safe after push? | Use for |
| --- | --- | --- | --- |
| `git restore` | No | N/A (uncommitted only) | Discard local edits / unstage |
| `git reset` | **Yes** | **No** | Reorganize/discard local commits |
| `git revert` | No — adds undo commit | **Yes** | Undo pushed/shared commits |

---

## 7. Finish the Local Job: Merge Flash Deals & Deploy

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

## 8. Sharing with GitHub: `origin`, Push & Pull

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
    You->>Origin: push feature branch + open PR
    Origin-->>Partner: review PR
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

## 9. Pull Requests and a Real Merge Conflict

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
    merge feature/sort-price id: "PR #1 merged"
    merge feature/stock-badges id: "PR #2 resolved"
```

Both branches edit the **same lines** of `{{CatalogComponent}}`, so PR #2
conflicts after PR #1 merges:

```mermaid
sequenceDiagram
    actor A as You (sort-price)
    actor B as {{Partner}} (stock-badges)
    participant GH as GitHub origin

    A->>GH: push feature/sort-price, open PR #1
    B->>GH: push feature/stock-badges, open PR #2
    GH-->>A: PR #1 merged into main
    B->>GH: open PR #2 (based on older main)
    B->>B: git fetch origin + git merge origin/main
    Note over B: conflict markers in {{CatalogComponent}}
    B->>B: VS Code Merge Editor: keep BOTH features
    B->>GH: commit resolution, push branch
    GH-->>A: PR #2 merged into main
```

Conflict markers in the file:

```text
<<<<<<< HEAD
// low-stock badge code (your branch)
=======
// sort-by-price code (from main / PR #1)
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
    G -->|"Yes"| H["git add + commit + push<br/>merge PR #2"]
```

---

## 10. The Two Features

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

## 11. Project-Specific + Design + Deploy Proof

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
    C --> D["PR #1 sort-price<br/>merged"]
    D --> E["PR #2 stock-badges<br/>resolve conflict"]
    E --> F["Merge PR #2<br/>pull main + build"]
    F --> G["Deploy Hosting<br/>phone proof"]
```

**Proof checklist**

1. Explain restore vs reset vs revert; timed `<30s` recovery drill.
2. Show bad commit + `git revert` commit; endpoint works.
3. Show merged Flash Deals branch; live URL shows Flash Deals + Free-Delivery.
4. Show PR #1 and PR #2; walk through conflict resolution markers.
5. Live phone: sorting works, low-stock badges appear only when
   `0 < stock <= {{LowStockThreshold}}`, pills/search/cart still work.
6. `git remote -v`, `git log --oneline --graph --decorate`; no console errors.

---

## 12. Mini-Check: Can You Explain These?

- [ ] `git restore` vs `git reset` vs `git revert`
- [ ] What `HEAD~1` and `HEAD~2` mean
- [ ] When `reset` is safe vs unsafe
- [ ] Why `revert` adds a new commit
- [ ] What `origin`, push, pull, and clone do
- [ ] Why features go through branches + Pull Requests
- [ ] What caused the conflict in `{{CatalogComponent}}`
- [ ] What `<<<<<<<`, `=======`, `>>>>>>>` mean
- [ ] Why we keep both features and run `stack:check` + build after resolving
- [ ] What is live on production after today’s deploy

If any answer feels fuzzy, re-read that section before starting the lab.

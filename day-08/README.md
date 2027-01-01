# Day 08 (Combined Day 8–9) — Time Travel & Undo + GitHub Remotes & Merge Conflicts

> **This is a template guide.** The agent must instantiate every `{{...}}`
> placeholder from `PROJECT.md` and prior plans before guiding the user.
>
> **Beginner lecture (read/download):**
> [LECTURE.md](https://github.com/philajay/course-1/blob/main/day-08/LECTURE.md)
> — the agent downloads it to `.course/lectures/day-08.md` and walks you
> through it before the lab. Ask the `tutor` skill (or `/tutor`) any questions
> about the lecture or for help with a small incremental change.

> **Blaze plan reminder:** Hosting/Functions deploys still require the
> student's Firebase project on the **Blaze plan** with budget alerts at
> $5 / $10 / $20.

## Agent: how to instantiate this template

1. Read `PROJECT.md` and prior blueprints (`plans/day-02.md`,
   `plans/day-04.md`, `plans/day-06.md`). Ask at most 3 missing questions
   needed for today, with defaults.
2. Confirm the Day 06–7 state:
   - `main` has baseline + Free-Delivery progress bar commits
   - `feature/{{FlashDealsChannel}}` exists with the Flash Deals countdown
     banner
   If missing, adapt the plan and explain the recovery path.
3. Read `design/UI_REFERENCE.md`; refresh via Playwright if the sort dropdown
   or low-stock badge needs visual guidance.
4. Write the personalized plan to `plans/day-08.md` including **Undo mapping**,
   **GitHub remote & collaborator plan**, **conflict map**, **Data & domain
   mapping**, **Design reference mapping**, and proof checks.
5. Walk the user through the plan step-by-step.

| Placeholder | Meaning | Source |
| --- | --- | --- |
| `{{StoreName}}` | Project/brand name | `PROJECT.md` Identity |
| `{{EntityLabel}}` / `{{EntityPlural}}` | Catalog item name | `PROJECT.md` Catalog |
| `{{Categories}}` | Real project categories | `PROJECT.md` Catalog |
| `{{CurrencyLocale}}` | Currency + locale | `PROJECT.md` Identity |
| `{{CartLabel}}` | Cart / trip plan / bag | Derived in plan |
| `{{FreeDeliveryThreshold}}` | Free-delivery threshold from Day 06 | Prior plan |
| `{{FlashDealsChannel}}` | Feature branch / preview channel name from Day 06–7 | Prior plan |
| `{{GitHubRepoUrl}}` | Student's GitHub repository URL | Created/derived in plan |
| `{{Partner}}` | Collaborator name / GitHub handle | Derived in plan |
| `{{CatalogComponent}}` | File where both features meet (default `frontend/src/components/ProductGrid.jsx` or actual existing component) | Existing code |
| `{{LowStockThreshold}}` | “Only X left!” threshold (default e.g. `5`) | Derived in plan |
| `{{ReferenceWebsite}}` | Reference website design blueprint | `PROJECT.md` Identity |

**Rules**
- Keep the stack in `STACK.md` / `stack.json` and UI patterns in
  `design/UI_REFERENCE.md`.
- Never use `git reset` on commits that are already pushed/shared — use
  `git revert`.
- Never commit `.firebaserc`, `.env*`, `.course/`, `node_modules/`, or build
  output.
- Resolve conflicts by keeping **both** features — never discard a partner's
  work blindly.
- All UI stays project-specific (`{{StoreName}}`, `{{EntityPlural}}`,
  `{{Categories}}`, `{{CurrencyLocale}}`, `{{CartLabel}}`).

## Goal

1. **Recover safely:** learn `restore` / `reset` / `revert`, recover from a
   scrambled UI and a bad backend commit in under 30 seconds, then merge the
   waiting `feature/{{FlashDealsChannel}}` branch live.
2. **Collaborate on GitHub:** push the repo to `origin`, add `{{Partner}}`, and
   ship two features on branches — merging the first into `main`, then creating
   and resolving a real merge conflict on the second branch while keeping both
   features.

## Daily Gain

- **Day 8:** Panic after breaking code → confident **<30-second recovery**, then
  merge + deploy Flash Deals live.
- **Day 9:** Solo local coding → two collaborators shipping **Sort-by-Price** +
  **Low-Stock Badges** simultaneously to the live site through branches and a
  resolved merge conflict.

## What changed today

- Uncommitted mistakes → discarded with `git restore`.
- Bad local commit → understood via `git reset`; bad shared commit → safely
  undone with `git revert HEAD --no-edit`.
- Waiting `feature/{{FlashDealsChannel}}` → merged into `main` and deployed.
- Local-only repo → GitHub `origin`, pushed `main`, added `{{Partner}}`.
- Two feature branches:
  - `feature/sort-price` → Sort by Price dropdown
  - `feature/stock-badges` → “Only X left!” low-stock badges
- `feature/sort-price` committed and merged into `main` and pushed.
- `feature/stock-badges` fetched latest `origin/main`, `git merge origin/main`
  created a real conflict in `{{CatalogComponent}}`, resolved in VS Code Merge
  Editor keeping both features, then merged into `main`.

## Ships Today

- Recovered healthy `main` with `feature/{{FlashDealsChannel}}` merged
- Correct explanation of `restore` vs `reset` (`--hard`) and `HEAD~1`/`HEAD~2`
- GitHub repo with `origin` + collaborator
- `feature/sort-price` merged into `main` with Sort-by-Price dropdown
- `feature/stock-badges` merged into `main` with resolved conflict + low-stock badges
- Live site showing Flash Deals + Free-Delivery bar + sorting + low-stock badges

## Before You Start — Git + GitHub + Firebase

1. Confirm local state:
   ```bash
   git status
   git log --oneline --graph --decorate --all
   ```
2. Confirm Firebase login/project:
   ```bash
   firebase login
   firebase use --add   # select the student's own project
   ```
3. Prepare GitHub:
   - Create/choose a repository at `{{GitHubRepoUrl}}` (private is fine).
   - Add `{{Partner}}` as a collaborator.
   - Ensure Git identity is set:
     ```bash
     git config user.name
     git config user.email
     ```

## Schedule (90 min)

| Time | Phase | What |
| ---- | ----- | ---- |
| 0–10 min | Kickoff | Instantiate plan; review undo decision tree + remote/branch/merge flow |
| 10–25 min | Drills | Scramble UI → `git restore`; bad commit → `git reset --hard` rules |
| 25–40 min | Merge Flash Deals | Merge `feature/{{FlashDealsChannel}}` → build + deploy Hosting |
| 40–55 min | GitHub remote | Add `origin`, push `main`, add collaborator, partner clones/pulls |
| 55–70 min | Feature A | `feature/sort-price` → commit → merge into `main` → push |
| 70–85 min | Feature B + conflict | `feature/stock-badges` → merge `origin/main` → resolve conflict in VS Code → merge + deploy |
| 85–90 min | Proof | Recovery drill, conflict walkthrough, live phone test with all features |

## Lab

Run terminal steps from the project root. Both partners need the repo cloned and
their own GitHub access.

### 1. Confirm Firebase target

```bash
firebase login
firebase use --add   # select the student's own project
```

### 2. Drill 1 — `git restore` uncommitted edits

Scramble a few lines in `frontend/src/App.jsx` (do **not** commit):

```bash
git status
git diff frontend/src/App.jsx
git restore frontend/src/App.jsx
git status
git log --oneline -3
```

Verify: file is back to the last commit, `git status` clean, `git log`
unchanged.

### 3. Drill 2 — `git revert` a bad commit safely

Break `/api/items` in `backend/server.js`, commit it, then undo safely:

```bash
git diff backend/server.js
git add backend/server.js
git commit -m "test: break items endpoint"
git revert HEAD --no-edit
git log --oneline -4
```

Verify: `/api/items` works again; history shows both the bad commit and the new
undo commit. This is safe even after pushing.

> **Optional local-only reset practice:** on a throwaway local commit (never
> pushed), try `git reset --hard HEAD~1` to discard the commit and its changes
> completely. Never use `git reset --hard` on shared commits — coordinate with
> your team before changing history.

### 4. Merge `feature/{{FlashDealsChannel}}` into `main` and deploy

```bash
git switch main
git merge feature/{{FlashDealsChannel}}
# resolve conflicts if any, keeping Flash Deals + existing features
cd frontend && npm run build && cd ..
firebase deploy --only hosting
```

### 5. Push to GitHub and add your collaborator

```bash
git remote -v                              # check if origin exists
git remote add origin {{GitHubRepoUrl}}    # only if missing
git push -u origin main
```

If `origin` already exists with a different URL:

```bash
git remote set-url origin {{GitHubRepoUrl}}
git push -u origin main
```

Add `{{Partner}}` as collaborator in GitHub → Settings → Collaborators. The
partner accepts the invite and clones/pulls the repo.

### 6. Partner A — Sort-by-Price branch, merge into `main`

```bash
git switch main
git pull origin main
git switch -c feature/sort-price
```

Prompt OpenCode:

> Add a Sort by Price dropdown to the {{StoreName}} catalog in
> {{CatalogComponent}}. Options: Default, Price: Low to High, Price: High to
> Low. Re-sort visible {{EntityPlural}} instantly without reload, keep category
> pills/cart/search working, format prices in {{CurrencyLocale}}, and match
> `design/UI_REFERENCE.md`.

```bash
npm run stack:check
git diff
git add frontend/src
git commit -m "feat: add sort by price dropdown"
git switch main
git merge feature/sort-price
npm run stack:check
git push origin main
```

### 7. Partner B — Low-Stock badges + merge conflict

```bash
git switch main
git pull origin main
git switch -c feature/stock-badges
```

Prompt OpenCode:

> Add low-stock badges to the {{StoreName}} catalog cards in
> {{CatalogComponent}}. Show “Only X left!” when
> `0 < stock <= {{LowStockThreshold}}`; show nothing extra at higher stock and
> preserve the out-of-stock state. Match `design/UI_REFERENCE.md` and keep
> sorting/cart/search working.

```bash
npm run stack:check
git diff
git add frontend/src
git commit -m "feat: add low-stock badges"
```

Now merge the updated `main` into the stock-badges branch to trigger the
conflict:

```bash
git switch feature/stock-badges
git fetch origin
git merge origin/main
```

Open `{{CatalogComponent}}` in VS Code Merge Editor. Resolve the conflict by
keeping **both** features (sort dropdown + low-stock badge + existing search,
pills, cart). Markers look like:

```text
<<<<<<< HEAD
// low-stock badge code
=======
// sort-by-price code from main / sort-price
>>>>>>> origin/main
```

Commit the resolution, then merge the branch into `main` and push:

```bash
npm run stack:check
cd frontend && npm run build && cd ..
git add {{CatalogComponent}}
git commit -m "merge: resolve sort-price and low-stock badge conflict"
git switch main
git pull origin main
git merge feature/stock-badges
git push origin main
```

### 8. Pull merged `main` and deploy

Both partners:

```bash
git switch main
git pull origin main
git log --oneline --graph --decorate -8
cd frontend && npm run build && cd ..
firebase deploy --only hosting
```

### 9. Proof (combined)

1. **Tool explanation:** In under 30 seconds explain:
   - `git restore` → discards uncommitted working-tree changes
   - `git reset` → moves local history/HEAD; unsafe after pushing
   - `git revert` → adds a new safe undo commit for shared history
2. **Timed recovery:** Starting from a scrambled file, recover in **<30s** with
   `git restore`; show clean `git status`.
3. **Revert proof:** Show `git log --oneline` with bad commit + revert commit;
   confirm endpoint works.
4. **Merge Flash Deals proof:** Show `git log --oneline --graph --decorate`
   with `feature/{{FlashDealsChannel}}` merged into `main`.
5. **Merge + conflict proof:** Show `git log --oneline --graph --decorate`
   with both feature branches merged; show the conflict markers and explain how
   both features were kept.
6. **Live phone proof:** On production URL:
   - Change Sort by Price Low → High / High → Low; order updates.
   - Low-stock badges appear only when `0 < stock <= {{LowStockThreshold}}`.
   - Flash Deals countdown + Free-Delivery progress bar + free-delivery
     savings breakdown work; category pills/search/cart still work.
   - Domain + design relevance: only {{StoreName}}'s {{EntityPlural}}; matches
     `design/UI_REFERENCE.md`; zero uncaught console errors.
7. **Remote proof:** Show `git remote -v`, pushed `main`, and merged feature
   branches in `git log --graph --all`.

## Acceptance checklist

- [ ] Plan written to `plans/day-08.md` with undo, remote, conflict, domain,
      design, and proof mapping
- [ ] `git restore` recovered scrambled App.jsx; history unchanged
- [ ] Bad backend commit safely undone with `git revert HEAD --no-edit`
- [ ] Can explain `restore` vs `reset` vs `revert` and `HEAD~1`/`HEAD~2`
- [ ] `feature/{{FlashDealsChannel}}` merged into `main` and deployed
- [ ] GitHub `origin` configured; `main` pushed; `{{Partner}}` added
- [ ] `feature/sort-price` merged into `main` with working sort dropdown
- [ ] `feature/stock-badges` merged with low-stock badges after conflict
      `git merge origin/main` in `{{CatalogComponent}}` resolved keeping both
- [ ] `npm run stack:check` + frontend build pass after resolution
- [ ] Final Hosting deploy; live phone shows Flash Deals + Free-Delivery +
      sorting + low-stock badges together, no uncaught console errors
- [ ] No secrets/`.firebaserc`/`.course/` committed

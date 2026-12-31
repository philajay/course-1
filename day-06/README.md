# Day 06 (Combined Day 6–7) — Git Savepoints, Branching & Live Preview URL + {{StoreName}} Free-Delivery Progress Bar

> **This is a template guide.** The agent must instantiate every `{{...}}`
> placeholder from `PROJECT.md` before guiding the user. Never run literal
> examples from this guide unless `PROJECT.md` explicitly selects them.
>
> **Beginner lecture (read/download):**
> [LECTURE.md](https://github.com/philajay/course-1/blob/main/day-06/LECTURE.md)
> — the agent downloads it to `.course/lectures/day-06.md` and walks you
> through it before the lab. Ask the `tutor` skill (or `/tutor`) any questions
> about the lecture or for help with a small incremental change.

> **Blaze plan reminder:** Functions deploys still require the student's
> Firebase project on the **Blaze plan** with budget alerts at $5 / $10 / $20.

## Agent: how to instantiate this template

1. Read `PROJECT.md` and prior blueprints (`plans/day-02.md`, `plans/day-04.md`).
   Ask at most 3 missing questions needed for today, with defaults.
2. Fill the placeholder table below.
3. If the app has a reference website, read `design/UI_REFERENCE.md`; refresh it
   with Playwright first if needed for the new progress bar / banner patterns
   (install Playwright in the project root if missing).
4. Write the personalized plan to `plans/day-06.md` including **Git savepoint
   plan**, **Data & domain mapping**, **Design reference mapping**, and proof
   checks for Git zones, branch isolation, preview URL, and live UI.
5. Walk the user through the personalized plan step-by-step.

| Placeholder | Meaning | Source |
| --- | --- | --- |
| `{{StoreName}}` | Project/brand name | `PROJECT.md` Identity |
| `{{Tagline}}` | Project tagline | `PROJECT.md` Identity |
| `{{CurrencyLocale}}` | Currency + locale (e.g. `INR / en-IN`) | `PROJECT.md` Identity |
| `{{EntityLabel}}` / `{{EntityPlural}}` | What a catalog item is called | `PROJECT.md` Catalog |
| `{{CatalogSource}}` | `local seed JSON` or `external API` | `PROJECT.md` Catalog |
| `{{Categories}}` | 3+ realistic categories | `PROJECT.md` Catalog |
| `{{SampleSearchTerm}}` | A real project-domain search term | `PROJECT.md` Catalog |
| `{{CartLabel}}` | Cart / trip plan / bag (default `Cart`) | Derived in plan |
| `{{FreeDeliveryThreshold}}` | Cart amount needed for free delivery (formatted in `{{CurrencyLocale}}`, e.g. ₹499) | Derived in plan from project context |
| `{{FlashDealsChannel}}` | Preview channel name (default `flash-deals`) | Derived in plan |
| `{{ReferenceWebsite}}` | Reference website design blueprint | `PROJECT.md` Identity |

**Domain & design rules**
- Keep all UI/copy/data project-specific (no unrelated demo data).
- Replicate layout/visual patterns from `design/UI_REFERENCE.md` with project
  branding/content; never copy third-party logos/trademarks/text/images.
- Keep the locked stack in `STACK.md` / `stack.json`; deploy via `firebase`.

## Goal

Learn Git’s savepoint and branching mental model while shipping two small live
features:

1. A **Free-Delivery progress bar + savings breakdown** in the
   {{CartLabel}} drawer (committed on `main`).
2. A **Flash Deals countdown banner** built on a feature branch and deployed to
   a **Firebase Hosting Preview Channel** — production `main` stays untouched.

## Daily Gain

- **Day 6:** Unversioned project folder → clean Git savepoints + live
  Free-Delivery progress bar & savings breakdown.
- **Day 7:** Risky edits on live main → isolated `feature/{{FlashDealsChannel}}`
  branch tested on a live Preview URL with 0% risk to production.

## What changed today

- No Git history → `.gitignore`, `git init`, baseline commit `v0.1`, then
  meaningful commits with clean diffs.
- {{CartLabel}} drawer → shows `{{FreeDeliveryThreshold}}` free-delivery
  progress bar and a savings breakdown.
- `main` → new branch `feature/{{FlashDealsChannel}}` adding a Flash Deals
  countdown banner, deployed to a Hosting Preview Channel.
- Preview URL vs production URL → prove branch feature is live on preview while
  production stays unchanged.

## Ships Today

- `.gitignore` protecting `node_modules/`, `.env*`, `.firebaserc`, `.course/`,
  `.firebase/`, and build output
- Git repository with:
  - baseline commit (`v0.1`) of the working Day 4–5 app
  - commit adding Free-Delivery progress bar + savings breakdown on `main`
  - branch `feature/{{FlashDealsChannel}}` with Flash Deals countdown banner
- Hosting Preview Channel deployment (`firebase hosting:channel:deploy {{FlashDealsChannel}}`)
- Proof of production vs preview isolation

## Before You Start — Git + Firebase

1. Confirm Firebase login/project:
   ```bash
   firebase login
   firebase use --add   # select the student's own project
   ```
2. Confirm Git is installed:
   ```bash
   git --version
   ```
3. Never commit `.firebaserc`, `.env*`, secrets, or `.course/`; verify
   `.gitignore` covers them.

## Schedule (90 min)

| Time | Phase | What |
| ---- | ----- | ---- |
| 0–10 min | Kickoff | Instantiate `PROJECT.md` values; explain savepoints vs live app risk |
| 10–30 min | Git baseline | `.gitignore`, `git init`, baseline `v0.1` commit; show 3 zones |
| 30–50 min | Feature 1 | Free-Delivery progress bar + savings breakdown; inspect diff; commit #2; deploy Hosting |
| 50–70 min | Branch + Feature 2 | Create `feature/{{FlashDealsChannel}}`, add countdown banner, commit, switch back/forth |
| 70–85 min | Preview deploy | Build frontend, deploy preview channel; verify production untouched |
| 85–90 min | Proof | Show `git log`, live progress bar on phone, preview URL vs production |

## Lab

Run terminal steps from the project root. Build and deploy through OpenCode.

### 1. Protect secrets and untracked files with `.gitignore`

Ensure `.gitignore` includes:

```gitignore
node_modules/
frontend/dist/
dist/
.firebase/
.env
.env.*
!.env.example
.firebaserc
.course/
.course-cache/
.DS_Store
```

### 2. Initialize Git and create baseline savepoint

If the project is not already a Git repo:

```bash
git init -b main
git config user.name "Your Name"       # only if not configured globally
git config user.email "you@example.com"
```

Commit the current working Day 4–5 app as baseline:

```bash
git status
git add .
git commit -m "chore: baseline v0.1 Day 4-5 resilient catalog + cart"
git log --oneline
```

### 3. Add Free-Delivery progress bar + savings breakdown on `main`

Prompt OpenCode:

> In the {{CartLabel}} drawer, add a free-delivery progress bar and savings
> breakdown. Show how close the subtotal is to {{FreeDeliveryThreshold}} and
> format all amounts in {{CurrencyLocale}}. When the subtotal reaches the
> threshold, show “Free delivery unlocked”. Follow `design/UI_REFERENCE.md` for
> visual patterns with {{StoreName}} branding.

Requirements:
- Progress bar reflects `min(subtotal / {{FreeDeliveryThreshold}}, 100%)`
- Text like “Add X more for free delivery” or “Free delivery unlocked”
- Savings breakdown (e.g. item savings / delivery savings) clearly formatted
- Works for empty and non-empty {{CartLabel}} states at 0ms UI updates
- No unrelated demo content; no console errors

Inspect the diff before committing:

```bash
git diff
git status
git add frontend/src
git commit -m "feat: add free delivery progress bar and savings breakdown"
```

Build and deploy only Hosting (UI-only change):

```bash
cd frontend && npm run build && cd ..
firebase deploy --only hosting
```

### 4. Create a feature branch for Flash Deals

```bash
git switch -c feature/{{FlashDealsChannel}}
```

Prompt OpenCode:

> Add a top Flash Deals countdown banner to the {{StoreName}} frontend. Show a
> visible countdown timer that updates every second and matches
> `design/UI_REFERENCE.md`. Keep the rest of the app unchanged. Ensure it
> builds with no console errors.

Commit the feature on the branch:

```bash
git diff
git add frontend/src
git commit -m "feat: add flash deals countdown banner"
```

### 5. Prove branch switching works

```bash
git switch main
```

Refresh/reload the local app or review files: the Flash Deals banner should be
gone. Then switch back:

```bash
git switch feature/{{FlashDealsChannel}}
```

The banner returns cleanly; no work was lost. Check history:

```bash
git log --oneline --decorate --graph --all
```

### 6. Deploy the branch to a Hosting Preview Channel

Build the frontend on the feature branch, then deploy a preview channel:

```bash
cd frontend && npm run build && cd ..
firebase hosting:channel:deploy {{FlashDealsChannel}}
```

Open the preview URL reported by Firebase. Production (`main` deployment) stays
untouched. Do not merge the branch yet — merging/undo is the next lesson.

## Proof (30 min)

1. **Git savepoints:** Show `git log --oneline --decorate --graph --all`
   explaining the 3 zones (Working Directory → Staging → Commit) and the
   baseline + Free-Delivery + Flash-Deals commits.
2. **Live feature 1:** Open the production/live site on a phone, add enough
   {{EntityPlural}} to the {{CartLabel}} to move the Free-Delivery progress bar;
   verify the bar fills and the savings breakdown updates in
   {{CurrencyLocale}}.
3. **Branch isolation:** Switch `main` ↔ `feature/{{FlashDealsChannel}}` and
   confirm the Flash Deals banner appears only on the branch.
4. **Preview URL vs production:** Open both live URLs side-by-side on a
   phone/laptop — the Preview URL shows Flash Deals, while production `main`
   stays unchanged.
5. **No console errors** on production, preview, and branch local build.
6. **Domain + design relevance:** UI shows only {{StoreName}}'s
   {{EntityPlural}} and matches `design/UI_REFERENCE.md`.

## Acceptance checklist

- [ ] Template instantiated from `PROJECT.md`; `plans/day-06.md` includes Git,
      domain, design, and proof plan
- [ ] `.gitignore` protects secrets, `.firebaserc`, `.course/`, build output
- [ ] Git repo initialized with baseline `v0.1` commit
- [ ] Free-Delivery progress bar + savings breakdown committed on `main`
- [ ] `firebase deploy --only hosting` updates live production with progress bar
- [ ] `feature/{{FlashDealsChannel}}` branch created with Flash Deals countdown
      banner committed
- [ ] Switching branches shows/hides banner cleanly without losing work
- [ ] Preview Channel deployed via `firebase hosting:channel:deploy`; preview
      URL shows Flash Deals while production is unchanged
- [ ] Live phone proof completed; no uncaught console errors
- [ ] No `.firebaserc`, `.env*`, or `.course/` files committed

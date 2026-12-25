# Day 01 — Empty Folder → Live Global HTTPS App

## Goal

Take a blank `day-01/` folder to a live, mobile-first **ApnaBazzar** storefront
served over HTTPS from Firebase Hosting, verified on a phone over cellular data.

## Daily Gain

Local file (0 public users) → Live HTTPS app on Google's Global CDN in under 60 minutes.

## What changed today

First day — starting point. No backend, no database, no framework yet.

## Ships Today

- `day-01/public/index.html` — static storefront UI
- Live HTTPS URL on Firebase Hosting (`https://<PROJECT_ID>.web.app`)
- Day-1 Lighthouse mobile score recorded

## Before You Start — Install These First

Complete these steps **before Day 1**, in this order:

### 1. Run the installer from GitHub

No setup needed yet. Run the installer script for your OS from the public repo:

- **macOS:**

  ```bash
  curl -fsSL https://raw.githubusercontent.com/philajay/course-1/main/scripts/install-macos.sh | bash
  ```

- **Windows (PowerShell):**

  ```powershell
  irm https://raw.githubusercontent.com/philajay/course-1/main/scripts/install-windows.ps1 | iex
  ```

The script installs Node.js 20+, Firebase CLI, and the tools needed to clone the repo.

### 2. Clone the course repo

Clone the public repo to get the updated code and work inside it:

```bash
git clone https://github.com/philajay/course-1.git
cd course-1
```

### 3. Install OpenCode Desktop

Download the app for your OS and install it (macOS Apple silicon/Intel, Windows
x64/ARM64). Links and steps are in
[Instructor notes](../docs/instructor-notes.md#2-download-opencode-desktop).

### 4. Set up your OpenCode subscription

Create an account, buy **OpenCode Go** ($10/month) or add Console credits, then
sign in to OpenCode Desktop and select a model. See
[Instructor notes](../docs/instructor-notes.md#3-create-an-opencode-account-and-buy-a-subscription).

### 5. Get Firebase access and sign in

- Get your `PROJECT_ID` from the instructor and make sure you can open that
  Firebase project.
- Sign in to Firebase from the terminal:

  ```bash
  firebase login
  ```

### Verify everything is installed

Run these from `course-1/` in a new terminal and confirm each prints a
version/email:

```bash
node --version       # v20 or higher
npm --version
firebase --version
firebase login       # opens browser if not signed in
```

Also open **OpenCode Desktop**, sign in, and confirm a model is selected.

### Accounts & billing

- Billing guardrails are in place — see
  [Instructor Ops](../docs/course-details.md#-instructor-ops-student-access--billing-guardrails-setup-before-day-1).
- Day 1 only uses Firebase Hosting, so no billing account is required yet.
- **Before Day 2:** Upgrade the `course-1` Firebase project to the **Blaze plan**
  (Spark blocks Cloud Functions deploys) and set budget alerts at $5 / $10 / $20.
  Day 2 deploys the Express API as a 2nd-gen Cloud Function with `firebase deploy`.

## Schedule (90 min)

| Time | Phase | What |
| ---- | ----- | ---- |
| 0–10 min | Kickoff | What we're building, how every day ends (live URL + proof) |
| 10–55 min | Lab | Init Firebase Hosting, build `index.html` in OpenCode Desktop, test locally, deploy via OpenCode Desktop |
| 55–60 min | Wrap | Confirm the live URL |
| 60–90 min | Proof | Open on phone over cellular data + Lighthouse mobile audit |

## Lab (60 min)

Run terminal steps from `day-01/`. Building and deployment are directed through
**OpenCode Desktop**.

### 1. Initialise Firebase Hosting

```bash
firebase login
firebase init hosting
```

Answers: public directory `public` · single-page app `Yes` · GitHub Actions `No` ·
overwrite `index.html` `No`.

> **Windows PowerShell says “running scripts is disabled”?** Use `firebase.cmd`
> instead of `firebase` for every Firebase command (for example
> `firebase.cmd login`, `firebase.cmd init hosting`,
> `firebase.cmd emulators:start --only hosting`), or run
> `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned` once and reopen the
> terminal.

### 2. Build the storefront UI with OpenCode Desktop

Open **OpenCode Desktop**, sign in, select a model, and open the `day-01/` folder
as the workspace. Paste this prompt into a new session:

> Build a fast, mobile-first Storefront UI in `public/index.html` with Tailwind CSS
> CDN, search bar, and dark mode toggle.

Requirements for the page:

- Loads Tailwind via CDN; no build step
- Mobile-first layout (360–390px wide)
- ApnaBazzar header + a few sample product cards (hardcoded is fine)
- Search bar that filters the sample products client-side
- Dark mode toggle that persists across reloads
- No console errors

### 3. Test locally

```bash
firebase emulators:start --only hosting
```

Open `http://localhost:5000`, check mobile viewport in DevTools, toggle dark mode,
type in search. On Windows, use `firebase.cmd emulators:start --only hosting` if
scripts are disabled.

### 4. Deploy with OpenCode Desktop

Use OpenCode Desktop to deploy instead of typing the command yourself. Paste:

> Deploy this Firebase Hosting site to the live Firebase project
> (`firebase deploy --only hosting`). Give me the live URL and show any errors.

Approve the command OpenCode runs, then open the live URL it reports.

## Proof (30 min)

1. Open the live `https://<PROJECT_ID>.web.app` URL on a phone over cellular data
   (not Wi-Fi) and confirm the page loads.
2. Run Chrome DevTools → **Lighthouse** → **Mobile** against the live URL.
3. Record the score in `day-01/README.md`:

   ```md
   ## Day 1 Lighthouse (mobile)

   Performance: XX · Accessibility: XX · Best Practices: XX · SEO: XX
   ```

4. Show the search bar and dark mode toggle working on the phone.

## Acceptance checklist

- [ ] `day-01/public/index.html` created
- [ ] `firebase.json` configured with `public/` folder
- [ ] Live URL loads on a phone over cellular data
- [ ] Search filters products client-side
- [ ] Dark mode toggle works and persists
- [ ] Lighthouse mobile score recorded

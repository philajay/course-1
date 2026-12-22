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

### 1. Install Git and clone the course repo

The course repo is public, so you can clone it before installing anything else.

- Check Git: `git --version`
- If Git is missing:
  - **macOS:** `xcode-select --install` (or download from
    [git-scm.com](https://git-scm.com/downloads))
  - **Windows:** download and install [Git for Windows](https://git-scm.com/downloads)
- Set your Git identity (used for commits on every day):

  ```bash
  git config --global user.name "Your Name"
  git config --global user.email "you@example.com"
  ```

- Clone the repo and enter it:

  ```bash
  git clone https://github.com/philajay/course-1.git
  cd course-1
  ```

### 2. Install Node.js and Firebase CLI

Run the installer script from the repo root (`course-1/`):

- **macOS:** `bash scripts/install-macos.sh`
- **Windows:** `powershell -ExecutionPolicy Bypass -File scripts\install-windows.ps1`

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

  For git push later, make sure your GitHub account has access to the course
  repo (collaborator invite) or work on your own fork.

### Verify everything is installed

Run these from `course-1/` in a new terminal and confirm each prints a
version/email:

```bash
git --version
node --version       # v20 or higher
npm --version
firebase --version
firebase login       # opens browser if not signed in
```

Also open **OpenCode Desktop**, sign in, and confirm a model is selected.

### Accounts & billing

- Billing guardrails are in place — see
  [Instructor Ops](../docs/course-details.md#-instructor-ops-student-access--billing-guardrails-setup-before-day-1).
- Day 1 only uses Firebase Hosting, so no Cloud Run, Cloud SQL, or billing account
  is required yet.

## Schedule (90 min)

| Time | Phase | What |
| ---- | ----- | ---- |
| 0–10 min | Kickoff | What we're building, how every day ends (live URL + proof) |
| 10–55 min | Lab | Init Firebase Hosting, build `index.html` in OpenCode Desktop, test locally, deploy via OpenCode Desktop |
| 55–60 min | Wrap | Commit and push via OpenCode Desktop, confirm the live URL |
| 60–90 min | Proof | Open on phone over cellular data + Lighthouse mobile audit |

## Lab (60 min)

Run terminal steps from `day-01/`. Building, deployment, and git push are all
directed through **OpenCode Desktop**.

### 1. Initialise Firebase Hosting

```bash
firebase login
firebase init hosting
```

Answers: public directory `public` · single-page app `No` · GitHub Actions `No` ·
overwrite `index.html` `No`.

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
type in search.

### 4. Deploy with OpenCode Desktop

Use OpenCode Desktop to deploy instead of typing the command yourself. Paste:

> Deploy this Firebase Hosting site to the live Firebase project
> (`firebase deploy --only hosting`). Give me the live URL and show any errors.

Approve the command OpenCode runs, then open the live URL it reports.

### 5. Commit and push with OpenCode Desktop

Use OpenCode Desktop for git as well. Paste:

> Stage the `day-01` changes, commit with the message
> `day-01: live storefront UI on Firebase Hosting`, and push the current branch
> to the course repository.

Review the diff OpenCode shows you before approving the commit and push.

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

- [ ] `day-01/public/index.html` committed
- [ ] `firebase.json` committed, `public/` folder configured
- [ ] Live URL loads on a phone over cellular data
- [ ] Search filters products client-side
- [ ] Dark mode toggle works and persists
- [ ] Lighthouse mobile score recorded

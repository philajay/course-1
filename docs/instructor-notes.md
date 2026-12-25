# Instructor Notes — Student Setup & OpenCode

Notes for instructors to share before Day 1. Students need Git, Node.js,
Firebase CLI, and OpenCode installed, plus an OpenCode subscription for the labs.
Day 2 onward also requires the Firebase project on the **Blaze plan**.

## 1. Install Git, Node.js, and Firebase CLI

Use the installer script for the student's OS (run from the repo root):

- **macOS**

  ```bash
  bash scripts/install-macos.sh
  ```

- **Windows** (PowerShell)

  ```powershell
  powershell -ExecutionPolicy Bypass -File scripts\install-windows.ps1
  ```

  Or run it directly from GitHub without cloning first:

  ```powershell
  irm https://raw.githubusercontent.com/philajay/course-1/main/scripts/install-windows.ps1 | iex
  ```

The scripts install Git, Node.js, and Firebase CLI, then print the installed
versions. If a terminal was open during install, close and reopen it before
running `firebase login`. Day 2's Functions deploy uses `firebase deploy`; later
lessons that need `gcloud` (Pub/Sub emulator, Secret Manager) will cover
installing it then.

If Homebrew is missing on macOS, the script installs it (this prompts for the
student's password). On Windows, `winget` comes from the Microsoft Store's
**App Installer**.

## 2. Download OpenCode Desktop

OpenCode is the coding agent students use for every lab. Students should
download and install the **OpenCode Desktop** app. Download page:
[opencode.ai/docs](https://opencode.ai/docs/)

- **macOS — Apple silicon:** [download .dmg](https://opencode.ai/update/api/latest/desktop/opencode/opencode-desktop-mac-arm64.dmg)
- **macOS — Intel:** [download .dmg](https://opencode.ai/update/api/latest/desktop/opencode/opencode-desktop-mac-x64.dmg)
- **Windows — x64:** [download .exe](https://opencode.ai/update/api/latest/desktop/opencode/opencode-desktop-win-x64.exe)
- **Windows — ARM64:** [download .exe](https://opencode.ai/update/api/latest/desktop/opencode/opencode-desktop-win-arm64.exe)

Install it like any other desktop app and open it. No CLI install is needed for
the course.

## 3. Create an OpenCode account and buy a subscription

1. Open [opencode.ai/console/signup](https://opencode.ai/console/signup) and
   create an account.
2. Subscribe to **OpenCode Go** — **$10/month** (+ applicable tax) at
   [opencode.ai/console/go](https://opencode.ai/console/go). It includes access
   to curated open-weight models with generous usage limits for coding agents.
   **Go Plus** ($40/month) has higher limits if a student needs more.
3. Alternative: skip the subscription and use pay-as-you-go **Console** credits
   at [opencode.ai/console](https://opencode.ai/console) → **Billing** → add
   credits. There are also free models with daily limits, but Go is recommended
   for class labs.
4. Open **OpenCode Desktop** and sign in with the OpenCode account so the app
   can use the subscription. Pick a model in the app before starting the lab.

Pricing and model availability can change — confirm on
[opencode.ai/console/go](https://opencode.ai/console/go) before class.

## 4. Day-1 instructor checklist

- [ ] Every student ran the installer script and can show `node --version`,
      `git --version`, and `firebase --version`
- [ ] Every student installed OpenCode Desktop and signed in
- [ ] Every student has selected a model in the app
- [ ] Students have run `firebase login` and been assigned/added to a Firebase
      project (`PROJECT_ID`)
- [ ] Billing guardrails are in place — see
      [Instructor Ops](./course-details.md#-instructor-ops-student-access--billing-guardrails-setup-before-day-1)

## 5. Before Day 2 — Upgrade each project to Blaze

Day 2 deploys the Express API as a 2nd-gen Cloud Function and requires the
**Blaze plan** (Spark blocks Functions deploys).

- [ ] Every student's Firebase project is upgraded from Spark to Blaze.
- [ ] Budget alerts are set at $5 / $10 / $20.
- [ ] Every student can open the project in the Firebase Console and has
      already run `firebase login`.
- [ ] Remind students that Cloud Functions options will use
      `maxInstances: 2` / `memory: "256MiB"` / `minInstances: 0` to keep costs
      low.

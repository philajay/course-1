# 🛒 ApnaBazzar: Complete 12-Week Curriculum Blueprint

Production Stack: Next.js + Tailwind CSS (Firebase Hosting) • Node.js Express (Google Cloud Run) • PostgreSQL (Firebase Data Connect / Cloud SQL) • Firebase Auth • Google Cloud Pub/Sub • Cloud Functions for Firebase (2nd Gen) • Playwright • GitHub Actions

## Core Program Rules

1. **Live Server Push Every Day:** Every session ends with deploying working code to a live public HTTPS URL (https://.web.app) and verifying it on a smartphone.
2. **Measurable Gain Every Day:** Every lesson proves a concrete Before → After improvement in speed, UX, reliability, or engineering velocity.
3. **3-Month Progression:**
   - Month 1 (Weeks 1–4): Build & Ship Fast ("Vibe Coding" → Full-Stack Cloud App, ApnaBazzar v1.0)
   - Month 2 (Weeks 5–8): Transition to Agentic SDLC (specs/, Separate QA/Coding Agents, Local Playwright, Self-Healing Loop, ApnaBazzar v2.0)
   - Month 3 (Weeks 9–12): Event-Driven Cloud Scale (Pub/Sub, 2nd Gen Cloud Functions, GitHub Actions CI/CD, 500-User Load Testing, ApnaBazzar v3.0)

## 🔐 Instructor Ops: Student Access & Billing Guardrails (Setup Before Day 1)

Never share your Billing Account with students or ask beginners for credit cards:

- Option A (1 Project per Student — Small Cohort / Edu Credits): Create ab-student-projects (or use $50 Google Cloud Education Grants). Grant student Gmail accounts project-level deploy roles only (Firebase Hosting Admin, Firebase Data Connect Admin, Cloud Run Admin, Cloud Build Editor, Service Account User) — never Billing Account User.
- Option B (1 Shared Cohort Project — 20–40 Students on 1 Card): Use 1 project (apnabazzar-cohort) with individual Firebase Hosting sites (-ab.web.app), individual Cloud Run services (api-), and 1 shared db-f1-micro Cloud SQL instance (~$9/mo) holding separate schemas/DBs per student.
- Mandatory Cloud Run Flags on Every Deploy: --min-instances=0 --max-instances=2 --memory=256Mi (scales to $0 when idle and prevents runaway container billing). Set GCP Budget Alerts at $5 / $10 / $20.

## 📚 Month 1: From Zero to Live Cloud-Backed Storefront (v0.1 → v1.0)

### 📅 Week 1: Live Frontend + Node.js Server on Google Cloud

Weekly Milestone: Go from an empty folder to a live ApnaBazzar v0.1 storefront on https://.web.app backed by a persistent Node.js Express server on Google Cloud Run.

#### Day 1: Empty Folder → Live Global HTTPS App

- **Daily Gain:** Local file (0 public users) → Live HTTPS app on Google's Global CDN in <60 mins
- **Ships Today:** public/index.html deployed to Firebase Hosting.
- **60-Min Lab:** Run firebase init hosting (public/). Prompt agent (opencode / cursor / Gemini CLI): "Build a fast, mobile-first Storefront UI in public/index.html with Tailwind CSS CDN, search bar, and dark mode toggle." Test locally, then push: firebase deploy --only hosting.
- **30-Min Proof:** Open https://.web.app on a smartphone over cellular data; record Day-1 Lighthouse mobile score.

#### Day 2: Static Page → Live Node.js Server on Google Cloud Run

- **Daily Gain:** Hardcoded HTML → Live Node.js Express server (/api/items) serving dynamic JSON
- **Ships Today:** backend/server.js (Express on PORT || 8080) deployed to Cloud Run, wired via firebase.json /api/** rewrite (zero CORS).
- **60-Min Lab:** Prompt agent to create /backend (server.js + package.json) with GET /api/items returning 6 JSON items and update public/index.html to fetch('/api/items') with skeletons. Wire firebase.json rewrite to apnabazzar-api. Deploy: gcloud run deploy apnabazzar-api --source . --region us-central1 --allow-unauthenticated --min-instances=0 --max-instances=2 --memory=256Mi + firebase deploy --only hosting.
- **30-Min Proof:** Hit /api/items in Chrome; edit an item in server.js, redeploy Cloud Run only, and prove the live UI updates without touching index.html.

#### Day 3: 6 Sample Items → Live External Catalog + Smart Debounced Search

- **Daily Gain:** 6 static text items → 30+ live products with photos, prices & debounced search (~80% fewer wasted API calls)
- **Ships Today:** Node.js GET /api/items?q= proxying https://dummyjson.com/products + 300ms debounced search in public/index.html.
- **60-Min Lab:** Prompt agent to connect GET /api/items?q= to dummyjson.com/products (/search?q=...), returning clean { id, title, price, category, thumbnail, stock }, and update UI with product thumbnails + 300ms input debounce. Redeploy Cloud Run + Hosting.
- **30-Min Proof:** Type "phone" in live search while watching DevTools Network Tab: prove only 1 API call fires instead of 5 keystroke calls.

#### Day 4: Blank Screen on Server Drop → 0% Crash Rate (<15ms Fallback)

- **Daily Gain:** Broken UI on offline or 500 error → 0% crash rate with <15ms cached fallback + Retry toast
- **Ships Today:** Browser localStorage snapshot cache + 3s AbortController timeout + ?fail=true simulated 500 switch in Node.js.
- **60-Min Lab:** Add ?fail=true on GET /api/items returning 500. Update public/index.html to cache valid responses in localStorage and immediately render cached items + red "Live updates paused" Retry banner on timeout/offline/500. Deploy both.
- **30-Min Proof:** Toggle DevTools Offline (and test ?fail=true) on the live URL: prove <15ms catalog render with zero uncaught console errors.

#### Day 5: Catalog Demo → Live ApnaBazzar v0.1 + Real-Time Cloud Logs

- **Daily Gain:** Browse-only catalog → Interactive ApnaBazzar v0.1 with 0ms Add-to-Cart & live Cloud Run logs
- **Ships Today:** Category filter pills + slide-out Cart Drawer (+/-, subtotal) + POST /api/cart-events on Node.js.
- **60-Min Lab:** Prompt agent to add category pills and slide-out Cart Drawer in public/index.html, and POST /api/cart-events (express.json()) in backend/server.js logging structured JSON cart actions. Deploy Cloud Run + Hosting.
- **30-Min Proof:** Shop live on a smartphone (verify 0ms UI lag) while watching real POST /api/cart-events JSON arrive in Google Cloud Console → Cloud Run → Logs.

### 📅 Week 2: Mastering Git Safely (With Daily Live Pushes)

Weekly Milestone: Master Git’s mental model (HEAD, branches, restore vs revert, PRs, merge conflicts, branch protection) while shipping ApnaBazzar v0.2—keeping infra simple (firebase deploy / gcloud run deploy, no CI/CD YAML yet).

#### Day 6: Git Savepoints — Working Tree, Staging & Commits

- **Git Focus:** .git/, Working Directory → Staging (git add) → Commit (git commit), git status, git diff, .gitignore.
- **Daily Gain:** Unversioned folder → Clean Git savepoints + Live Cart Savings & Free-Delivery Progress Bar
- **Ships Today:** "Free Express Delivery at ₹499" progress bar & savings breakdown in Cart Drawer.
- **60-Min Lab:** Create .gitignore (node_modules/, .env, .firebase/), git init, commit baseline v0.1. Prompt agent to add Free Delivery progress bar + savings summary; inspect git diff in VS Code before staging & committing #2; deploy Hosting.
- **30-Min Proof:** Walk through git log --oneline explaining the 3 Git zones; watch the progress bar fill up live on phone.

#### Day 7: Branching & HEAD — Safe Features + Live Preview URL

- **Git Focus:** Movable branch pointers, HEAD, git checkout -b, switching branches without losing work.
- **Daily Gain:** Risky edits on live main → Isolated feature branch tested on a live Preview URL with 0% risk to production ⚡
- **Ships Today:** Flash Deals countdown banner on a Firebase Hosting Preview Channel (firebase hosting:channel:deploy flash-deals).
- **60-Min Lab:** git checkout -b feature/flash-deals. Prompt agent to add top Flash Deals countdown banner. Commit, switch back to main (watch banner vanish cleanly), switch back to branch, and run firebase hosting:channel:deploy flash-deals.
- **30-Min Proof:** Open both live URLs side-by-side on phone/laptop proving Preview URL has Flash Deals while production main stayed untouched.

#### Day 8: Time Travel & Undo (restore vs reset vs revert)

- **Git Focus:** Local discard (git restore), local history rewrite (git reset --soft/--hard), safe shared rollback (git revert).
- **Daily Gain:** Panic when breaking code → <30-second confident recovery back to a healthy live site
- **Ships Today:** Recovered healthy main with feature/flash-deals merged live.
- **60-Min Lab:** Drill 1: recklessly scramble public/index.html → inspect git diff → undo in 1s via git restore. Drill 2: break /api/items, commit it, then safely reverse via git revert HEAD --no-edit. Merge feature/flash-deals into main and deploy Hosting.
- **30-Min Proof:** Timed 30s recovery drill + explanation of restore vs reset vs revert; confirm live site shows Flash Deals cleanly.

#### Day 9: GitHub Remotes, Pull Requests & Merge Conflicts

- **Git Focus:** origin, push/pull, Pull Requests, resolving `<<<<<<<` / `=======` / `>>>>>>>` in VS Code Merge Editor.
- **Daily Gain:** Solo coding → 2 devs shipping Sort-by-Price + Low-Stock Badges simultaneously onto live URL
- **Ships Today:** Sort by Price dropdown + "🔥 Only X left!" low-stock badges merged onto live main.
- **60-Min Lab:** Push repo to GitHub; pair up as collaborators. Partner A builds feature/sort-price and Partner B builds feature/stock-badges in the same catalog block of public/index.html. Merge PR #1, pull main into PR #2 to trigger a real Merge Conflict, resolve carefully keeping both features, merge, and deploy Hosting.
- **30-Min Proof:** Walk through resolved conflict in GitHub PR; verify both sorting and stock badges work together on live .web.app.

#### Day 10: Branch Protection, Peer Reviews & ApnaBazzar v0.2

- **Git Focus:** GitHub Branch Protection (block direct pushes to main, require 1 peer approval), reading diffs as a reviewer, Conventional Commits.
- **Daily Gain:** Unchecked pushes to main → Peer-reviewed ApnaBazzar v0.2 live with Cart Counter Badge & Promo Engine
- **Ships Today:** Live Cart Counter Badge + POST /api/promo (APNA20 = 20% off) on Cloud Run Node.js.
- **60-Min Lab:** Enable Branch Protection on main (verify direct push is blocked). On feature/promo-and-badge, add POST /api/promo (APNA20) in server.js + promo input & cart badge in public/index.html. Open PR, get peer LGTM, Squash & Merge, pull main, and deploy Cloud Run + Hosting.
- **30-Min Proof:** Defend PR history; demo live phone flow applying APNA20 against Cloud Run.

### 📅 Week 3: Owning Your Data with Firebase Data Connect (PostgreSQL)

Weekly Milestone: Ditch dummyjson.com and move ApnaBazzar onto your own Cloud SQL for PostgreSQL database via Firebase Data Connect—ending with customers placing real SQL orders from their phones (ApnaBazzar v0.5).

#### Day 11: Turn On Firebase Data Connect + Seed products Table

- **DB Focus:** Relational products table, column types, replacing external APIs with Cloud SQL PostgreSQL.
- **Daily Gain:** Borrowed dummyjson API (~400ms, uneditable) → Your own Cloud SQL catalog (<100ms); edit price in DB & see it live on phone
- **Ships Today:** dataconnect/schema/schema.gql (Product @table) + ListProducts query + Node.js GET /api/items reading PostgreSQL.
- **60-Min Lab:** Run firebase init dataconnect. Define Product (id, title, price, stockQty, category, imageUrl) and ListProducts query; seed 15 ApnaBazzar items locally & deploy (firebase deploy --only dataconnect). Update GET /api/items in backend/server.js to query Data Connect; redeploy Cloud Run.
- **30-Min Proof:** Edit a product price in Firebase Console → Data Connect, refresh phone, and watch live price update with zero code redeploy.

#### Day 12: Live Inventory Control (POST /api/products) + "Sold Out" Blocking

- **DB Focus:** INSERT/UPDATE mutations; enforcing stockQty === 0 across DB, API, and UI.
- **Daily Gain:** Code deploy needed to change catalog → Add items or toggle Sold Out from browser in 2s
- **Ships Today:** CreateProduct & UpdateProductStock mutations + POST /api/products & PATCH /api/products/:id + public/admin.html + "Sold Out" card states.
- **60-Min Lab:** Add mutations & Express routes; build public/admin.html (Add Product form + quick stock buttons); update public/index.html to disable Add to Cart when stockQty === 0. Deploy Data Connect, Cloud Run, and Hosting.
- **30-Min Proof:** Add "Cold Brew Coffee" and zero out an item in /admin.html on laptop → refresh phone and verify new item appears and 0-stock item is blocked.

#### Day 13: Relational Tables (users, orders, order_items Join Table)

- **DB Focus:** 1-to-Many (User → Orders) & Join Table (Order ↔ OrderItem ↔ Product), Primary/Foreign Keys, snapshotting unitPrice.
- **Daily Gain:** Zero order memory → Clean relational SQL tables linking customers, orders, and line items
- **Ships Today:** User, Order, OrderItem @table definitions + ListOrdersWithItems query + GET /api/orders + public/orders.html.
- **60-Min Lab:** Add relational @ref tables (OrderItem stores quantity + unitPrice), seed 2 users + 1 sample order, expose GET /api/orders, and build /orders.html. Deploy Data Connect, Cloud Run, Hosting.
- **30-Min Proof:** Explain why OrderItem snapshots unitPrice separately from Product.price; inspect live joined JSON at /api/orders and /orders.html.

#### Day 14: Database Integrity (FOREIGN KEY, CASCADE & Negative-Stock Guards)

- **DB Focus:** Referential integrity, onDelete: CASCADE, blocking negative/invalid data at Data Connect & Node.js layers.
- **Daily Gain:** Negative stock & orphan order rows possible → Database & server reject illegal writes automatically
- **Ships Today:** onDelete: CASCADE on OrderItem → Order + @check/Node.js guards (stockQty >= 0, price > 0, quantity > 0, valid FKs).
- **60-Min Lab:** Update schema.gql with onDelete: CASCADE and add strict validation guards in backend/server.js + Data Connect. Deploy Data Connect + Cloud Run.
- **30-Min Proof** ("Break-It" Drill): Fire invalid requests (stockQty: -5, fake productId) → prove 400/FK rejection; delete a test order → prove OrderItem children cascade-delete cleanly.

#### Day 15: Real SQL Checkout (POST /api/checkout) — Place Orders from Your Phone

- **DB Focus:** Server-authoritative total calculation (never trusting browser prices), multi-table order inserts, stock decrement.
- **Daily Gain:** Checkout button does nothing → Real orders saved permanently in Cloud SQL from students' phones
- **Ships Today:** POST /api/checkout + Data Connect checkout mutations + Order Confirmed receipt modal & live /orders.html (ApnaBazzar v0.5).
- **60-Min Lab:** Add Data Connect checkout mutations; build POST /api/checkout in Node.js (looks up real DB prices/stock, applies APNA20, inserts Order + OrderItems, decrements stock). Wire Place Order button in public/index.html. Deploy all 3 targets.
- **30-Min Proof:** Order on phone with APNA20, view Order Confirmed receipt, reload /orders.html to prove persistence, and verify stockQty dropped in PostgreSQL.

### 📅 Week 4: Next.js Storefront, Firebase Auth & ApnaBazzar v1.0

Weekly Milestone: Upgrade raw HTML pages to Next.js (App Router), add 1-tap Google Login (Firebase Auth) synced to PostgreSQL, lock down /orders and /admin with firebase-admin, and launch ApnaBazzar v1.0.

#### Day 16: Vanilla HTML → Modular Next.js Storefront

- **UI Focus:** React components (Navbar, ProductCard, CategoryFilter, CartSidebar) + Next.js App Router (/, /orders, /admin) with output: 'export' & "cleanUrls": true in firebase.json.
- **Daily Gain:** 3 clunky HTML pages (full white-flash reload) → Instant 0ms client-side navigation live on phone
- **Ships Today:** Next.js + Tailwind app (frontend/out) deployed to Firebase Hosting.
- **60-Min Lab:** Create Next.js app in frontend/, port UI into clean components wired to /api/*, build (npm run build), and deploy Hosting.
- **30-Min Proof:** Tap Store → Orders → Admin on phone proving 0ms route switches in DevTools Network Tab.

#### Day 17: Persistent CartContext + Reload & Tab Survival

- **State Focus:** React Context (CartContext.tsx) with hydration-safe localStorage sync across routes.
- **Daily Gain:** Cart resets across routes/reloads → 100% cart & promo survival across tabs & browser restarts
- **Ships Today:** Global CartContext powering live Navbar Cart Badge & Drawer across all pages.
- **60-Min Lab:** Implement CartContext.tsx (items, addItem, updateQty, promoCode, clearCart) synced in useEffect. Build & deploy Hosting.
- **30-Min Proof:** Add 3 items + APNA20 on phone, close browser tab completely, reopen https://.web.app, and prove cart & discount survive intact.

#### Day 18: 1-Tap Customer Login (Firebase Authentication)

- **Auth Focus:** Firebase Auth (Google Sign-In + Email/Password) + syncing verified customers into PostgreSQL users.
- **Daily Gain:** Hardcoded dummy user → Real 1-tap Google login creating customer profiles in Cloud SQL
- **Ships Today:** AuthContext.tsx Sign-In UI + POST /api/auth/sync on Cloud Run Node.js (firebase-admin using Application Default Credentials).
- **60-Min Lab:** Enable Google & Email providers in Firebase Console (whitelist .web.app). Build AuthContext.tsx calling POST /api/auth/sync on login; implement POST /api/auth/sync in server.js to verify token and upsert User in Data Connect. Deploy Cloud Run + Hosting.
- **30-Min Proof:** Tap Sign in with Google on phone and verify your real name & email row instantly appears in Data Connect users table.

#### Day 19: Private Orders & Locked Admin (verifyIdToken Middleware)

- **Security Focus:** Express requireAuth (admin.auth().verifyIdToken) & requireAdmin (ADMIN_EMAILS env var) enforcing backend security.
- **Daily Gain:** Anyone can read all orders & open /admin → Cryptographically locked user-only /orders & admin-only /admin
- **Ships Today:** Secured /api/checkout, /api/orders, and /api/products routes + Next.js Authorization: Bearer headers.
- **60-Min Lab:** Add requireAuth & requireAdmin in server.js (scoping orders to req.user.uid). Attach ID tokens in Next.js API helper; prompt guests to sign in at checkout. Deploy Cloud Run (--set-env-vars ADMIN_EMAILS=...) + Hosting.
- **30-Min Proof** ("Hack-It" Drill): Unauthenticated /api/orders → 401; non-admin /admin mutation → 403; two students order on phones and prove each sees only their own orders.

#### Day 20: Mobile Polish & Month 1 Capstone (ApnaBazzar v1.0)

- **Quality Focus:** Eliminating layout shift (CLS), shimmer skeletons, empty states, toast feedback, mobile Lighthouse optimization.
- **Daily Gain:** Rough prototype → Polished, authenticated, SQL-backed ApnaBazzar v1.0 (90+ Mobile Lighthouse)
- **Ships Today:** ApnaBazzar v1.0 milestone release.
- **60-Min Lab:** Run Lighthouse Mobile audit, fix top 3 perf/UX issues, add shimmer skeletons & toast alerts, merge PR, deploy Hosting (+ Cloud Run).
- **30-Min Proof** (Month 1 Demo): 5-minute live cellular phone demo: Sign in → Search/Sort → Cart + APNA20 → SQL Checkout → Personal /orders → Verify DB rows → Show 90+ Mobile Lighthouse score.

## 📚 Month 2: Agentic SDLC, Real-Time Ops & Self-Healing QA (v1.5 → v2.0)

### 📅 Week 5: Spec-Driven Engineering (AGENTS.md + specs/) → Bulletproof Order Engine

Weekly Milestone: Transition from Vibe Coding to Agentic SDLC: individual feature branches lead with specs/.md (spec: commit), separate QA Agent & Coding Agent passes (Coding Agent never edits tests/), shipped live daily.

#### Day 21: Why Vibe Coding Breaks + AGENTS.md / specs/ & Live Order Tracker

- **SDLC Shift:** Demo a vague prompt breaking order states on a throwaway branch; lock in AGENTS.md + specs/01-order-state-machine.md.
- **Daily Gain:** AI guessing states → Spec-locked Order State Machine + 5-step Live Order Tracker on /orders
- **Ships Today:** backend/orderStateMachine.js (PENDING → PAID → PACKED → DISPATCHED → DELIVERED / CANCELLED) + visual 5-step Tracker UI.
- **60-Min Lab:** Branch feature/order-tracker; commit AGENTS.md + specs/01-order-state-machine.md. Coding Agent implements state machine + /orders tracker strictly from specs. Merge PR & deploy Cloud Run + Hosting.
- **30-Min Proof:** View 5-step Order Tracker live on phone /orders; prove illegal jump (PENDING → DELIVERED) returns 400.

#### Day 22: Spec-Driven Atomic Stock Locking (0% Oversell Checkout)

- **SDLC Shift:** QA Agent (fresh chat reading only specs/02-atomic-checkout.md) writes concurrency/stock API tests first; Coding Agent implements atomic checkout until green without editing tests.
- **Daily Gain:** Simultaneous buys oversell stock to -1 → 0% overselling + clean "409 Just Sold Out" toast
- **Ships Today:** Data Connect @transaction atomic stock decrement + 409 Conflict alert UI in CartSidebar.tsx.
- **60-Min Lab:** Branch feature/atomic-checkout; commit specs/02-atomic-checkout.md. QA Agent writes test → fails RED → Coding Agent upgrades POST /api/checkout & mutation with @transaction + 409 UI toast → passes GREEN. Merge PR & deploy Data Connect, Cloud Run, Hosting.
- **30-Min Proof:** Set stock to 1 in /admin; 2 phones tap Place Order on "3, 2, 1, Tap!" → 1 succeeds, 1 gets Just Sold Out toast, PostgreSQL stock = 0.

#### Day 23: Validated Status Transitions + 1-Tap "Cancel & Auto-Restock"

- **SDLC Shift:** Spec-first side effects (specs/03-cancel-restock.md): cancelling is allowed only in PENDING/PAID and atomically increments stockQty back.
- **Daily Gain:** Orders stuck in PENDING forever → Validated PATCH /api/orders/:id/status + 1-tap Cancel & Auto-Restock live
- **Ships Today:** PATCH /api/orders/:id/status (owner cancel / admin advance) + "Cancel Order" button on /orders.
- **60-Min Lab:** Branch feature/cancel-restock; commit spec → QA Agent writes API tests → Coding Agent implements PATCH /status + atomic restock + UI Cancel button. Merge PR & deploy Data Connect, Cloud Run, Hosting.
- **30-Min Proof:** Order 1 item on phone (stock drops 5 → 4), tap Cancel Order (4 → 5 live), prove cancelling a DISPATCHED order returns 400.

#### Day 24: Double-Tap-Proof Idempotent Checkout (idempotencyKey)

- **SDLC Shift:** Spec edge-case defense (specs/04-idempotent-checkout.md): prevent slow-4G double-taps from charging or creating duplicate orders.
- **Daily Gain:** Double-tap creates duplicate orders → 0% duplicates via idempotencyKey + itemized server-verified receipts
- **Ships Today:** Unique idempotencyKey on Order + deduplicated POST /api/checkout + itemized { subtotal, discount, tax, total } receipt.
- **60-Min Lab:** Branch feature/idempotent-checkout; commit spec → QA Agent adds duplicate-key test → Coding Agent updates schema.gql, POST /api/checkout, and CartSidebar UUID generation. Merge PR & deploy all 3 targets.
- **30-Min Proof:** Replay identical POST /api/checkout payload + idempotencyKey 3 times in Thunder Client: prove only 1 order is created and stock drops once.

#### Day 25: Spec-to-Test API Verification (<2s Pre-Deploy Gate)

- **SDLC Shift:** Closed-loop npm test gate (node --test in backend/tests/) testing every Week 5 spec rule in <2 seconds before any Cloud Run deploy.
- **Daily Gain:** 10 mins manual endpoint clicking → 100% of API rules & security verified in <2s
- **Ships Today:** GET /api/health ({ ok: true, db: "connected" }) + hardened backend/server.js.
- **60-Min Lab:** Add GET /api/health and consolidate backend/tests/spec-check.test.js covering Days 21–24 (401/403/409/400/idempotency/restock). Deploy Cloud Run.
- **30-Min Proof:** Plant a bug in orderStateMachine.js, watch npm test catch it in <2s, restore, show green suite + live /api/health.

### 📅 Week 6: Contract-First Real-Time Ops & AI Audit Gate

Weekly Milestone: Ship a <300ms Real-Time Dark Store Dispatcher (/dispatcher) using Node.js Server-Sent Events (SSE) on Cloud Run, adding a pre-merge AI Code-Review Audit gate (ApnaBazzar v1.8).

#### Day 26: Spec-First Kanban Dispatcher UI (/dispatcher) + Admin Guard

- **SDLC Shift:** Branch → specs/05-dispatcher-kanban.md → QA Agent (403 admin test) → Coding Agent → PR.
- **Daily Gain:** Managers hunting flat order lists → 1-glance 4-column Dark Store Kanban live on .web.app
- **Ships Today:** Admin-locked GET /api/admin/orders + 4-column /dispatcher (Incoming, Packing, Out for Delivery, Delivered).
- **60-Min Lab:** Commit spec → QA Agent tests 403 for customers → Coding Agent builds GET /api/admin/orders & /dispatcher. Merge PR & deploy Cloud Run + Hosting.
- **30-Min Proof:** View 4-column /dispatcher as Admin on laptop; confirm customer phone gets 403.

#### Day 27: <300ms Live Order Pop-Ups (Node.js SSE Stream on Cloud Run)

- **SDLC Shift:** Latency/reconnect spec (specs/06-realtime-stream.md). Note: Browser EventSource connects directly to the Cloud Run URL (?token=... with CORS) to bypass Firebase Hosting's 60s proxy timeout.
- **Daily Gain:** 5–10s polling lag or F5 refreshes → <300ms live order pop-ups straight from phone checkout to laptop
- **Ships Today:** GET /api/orders/stream SSE broadcaster in server.js + live EventSource listeners in /dispatcher and /orders.
- **60-Min Lab:** Commit spec → implement SSE client registry + 25s heartbeats + event broadcast on checkout/status updates → wire EventSource with cleanup in React. Deploy Cloud Run + Hosting.
- **30-Min Proof:** Split screen: tap Place Order on phone → watch order card pop onto laptop /dispatcher in <300ms with zero refreshes.

#### Day 28: 0ms Optimistic Dispatch Controls + Auto-Rollback

- **SDLC Shift:** Failure-mode spec (specs/07-dispatch-controls.md): UI updates at 0ms for operator speed, but auto-reverts if backend rejects.
- **Daily Gain:** 400ms button spinners → Instant 0ms card movement + live progress update on customer's phone
- **Ships Today:** 1-click "Mark Packed", "Mark Dispatched", "Mark Delivered" controls with optimistic rollback + error toast.
- **60-Min Lab:** Commit spec → QA Agent verifies transition rules + SSE broadcast → Coding Agent wires buttons + optimistic rollback. Deploy Cloud Run + Hosting.
- **30-Min Proof:** Click Pack → Dispatch rapidly on laptop (0ms lag) while customer’s phone /orders tracker advances live; simulate offline API error to prove card snaps back cleanly.

#### Day 29: AI Code-Review Audit + Cloud Run Stack-Trace Diagnostics

- **SDLC Shift:** Mandatory AI Principal Reviewer Audit (@AGENTS.md + @specs/ + git diff) before every PR merge + Cloud Run stack-trace debugging.
- **Daily Gain:** Hidden bugs & opaque 500s → Pre-merge AI PR catch + <60s pinpoint in Google Cloud Run Logs
- **Ships Today:** Structured JSON request/error logger in backend/server.js.
- **60-Min Lab:** Deliberately plant a null-pointer bug + missing auth check on a branch; run a fresh AI Audit Agent over git diff to catch both; trigger crash to inspect stack trace, implement structured JSON error logging, verify green npm test, and deploy Cloud Run.
- **30-Min Proof:** Filter structured JSON logs in Google Cloud Console → Cloud Run → Logs to locate a simulated error line in <60s.

#### Day 30: Full-Cycle Ops Drill & Regression Verification (ApnaBazzar v1.8)

- **SDLC Shift:** Cross-week spec audit ensuring Weeks 5 & 6 tests pass 100% together before release.
- **Daily Gain:** New ops features breaking checkout → Verified Phone ↔ Cloud Run ↔ Dispatcher sync in <500ms per step
- **Ships Today:** ApnaBazzar v1.8 (audio/visual new-order alert badge on /dispatcher, mobile /orders polish).
- **60-Min Lab:** Run npm test, polish new-order alert badge, pass AI PR Audit, deploy Cloud Run + Hosting.
- **30-Min Proof** (Week 6 Demo): Paired 60s Dark Store drill: Student A orders on phone → pops up in <300ms on Student B's laptop → Pack → Dispatch → Deliver → Student A's phone shows DELIVERED live.

### 📅 Week 7: Local Playwright QA Agents (15 Mins Manual → 10 Seconds Bot)

Weekly Milestone: Replace tedious manual UI clicking with local Playwright E2E suites authored by QA Agents (running against Firebase Emulators + live .web.app smoke checks; no GitHub Actions yet).

#### Day 31: Why API Tests Aren't Enough + Installing Playwright

- **SDLC Shift:** Prove "Green API, Broken UI" (backend passes while React UI displays wrong discount). Install Playwright locally in e2e/.
- **Daily Gain:** 15 mins manual UI clicking → 3-second browser catch + fixed Cart discount display live
- **Ships Today:** Fixed Cart promo display edge case deployed to Firebase Hosting.
- **60-Min Lab:** Break discount badge UI temporarily → watch backend/tests pass green → npm init playwright@latest in e2e/ → write fast test catching mismatch → Coding Agent fixes UI → deploy Hosting.
- **30-Min Proof:** Demo the planted bug passing API tests, getting caught by Playwright in 3s, and verify fixed discount live on phone.

#### Day 32: Headless Smoke Testing (Local Harness + Live .web.app Check)

- **SDLC Shift:** Configure playwright.config.ts (BASE_URL || http://localhost:3000) to run headless smoke tests locally and against live production.
- **Daily Gain:** Manually opening 3 tabs per deploy → 1-command headless smoke check verifying live .web.app in <4s
- **Ships Today:** Clean semantic page tags + footer build tag (v1.9) deployed to Firebase Hosting.
- **60-Min Lab:** Write e2e/tests/smoke.spec.ts (asserting /, /orders, /admin render with 0 console/network errors); add & footer tag; deploy Hosting; run BASE_URL=https://<project>.web.app npx playwright test smoke.spec.ts.
- **30-Min Proof:** Watch headless Chrome verify your live .web.app site in <4s; open npx playwright show-report.

#### Day 33: QA Agent Writes Resilient Cart E2E Tests (data-testid)

- **SDLC Shift:** Coding Agent adds data-testid hooks; fresh QA Agent (reading only specs/ + data-testid list) writes e2e/tests/cart.spec.ts.
- **Daily Gain:** Brittle CSS tests breaking on UI tweaks → Resilient QA-Agent Cart E2E suite passing in <5s
- **Ships Today:** data-testid QA anchors & ARIA accessibility labels across storefront components deployed to Hosting.
- **60-Min Lab:** Add data-testid attributes (search-input, add-to-cart-btn, cart-badge, promo-input, apply-promo-btn). Fresh QA Agent writes cart.spec.ts (search, add, APNA20, page.reload() persistence). Deploy Hosting.
- **30-Min Proof:** Run npx playwright test cart.spec.ts --headed live in class watching the bot execute at machine speed.

#### Day 34: Full Customer ↔ Dispatcher E2E Bot (checkout.spec.ts)

- **SDLC Shift:** QA Agent writes dual-context e2e/tests/checkout.spec.ts using seeded Email/Password accounts in the Firebase Auth Emulator (avoiding Google OAuth popup blocks).
- **Daily Gain:** 2-device manual testing → Automated 2-browser E2E bot verifying Checkout ↔ SSE ↔ Dispatcher in ~8s
- **Ships Today:** Checkout button lock / SSE timing polish fixes uncovered by the fast bot, pushed to Cloud Run + Hosting.
- **60-Min Lab:** QA Agent writes 2-context test (Context A buys → Context B /dispatcher sees SSE card & packs → Context A /orders turns PACKED live). Fix any timing glitches exposed; deploy Cloud Run + Hosting.
- **30-Min Proof:** Run npx playwright test checkout.spec.ts --headed watching two Chrome windows sync side-by-side automatically.

#### Day 35: Cross-Browser Suite (Chrome, Firefox, Safari) & Local Pre-Deploy Gate

- **SDLC Shift:** Enable Chromium, Firefox, WebKit (Safari), and Mobile Chrome in playwright.config.ts; add root npm run test:all (<2s API + ~10s E2E) mandatory before deploys.
- **Daily Gain:** Chrome-only testing (breaks on iPhones) → 3-browser + mobile-viewport QA gate in ~10s
- **Ships Today:** Safari/WebKit & mobile-viewport fixes shipped as ApnaBazzar v1.9.
- **60-Min Lab:** Run npx playwright test --workers=4, inspect show-report, fix WebKit/mobile CSS quirks, pass npm run test:all, deploy Hosting + live smoke check.
- **30-Min Proof** (Week 7 Demo): Show all-green multi-browser HTML report + live BASE_URL=https://.web.app smoke check.

### 📅 Week 8: Concurrency Attacks & Self-Healing Loop (ApnaBazzar v2.0)

Weekly Milestone: Uncover subtle multi-user race bugs using Playwright concurrency attacks, feed trace.zip failure bundles back to the Coding Agent to auto-heal, and defend ApnaBazzar v2.0.

#### Day 36: Concurrent User Attacks — Exposing Hidden Race Conditions

- **SDLC Shift:** QA Agent writes e2e/tests/concurrency.spec.ts firing Customer Cancel & Dispatcher Mark Packed on the exact same order simultaneously (Promise.all).
- **Daily Gain:** Sequential tests green while real collisions corrupt DB → Reproducible race catch in <5s
- **Ships Today:** x-request-id correlation headers & collision audit logs deployed to Cloud Run.
- **60-Min Lab:** Build concurrency.spec.ts proving Cancel-vs-Pack collision corrupts state; add x-request-id logging in server.js; deploy Cloud Run.
- **30-Min Proof:** Run concurrency.spec.ts live and watch it expose the race condition in <5s.

#### Day 37: Forensic Trace Capture (trace.zip + Failure Bundle)

- **SDLC Shift:** Enable trace: 'retain-on-failure' + screenshot: 'only-on-failure' and build scripts/export-failure.js packaging stack traces, network payloads, and screenshots into failure-context.md.
- **Daily Gain:** Vague bug reports → Complete visual timeline + JSON payload + stack trace packaged for AI repair
- **Ships Today:** Frontend 409 Conflict Auto-Sync UI on /orders & /dispatcher (loser auto-refreshes to true order status) deployed to Hosting.
- **60-Min Lab:** Run failing concurrency test, inspect npx playwright show-trace, build export-failure.js, and add 409 auto-sync UI in Next.js. Deploy Hosting.
- **30-Min Proof:** Scrub Playwright Trace Viewer frame-by-frame to the exact collision millisecond.

#### Day 38: The Self-Healing Agent Loop (Trace → Patch → Green)

- **SDLC Shift:** Feed @failure-context.md, @specs/, and @backend/server.js (locking e2e/ and backend/tests/) to Coding Agent to auto-generate an optimistic SQL status lock fix.
- **Daily Gain:** Hours debugging race conditions → <5-min AI trace-to-patch fix verified green by Playwright
- **Ships Today:** Race-proof PATCH /api/orders/:id/status (PostgreSQL @transaction + expectedCurrentStatus returning 409 to loser) deployed to Cloud Run.
- **60-Min Lab:** Run self-healing prompt → agent patches server.js → re-runs concurrency.spec.ts until green → verify git diff e2e/ backend/tests/ is clean → merge PR & deploy Cloud Run.
- **30-Min Proof:** Run concurrency.spec.ts (green!) + live 2-phone countdown drill (Cancel vs Pack): only 1 wins and the loser auto-syncs cleanly.

#### Day 39: Full-Suite Cross-Browser Verification & ApnaBazzar v2.0 Release

- **SDLC Shift:** Execute full local pre-release gate (npm run test:all = API + 3-browser Playwright + Concurrency), fix any flaky timings, tag v2.0.0.
- **Daily Gain:** Unverified manual patches → 100% green cross-browser + concurrency gate protecting ApnaBazzar v2.0
- **Ships Today:** ApnaBazzar v2.0 release across Data Connect, Cloud Run, and Firebase Hosting.
- **60-Min Lab:** Run npm run test:all, tag v2.0.0, deploy all targets, run live .web.app smoke check.
- **30-Min Proof:** Present green multi-browser + concurrency Playwright report alongside live production smoke verification.

#### Day 40: Month 2 Capstone — Live "Break → Detect → Self-Heal" Defense

- **SDLC Shift:** Live 10-minute engineering defense demonstrating the full Agentic SDLC cycle.
- **Daily Gain:** Month 1 Vibe Coding → Certified Agentic SDLC shipping self-healed ApnaBazzar v2.0 live
- **Ships Today:** Final audited ApnaBazzar v2.0 on https://.web.app.
- **60-Min Lab:** Rehearse 10-min demo on a throwaway branch: Break lock live → Run Playwright (Red + trace.zip) → Feed trace to Coding Agent → Auto-patch → Re-run Playwright (Green) → Show live .web.app.
- **30-Min Proof** (Month 2 Defense): Present live self-healing demo and defend AGENTS.md, specs/, test separation, and atomic locking before peers/panel.

## 📚 Month 3: Event-Driven Cloud Scale & Automated Production (v2.3 → v3.0)

### 📅 Week 9: Break the Checkout Bottleneck with Google Cloud Pub/Sub

Weekly Milestone: Eliminate synchronous checkout slowdowns by decoupling POST /api/checkout using Google Cloud Pub/Sub (~2,000ms → <150ms 202 Accepted checkout, ApnaBazzar v2.3).

#### Day 41: Exposing the Synchronous Bottleneck (~2,000ms Checkout)

- **Cloud Focus:** Sync (blocking) vs. Async (non-blocking) execution, cascading latency, event-driven blueprint.
- **Daily Gain:** Hidden checkout latency → Benchmarked ~2,000ms bottleneck + async Pub/Sub architecture blueprint
- **Ships Today:** Checkout latency timer badge ("Placed in XX ms") on UI + simulated downstream delay (rider/email latency) on a benchmark check.
- **60-Min Lab:** Measure current checkout timing when adding simulated email + rider-matching latency (~2,000ms). Add a subtle latency display in CartSidebar.tsx and diagram the Node.js → Pub/Sub → Workers architecture. Deploy Hosting.
- **30-Min Proof:** Show live phone checkout taking ~2,000ms synchronously and defend why decoupling fixes peak-sale bottlenecks.

#### Day 42: Turning On Google Cloud Pub/Sub (order.placed)

- **Cloud Focus:** Publisher, Topic, Subscription (Pull/Push), Pub/Sub Emulator (gcloud beta emulators pubsub start).
- **Daily Gain:** Tightly coupled Node.js handlers → Live Google Cloud Pub/Sub topic broadcasting to multiple subscribers
- **Ships Today:** Live order.placed topic in GCP + @google-cloud/pubsub wired in backend/ (/api/health reporting Pub/Sub status).
- **60-Min Lab:** Create order.placed topic (gcloud pubsub topics create order.placed) and start Pub/Sub Emulator locally. Write 1 publisher script + 2 independent subscriber scripts logging concurrently. Update /api/health in server.js and deploy Cloud Run.
- **30-Min Proof:** Watch one order.placed message trigger 2 independent subscribers concurrently; inspect live order.placed topic in Google Cloud Console.

#### Day 43: Immutable Event Contract (events/schemas/orderPlaced.json)

- **Cloud Focus:** Event schemas, versioning, backward compatibility, Zod runtime validation.
- **Daily Gain:** Ad-hoc unstructured messages → Strict validated order.placed JSON contract preventing broken consumers
- **Ships Today:** events/schemas/orderPlaced.json + Zod validator integrated into backend/server.js.
- **60-Min Lab:** Commit specs/08-pubsub-events.md & events/schemas/orderPlaced.json (eventId, eventType, timestamp, payload: { orderId, userId, items, totalAmount }). Add Zod validation utility rejecting malformed events before publish. Deploy Cloud Run.
- **30-Min Proof:** Run npm test proving invalid event payloads are blocked before ever touching Google Cloud Pub/Sub.

#### Day 44: Sub-150ms Non-Blocking Checkout (202 Accepted)

- **Cloud Focus:** Fire-and-forget event emission, HTTP 202 Accepted, non-blocking response path.
- **Daily Gain:** ~2,000ms blocking checkout spinner → <150ms instant checkout (13x faster!)
- **Ships Today:** Async POST /api/checkout publishing order.placed to Cloud Pub/Sub and returning 202 Accepted (ApnaBazzar v2.3).
- **60-Min Lab:** Refactor POST /api/checkout (atomic DB order + stock lock → publish order.placed to Pub/Sub → return 202 Accepted immediately). Update CartSidebar.tsx to handle 202 cleanly. Run npm run test:all and deploy Cloud Run + Hosting.
- **30-Min Proof:** Order from phone live: watch UI "Placed in XX ms" badge drop from ~2,000ms → <150ms, while order.placed lands in Google Cloud Pub/Sub!

#### Day 45: Verifying Delivery & Dead-Letter Topics (DLQ)

- **Cloud Focus:** ack()/nack(), at-least-once delivery, Dead-Letter Topics (order.placed.dlq), retention.
- **Daily Gain:** Silent dropped background events → Zero event loss + automated Dead-Letter quarantine for failed messages
- **Ships Today:** order.placed.dlq Dead-Letter Topic configured on GCP Pub/Sub + retry/DLQ test script.
- **60-Min Lab:** Create order.placed.dlq and attach max-delivery-attempts=5 on the test subscription. Place 5 real orders from phones + inject 1 deliberately malformed/failing message (nack()).
- **30-Min Proof:** Inspect Google Cloud Console → Pub/Sub showing 5 clean ACKs and the 1 poison-pill message safely quarantined inside order.placed.dlq.

### 📅 Week 10: Cloud Functions for Firebase (2nd Gen) — Parallel Workers

Weekly Milestone: Finally spin up Cloud Functions for Firebase (2nd Gen, onMessagePublished) to run 3 independent serverless workers in parallel off order.placed—including Auto Rider Assignment via mocked/seeded PostgreSQL riders (ApnaBazzar v2.6).

#### Day 46: Hello Cloud Functions for Firebase (2nd Gen)

- **Cloud Focus:** Serverless FaaS (2nd Gen powered by Cloud Run), onRequest, Firebase Functions Emulator, scaling to zero.
- **Daily Gain:** Single busy Node.js server → Auto-scaling serverless functions billing $0 when idle
- **Ships Today:** functions/ workspace (firebase init functions, TypeScript, firebase-functions/v2) + deployed pingWorker 2nd Gen function.
- **60-Min Lab:** Initialize functions/ (firebase init functions), write a minimal 2nd Gen pingWorker, test in Firebase Functions Emulator, and deploy: firebase deploy --only functions:pingWorker.
- **30-Min Proof:** Trigger the live pingWorker HTTPS URL and inspect cold-start & execution timing inside Google Cloud Console → Cloud Functions / Logs.

#### Day 47: Cloud Function #1 — Idempotent Inventory & Audit Worker

- **Cloud Focus:** onMessagePublished("order.placed", ...), Idempotency (processed_events PostgreSQL table so Pub/Sub retries never double-run).
- **Daily Gain:** Duplicate Pub/Sub retries corrupting audits → 100% idempotent serverless background worker
- **Ships Today:** ProcessedEvent table in Data Connect + inventoryAuditWorker 2nd Gen Cloud Function deployed live.
- **60-Min Lab:** Add ProcessedEvent (eventId PK, processedAt) to schema.gql. Build inventoryAuditWorker (onMessagePublished("order.placed")) checking/inserting eventId in a transaction before logging low-stock restock alerts. Deploy Data Connect + Functions.
- **30-Min Proof:** Publish the exact same eventId twice to Pub/Sub and prove via PostgreSQL & Cloud Logs that the worker executes only once.

#### Day 48: Mocked riders Table + Cloud Function #2 (riderDispatchWorker)

- **Cloud Focus:** Serverless microservice autonomy + Haversine distance matching against 5 mocked/seeded DB riders (no separate Rider mobile app!).
- **Daily Gain:** Manual-only packing/rider assignment → Instant automatic closest-rider matching in the background
- **Ships Today:** Rider table (id, name, phone, lat, lng, isAvailable) + Order.riderId + riderDispatchWorker Cloud Function + /admin "Reset Demo Riders" button + UI rider badge (🛵 Rider: Aarav — 0.4 km).
- **60-Min Lab:** Add Rider & Order.riderId to schema.gql and seed 5 mock riders around Dark Store coordinates. Build riderDispatchWorker (onMessagePublished("order.placed")) querying isAvailable = true riders, computing Haversine distance, marking closest rider isAvailable = false, updating Order to PACKED + notifying Node SSE (and freeing rider when order hits DELIVERED/CANCELLED). Deploy Data Connect, Functions, Cloud Run, Hosting.
- **30-Min Proof:** Place Order #1 on phone → seconds later /orders & /dispatcher light up with 🛵 Aarav (0.4 km). Place Order #2 → automatically skips busy Aarav and assigns Priya (1.2 km)!

#### Day 49: Cloud Function #3 — notificationWorker (3-Way Event Fan-Out)

- **Cloud Focus:** Event Fan-Out (1 Pub/Sub message triggering 3 independent Cloud Functions concurrently) + customer notification webhooks/emails.
- **Daily Gain:** Checkout waiting on emails/SMS → 3 parallel workers (Audit + Rider + Notification) with 0ms checkout slowdown
- **Ships Today:** notificationWorker 2nd Gen Cloud Function reading customer email/name from users and sending confirmation email/webhook alert (ApnaBazzar v2.6).
- **60-Min Lab:** Build notificationWorker (onMessagePublished("order.placed")) querying User email/name and sending a real test email (Resend/SMTP sandbox) or webhook notification ("Your ApnaBazzar order #... is confirmed!"). Deploy firebase deploy --only functions.
- **30-Min Proof:** Place 1 order on phone and show Google Cloud Logging capturing all 3 Cloud Functions executing in parallel from a single order.placed broadcast.

#### Day 50: Testing Eventual Consistency & Async Playwright Assertions

- **Cloud Focus:** Eventual consistency, testing asynchronous multi-service cloud flows end-to-end.
- **Daily Gain:** Flaky timing in async UI tests → Reliable E2E suite verifying 202 checkout → Rider assigned → Notification logged
- **Ships Today:** Updated e2e/tests/checkout.spec.ts using Playwright auto-retrying assertions (expect(...).toPass()) for async Pub/Sub completion.
- **60-Min Lab:** Update checkout.spec.ts to verify 202 checkout speed AND poll/wait cleanly for SSE rider assignment (PACKED + Rider name). Run full npm run test:all against Firebase Emulators (including Pub/Sub & Functions emulators). Deploy any fixes.
- **30-Min Proof:** Live multi-service demo: open Cloud Run logs + all 3 Cloud Function logs + phone → place order → trace the entire <150ms → fan-out → rider assigned → notification sent timeline live.

### 📅 Week 11: GitHub Actions CI/CD, Cloud Secret Manager & Multi-Agent Pipelines

Weekly Milestone: Automate everything we've been running manually: GitHub Actions CI/CD running Playwright on every PR, Google Cloud Secret Manager, Cloud Observability, and Multi-Agent workflows (ApnaBazzar v2.9).

#### Day 51: Multi-Agent Orchestration (Planner → Architect → Coder → QA)

- **SDLC Shift:** Script/configure specialized agent handoffs (e.g., Gemini CLI / LangGraph / Firebase Genkit / CrewAI) to build 1 small final feature (Post-Delivery 5-Star Order Rating) end-to-end on a branch.
- **Daily Gain:** Manual chat switching between hats → Automated multi-agent handoff from spec to green tests
- **Ships Today:** 5-Star "Rate Delivery" widget on DELIVERED orders (POST /api/orders/:id/rate).
- **60-Min Lab:** Run a multi-agent workflow: Planner updates specs/09-order-rating.md → Architect updates schema.gql → QA Agent writes Playwright/API tests → Coder implements UI & API until green. Merge PR & deploy.
- **30-Min Proof:** Walk through the multi-agent execution log and submit a live 5-star rating on a delivered order on your phone.

#### Day 52: Google Cloud Secret Manager & Zero-Leak Security Scan

- **Cloud Focus:** Google Cloud Secret Manager, defineSecret in 2nd Gen Cloud Functions, Cloud Run --set-secrets, gitleaks scanning.
- **Daily Gain:** Plaintext env vars / risk of leaked API keys → Hardware-backed Secret Manager + automated Git leak scan
- **Ships Today:** Webhook/SMTP/Admin secrets migrated to Google Cloud Secret Manager across Cloud Run & Cloud Functions.
- **60-Min Lab:** Run gitleaks across repo history. Store secrets via firebase functions:secrets:set / gcloud secrets create, bind with defineSecret in functions/ and --set-secrets on Cloud Run, and deploy.
- **30-Min Proof:** Verify gitleaks reports 0 leaks and inspect Cloud Run / Cloud Functions using IAM-bound Secret Manager references in GCP Console.

#### Day 53: Cloud Trace Observability & AI Token Cost Optimization

- **Cloud Focus:** Google Cloud Trace / Monitoring, LLM telemetry (Firebase Genkit / OpenTelemetry / Helicone), prompt token reduction.
- **Daily Gain:** Blind to AI spend & slow spans → Live GCP latency trace + 30% lower LLM token cost per feature
- **Ships Today:** OpenTelemetry / Cloud Trace instrumentation across Cloud Run → Pub/Sub → Cloud Functions.
- **60-Min Lab:** Instrument request tracing (x-cloud-trace-context) across Node.js & Cloud Functions; run an agent coding task while tracking input/output tokens and cost ($), then refine AGENTS.md + specs/ templates to cut token usage by 30% with equal accuracy. Deploy Cloud Run + Functions.
- **30-Min Proof:** Present your GCP latency trace waterfall + LLM token/cost comparison chart.

#### Day 54: Production Dockerfile & Staging Environment Prep

- **Cloud Focus:** Multi-stage Dockerfiles, local container parity, isolating apnabazzar-staging from production data.
- **Daily Gain:** "Works on my laptop" build surprises → Reproducible Docker container + isolated Staging environment
- **Ships Today:** Production backend/Dockerfile + provisioned apnabazzar-staging project/site (https://apnabazzar-staging.web.app).
- **60-Min Lab:** Write a lean multi-stage backend/Dockerfile (node:20-alpine), test locally (docker build / docker run -p 8080:8080), and provision apnabazzar-staging Firebase Hosting + Cloud Run + Data Connect.
- **30-Min Proof:** Show the local Docker container serving /api/health cleanly and open https://apnabazzar-staging.web.app.

#### Day 55: GitHub Actions CI/CD Gate + Live Staging Auto-Deploy (ApnaBazzar v2.9)

- **Cloud Focus:** GitHub Actions (.github/workflows/ci-cd.yml), Workload Identity Federation / deploy tokens, automated PR Playwright gate → Staging CD.
- **Daily Gain:** Manual laptop test + manual deploy commands → Merge PR = Automated Playwright Gate + Live Staging Deploy in ~2 mins
- **Ships Today:** .github/workflows/ci-cd.yml auto-testing PRs with backend/tests + Playwright against Emulators and auto-deploying merges to Staging (ApnaBazzar v2.9).
- **60-Min Lab:** Build .github/workflows/ci-cd.yml: PRs run npm run test:all in CI; merges to main automatically deploy Cloud Run, Cloud Functions, Data Connect, and Hosting to apnabazzar-staging, followed by a live BASE_URL=https://apnabazzar-staging.web.app Playwright smoke check!
- **30-Min Proof:** Open a small PR on GitHub, watch GitHub Actions run Playwright automatically (block a broken test first, fix it, merge), and watch apnabazzar-staging.web.app update with zero local deploy commands.

### 📅 Week 12: 500-User Load Testing, Production Launch & Graduation (v3.0)

Weekly Milestone: Ship ApnaBazzar v3.0 to live production, survive a 500-concurrent-user load test, document the full system, and pass the Final Engineering Panel Defense.

#### Day 56: Live Production Release (ApnaBazzar v3.0)

- **Cloud Focus:** Production release checklist, Data Connect migrations, custom domain + Google-managed SSL/TLS.
- **Daily Gain:** Staging-only latest build → Live HTTPS ApnaBazzar v3.0 serving public traffic on Google Cloud
- **Ships Today:** Full ApnaBazzar v3.0 promoted to production (apnabazzar.web.app / custom domain).
- **60-Min Lab:** Run final CI checks, promote build to production (firebase deploy + gcloud run deploy with production cap/scaling settings), map custom domain if available, verify Google-managed SSL certificate & HTTPS headers.
- **30-Min Proof:** Walk through the live production URL on phones + verify live Firestore/Data Connect, Cloud Run, Pub/Sub, and 2nd Gen Functions health.

#### Day 57: 500-User Stress Testing (k6) & Auto-Scaling Tuning

- **Cloud Focus:** Load testing (k6 / Autocannon), Requests Per Second (RPS), Google Cloud Monitoring, Cloud SQL connection limits, hot-row contention.
- **Daily Gain:** Untested 1-user cloud app → Proven 500-concurrent-user throughput with tuned auto-scaling & pooling
- **Ships Today:** Tuned Cloud Run concurrency (--concurrency=80, --max-instances=5 for load drill) + PostgreSQL connection pool limits deployed live.
- **60-Min Lab:** Run k6 simulating 500 concurrent users browsing & checking out against staging/prod while watching Google Cloud Monitoring (Cloud Run instances spinning up, Pub/Sub unacked message drain, Cloud SQL CPU/connections). Identify the #1 bottleneck, tune pool/concurrency settings, and re-run k6!
- **30-Min Proof:** Present Before/After k6 RPS, P95 latency, error rate (0% dropped orders), and Google Cloud Monitoring auto-scaling graphs.

#### Day 58: Portfolio Packaging, Mermaid Architecture & 3-Min Demo Video

- **Engineering Focus:** Production README.md, Mermaid.js system diagrams, reproducible Emulator setup guide, recorded video walkthrough.
- **Daily Gain:** Unexplained code repo → Recruiter-ready, portfolio-grade open-source system
- **Ships Today:** Complete README.md + docs/architecture.md + 3-min video demo merged via CI.
- **60-Min Lab:** Write README.md (Live URLs, Mermaid diagram: Next.js → Cloud Run Node.js → Data Connect Cloud SQL + Cloud Pub/Sub → 3x 2nd Gen Cloud Functions, local Emulator setup, Playwright commands) and record a crisp 3-minute walkthrough video.
- **30-Min Proof:** Peer review of repository README, diagrams, and live demo links.

#### Day 59: Mock Architectural Defense (Dry Run)

- **Engineering Focus:** Defending architectural trade-offs (Cloud Run Node.js vs. Cloud Functions, PostgreSQL vs. NoSQL, SSE vs. Polling, Vibe vs. Agentic SDLC).
- **Daily Gain:** Rough technical explanations → Crisp 10-minute executive architectural defense
- **Ships Today:** Final polish fixes from peer critique merged cleanly through GitHub Actions CI.
- **60-Min Lab:** Pair up for 10-min timed dry runs covering: AGENTS.md/specs/, Data Connect SQL model, Race-Proof Locks + Self-Healing Playwright Demo, Pub/Sub + 3 Cloud Functions, and k6 load metrics. Peers grill with hard trade-off questions.
- **30-Min Proof:** Refine slide deck, defense talking points, and live demo bookmarks.

#### Day 60: Final Graduation Defense (ApnaBazzar v3.0)

- **Daily Gain:** Day 1 blank folder → Certified Agentic Systems Engineer with a live, load-tested production app on Google Cloud
- **60-Min Panel Prep & Final Smoke:** Verify production URL, warm containers, confirm GitHub Actions green badge, and verify demo accounts/riders are reset cleanly.
- **30-Min Graduation Panel Defense (15 mins per student):**
  1. Place a live order on public production URL from smartphone (<150ms 202 Accepted).
  2. Show real-time SSE order pop-up on /dispatcher + automatic Rider Assigned (🛵 Aarav) via Cloud Function.
  3. Inspect Google Cloud Logging showing parallel 3-function Pub/Sub fan-out + k6 load metrics.
  4. Show green GitHub Actions Playwright E2E CI pipeline + explain Trace → Self-Healing Loop + defend Q&A on security, scaling, and Agentic SDLC.

## Master 12-Week Milestone Tracker

| Week | Version | Core Focus | Key Google / Engineering Win |
| ---- | ------- | ---------- | ---------------------------- |
| 1 | v0.1 | Firebase Hosting + Node.js Cloud Run | Live phone URL + debounced live search + offline fallback |
| 2 | v0.2 | Git & GitHub Mastery | Branches, Preview URLs, restore/revert, PR conflicts, APNA20 |
| 3 | v0.5 | Firebase Data Connect (PostgreSQL) | Own Cloud SQL catalog, FK/cascade guards, real SQL orders |
| 4 | v1.0 | Next.js + Firebase Auth | 0ms routing, persistent cart, 1-tap Google login, 401/403 locks |
| 5 | v1.5 | Agentic SDLC (specs/ + QA/Code split) | State machine, atomic stock lock (0% oversell), idempotency, <2s API tests |
| 6 | v1.8 | Real-Time Ops + AI PR Audit | <300ms Node.js SSE /dispatcher, 0ms optimistic rollback, Cloud Run logs |
| 7 | v1.9 | Local Playwright QA Agents | Chrome/Firefox/Safari/Mobile E2E suite in ~10s before deploys |
| 8 | v2.0 | Self-Healing Loop (Month 2 Capstone) | Concurrency attacks + trace.zip → AI auto-patch |
| 9 | v2.3 | Google Cloud Pub/Sub | ~2,000ms → <150ms 202 Accepted checkout + Dead-Letter Topic |
| 10 | v2.6 | Cloud Functions 2nd Gen | 3 parallel workers (Audit + Mocked riders Haversine Dispatch + Alerts) |
| 11 | v2.9 | CI/CD, Secret Manager & Multi-Agent | GitHub Actions PR gate → Staging, Secret Manager, Cloud Trace |
| 12 | v3.0 | Load Testing & Final Launch | 500-user k6 stress test, portfolio docs, Panel Graduation Defense |

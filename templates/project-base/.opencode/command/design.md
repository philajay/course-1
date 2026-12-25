---
description: Analyze the reference website and update the UI design blueprint.
agent: build
---

Analyze the project's Reference website from `PROJECT.md` and update
`design/UI_REFERENCE.md`.

1. Read `PROJECT.md` and `design/UI_REFERENCE.md`.
2. Capture the reference site with Playwright at mobile (390×844) and desktop
   (1440×900) viewports into `.course/design/`. If Playwright or Chromium is
   missing, install it in the project root first:
   `npm install` then `npx playwright install chromium` (or
   `npm run playwright:install`).
3. Inspect layout, colors, typography, spacing/radius/shadows, components,
   states, and responsive behavior. If the site blocks automation, use webfetch
   or ask the user for screenshots.
4. Fill `design/UI_REFERENCE.md` (Replicate vs adapt). Replicate layout/UX
   patterns using the project's own branding/content; never copy third-party
   logos/trademarks/text/images verbatim.
5. Summarize the design plan for the user and keep `STACK.md` / `stack.json`.

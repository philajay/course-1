# Design Blueprint

`design/UI_REFERENCE.md` is the project's committed design blueprint derived from
the optional reference website in `PROJECT.md`.

## Workflow
1. If `PROJECT.md` has a reference website, inspect it with a browser (Playwright
   mobile + desktop, or webfetch fallback) before building UI.
2. Record layout, colors, typography, components, states, and responsive rules
   in `design/UI_REFERENCE.md`.
3. Implement the design using project-owned branding/content and Tailwind/CSS
   tokens.
4. Compare local screenshots against the reference and update the blueprint.

## Guardrails
- Replicate layout, hierarchy, spacing, component patterns, and interaction
  feel.
- Do not copy third-party logos, trademarks, text, or copyrighted images
  verbatim.
- Keep the stack in `STACK.md` / `stack.json`.
- Reference captures/screenshots belong in `.course/design/` (local, gitignored).

## Playwright
The project declares `playwright` as a dev dependency. If `node_modules/playwright`
or the Chromium browser is missing, the agent should install it in the project
root before capturing:

```bash
npm install
npx playwright install chromium
```

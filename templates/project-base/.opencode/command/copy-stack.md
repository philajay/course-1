---
description: Copy missing course stack files or plan a migration for an existing project.
agent: build
---

Follow the "Copy / adopt existing project" protocol in `AGENTS.md`.

Target: $ARGUMENTS

Run `node scripts/check-stack.mjs --detect`. If the existing project matches the
stack, copy only missing managed files without overwriting existing code. If it
does not match, report the violations and a migration plan before changing
anything.

---
description: Load a course day README and guide the user through that day's lab.
agent: build
---

The user requested course day: $ARGUMENTS

1. Run `node scripts/load-day.mjs $ARGUMENTS` to download that day's README into
   `.course/guides/day-NN.md` and update `.course/current-day.json`.
2. Read `.course/current-day.json`, then read the guide file it points to.
3. Summarize the goal and guide the user step-by-step through that guide
   (prerequisites, lab, test, deploy, proof, acceptance checklist).
4. Keep the stack consistent with `STACK.md` / `stack.json`.

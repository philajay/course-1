---
description: Load a course day README and guide the user through that day's lab.
agent: build
---

The user requested course day: $ARGUMENTS

1. Run `node scripts/load-day.mjs $ARGUMENTS` to download that day's README into
   `.course/guides/day-NN.md`, lecture (if available) into
   `.course/lectures/day-NN.md`, and update `.course/current-day.json`.
2. Read `.course/current-day.json`, then read the guide file and lecture file
   (if present) it points to. Guide the user through the lecture basics first
   (or summarize key concepts), then through the lab plan.
3. Read `PROJECT.md`. If identity/catalog fields are `TBD`, ask at most 3
   questions needed for today's guide (with defaults), including the optional
   reference website for UI replication and the catalog
   entity/source/sample search term when relevant. Fill in only those details;
   never ask about future-day details now.
4. Append durable answers/decisions to `PROJECT.md`; track checkpoints in
   `.course/progress.json`.
5. Read prior `plans/day-*.md` blueprints, then adapt the downloaded day guide
   into a project-specific plan at `plans/day-NN.md`: replace generic
   names/values/routes with this project's values from `PROJECT.md` and the
   existing code, and note anything that does not apply. Instantiate guide
   placeholders; never keep generic demo domains/data (for example `dummyjson`
   or `phone`) when they contradict `PROJECT.md`. Include a **Data & domain
   mapping** section and a **Domain relevance** proof/acceptance check. Do not
   modify the downloaded guide itself. Plans are committed and kept as the
   project blueprint.
6. If today's guide involves UI and `PROJECT.md` has a reference website, follow
   the **Reference website UI replication** workflow in `AGENTS.md`
   (`design/UI_REFERENCE.md`, Playwright capture/install if missing) and add a
   **Design reference mapping** + fidelity check to the plan.
7. Show the plan to the user for approval, then guide them through it
   step-by-step (prerequisites, lab, test, deploy, proof, checklist). Keep the
   guide's proof/acceptance criteria intact. Confirm each checkpoint and update
   the plan + progress as you go.
8. Keep the stack consistent with `STACK.md` / `stack.json`.

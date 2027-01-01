# Conventions

## Day directories

Each day lives in `day-NN/` and is fully self-contained:

```
day-NN/
├── README.md          # goal, run steps, "what changed today"
├── package.json       # own dependencies
├── package-lock.json  # own lockfile
├── .env.example
└── ...
```

- A student should be able to `cd day-NN && npm install && npm run dev` with no
  other setup and no dependency on any other day.
- Do not share code, packages, or symlinks across day directories. Duplicate
  instead.
- Do not edit old days to fix new ones; fix forward in the current day.

## Creating a new day

```bash
cp -R day-NN day-NN+1
```

Then make that day's changes, update `day-NN+1/README.md`, add the row to the
syllabus in the root `README.md`, and commit:

```bash
git add day-NN+1 README.md
git commit -m "day-NN+1: <topic>"
```

## Day README

Each day's README should include:

1. **Goal** — what the student will have working by the end.
2. **What changed today** — delta from the previous day.
3. **Setup** — install and run commands.
4. **Try it** — how to verify it works.
5. **Project inputs / template placeholders** — which `PROJECT.md` values apply
   and how the agent must instantiate placeholders. Guides are templates: they
   must not hardcode one project's domain/sample data; they should define
   domain-neutral contracts, optional recipes, and a domain-relevance proof
   requirement.
6. **UI reference / design** — when a reference website is present, guides must
   instruct the agent to inspect it (Playwright; install if missing), record the
   design blueprint in `design/UI_REFERENCE.md`, replicate layout/UX with the
   project's own branding/content, and verify visual fidelity on mobile +
   desktop.
7. **Lecture** — each day should ship a `LECTURE.md` (under `day-NN/`) with
   plain-language explanations and Mermaid diagrams for absolute beginners;
   `load-day` downloads it to `.course/lectures/day-NN.md` for the student.
8. **Tutor skill** — the project template ships `.opencode/skills/tutor/SKILL.md`
   (and `/tutor`) so students can ask beginner questions about the loaded
   lecture or get one small incremental change explained/guided safely.

## Mermaid diagrams

Lectures and guides should use the Mermaid diagram type that matches the
concept, not flowcharts by default:

- `gitGraph` for Git commits/branches, `sequenceDiagram` for ordered
  interactions, `stateDiagram-v2` for state/lifecycle, `erDiagram` for database
  relationships, `flowchart` for decisions/logic.
- Keep labels in plain language for nontechnical students; avoid unexplained
  jargon.
- One diagram = one idea. Add a short caption or “How to read this” note.
- Ensure diagrams render on GitHub/Mermaid-supported viewers and verify syntax
  before committing.

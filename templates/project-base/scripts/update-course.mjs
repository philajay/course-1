#!/usr/bin/env node
import { createHash } from "node:crypto";
import { existsSync, readFileSync, writeFileSync, mkdirSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const root = resolve(dirname(fileURLToPath(import.meta.url)), "..");
const force = process.argv.includes("--force");
const base = (process.env.COURSE_BASE_URL || "https://raw.githubusercontent.com/philajay/course-1/main/templates/project-base").replace(/\/$/, "");
const managed = [
  "AGENTS.md",
  "STACK.md",
  "stack.json",
  "opencode.json",
  ".opencode/agent/stack-guardian.md",
  ".opencode/command/copy-stack.md",
  ".opencode/command/day.md",
  ".opencode/command/design.md",
  ".opencode/command/tutor.md",
  ".opencode/skills/tutor/SKILL.md",
  "design/README.md",
  "scripts/check-stack.mjs",
  "scripts/load-day.mjs",
  "scripts/update-course.mjs",
  "plans/README.md",
];
const manifestPath = join(root, ".course-manifest.json");
let manifest = {};
if (existsSync(manifestPath)) {
  try {
    manifest = JSON.parse(readFileSync(manifestPath, "utf8"));
  } catch {
    manifest = {};
  }
}
const hash = (text) => createHash("sha256").update(text).digest("hex");

let updated = 0;
let skipped = 0;
for (const file of managed) {
  const localPath = join(root, file);
  try {
    const response = await fetch(`${base}/${file}`);
    if (!response.ok) throw new Error(`HTTP ${response.status}`);
    const remote = await response.text();
    const local = existsSync(localPath) ? readFileSync(localPath, "utf8") : null;
    const lastHash = manifest[file];
    const modified = local !== null && lastHash && hash(local) !== lastHash;

    if (local === null || (modified && !force)) {
      if (local !== null) {
        console.log(`SKIP: ${file} has local changes (use --force to overwrite)`);
        skipped += 1;
        continue;
      }
    }
    if (local !== remote) {
      mkdirSync(dirname(localPath), { recursive: true });
      writeFileSync(localPath, remote);
      updated += 1;
      console.log(`UPDATED: ${file}`);
    }
    manifest[file] = hash(remote);
  } catch (error) {
    console.warn(`WARN: could not fetch ${file}: ${error.message}`);
    skipped += 1;
  }
}

writeFileSync(manifestPath, JSON.stringify(manifest, null, 2) + "\n");
console.log(`Course update complete: ${updated} updated, ${skipped} skipped.`);

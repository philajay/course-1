#!/usr/bin/env node
import { existsSync, mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const root = resolve(dirname(fileURLToPath(import.meta.url)), "..");
const rawArg = process.argv.slice(2).find((arg) => !arg.startsWith("-"));
if (!rawArg) {
  console.error("Usage: node scripts/load-day.mjs <day>");
  console.error("Example: node scripts/load-day.mjs 2");
  process.exit(1);
}
const match = rawArg.replace(/^day[-_ ]?/i, "").trim().match(/^\d+$/);
if (!match) {
  console.error(`Invalid day: ${rawArg}`);
  process.exit(1);
}
const dayNumber = Number(rawArg.replace(/^day[-_ ]?/i, "").trim());
const day = String(dayNumber).padStart(2, "0");
const base = (
  process.env.COURSE_GUIDE_BASE ||
  "https://raw.githubusercontent.com/philajay/course-1/main"
).replace(/\/$/, "");
const url = `${base}/day-${day}/README.md`;

const response = await fetch(url);
if (!response.ok) {
  console.error(`Could not fetch day ${day} guide (${response.status}): ${url}`);
  process.exit(1);
}
let guide = await response.text();
guide = guide.replace(
  /\]\(\.\.\/docs\//g,
  "](https://github.com/philajay/course-1/blob/main/docs/"
);

const guidesDir = join(root, ".course", "guides");
mkdirSync(guidesDir, { recursive: true });
const guidePath = join(guidesDir, `day-${day}.md`);
writeFileSync(guidePath, guide);

const lectureUrl = `${base}/day-${day}/LECTURE.md`;
let lectureRelPath = null;
try {
  const lectureResponse = await fetch(lectureUrl);
  if (lectureResponse.ok) {
    let lecture = await lectureResponse.text();
    lecture = lecture.replace(
      /\]\(\.\.\/docs\//g,
      "](https://github.com/philajay/course-1/blob/main/docs/"
    );
    const lecturesDir = join(root, ".course", "lectures");
    mkdirSync(lecturesDir, { recursive: true });
    const lecturePath = join(lecturesDir, `day-${day}.md`);
    writeFileSync(lecturePath, lecture);
    lectureRelPath = `.course/lectures/day-${day}.md`;
  }
} catch {
  lectureRelPath = null;
}

const statePath = join(root, ".course", "current-day.json");
let state = {};
if (existsSync(statePath)) {
  try {
    state = JSON.parse(readFileSync(statePath, "utf8"));
  } catch {
    state = {};
  }
}
state.day = day;
state.guide = `.course/guides/day-${day}.md`;
state.plan = `plans/day-${day}.md`;
state.source = url;
state.lecture = lectureRelPath;
if (lectureRelPath) state.lectureSource = lectureUrl;
writeFileSync(statePath, JSON.stringify(state, null, 2) + "\n");
mkdirSync(join(root, "plans"), { recursive: true });

const progressPath = join(root, ".course", "progress.json");
let progress = {};
if (existsSync(progressPath)) {
  try {
    progress = JSON.parse(readFileSync(progressPath, "utf8"));
  } catch {
    progress = {};
  }
}
if (!progress.days || typeof progress.days !== "object") progress.days = {};
if (!progress.days[day]) {
  progress.days[day] = { status: "not_started", checkpoints: [] };
  writeFileSync(progressPath, JSON.stringify(progress, null, 2) + "\n");
}

console.log(`Loaded day ${day} guide: .course/guides/day-${day}.md`);
if (lectureRelPath) {
  console.log(`Loaded day ${day} lecture: ${lectureRelPath}`);
} else {
  console.log(`No lecture found for day ${day} (optional).`);
}
console.log(`Current day set to ${day}. Ask OpenCode to guide you through it.`);

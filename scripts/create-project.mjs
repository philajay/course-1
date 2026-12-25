#!/usr/bin/env node
import { createHash } from "node:crypto";
import { spawnSync } from "node:child_process";
import {
  cpSync,
  createReadStream,
  existsSync,
  mkdirSync,
  readdirSync,
  readFileSync,
  writeFileSync,
} from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";
import { stdin as input, stdout as output } from "node:process";
import readline from "node:readline/promises";

const scriptDir = dirname(fileURLToPath(import.meta.url));
const repoRoot = resolve(scriptDir, "..");
const templateDir = join(repoRoot, "templates", "project-base");

const MANAGED_FILES = [
  "AGENTS.md",
  "STACK.md",
  "stack.json",
  "opencode.json",
  ".opencode/agent/stack-guardian.md",
  ".opencode/command/copy-stack.md",
  "scripts/check-stack.mjs",
  "scripts/update-course.mjs",
];

function fail(message) {
  console.error(`ERROR: ${message}`);
  process.exit(1);
}

function parseArgs(argv) {
  const options = { target: "apnabazzar", project: process.env.FIREBASE_PROJECT_ID || null, noFirebase: false, force: false };
  for (let i = 0; i < argv.length; i += 1) {
    const arg = argv[i];
    if (arg === "--project") {
      options.project = argv[++i];
    } else if (arg.startsWith("--project=")) {
      options.project = arg.slice("--project=".length);
    } else if (arg === "--no-firebase") {
      options.noFirebase = true;
    } else if (arg === "--force") {
      options.force = true;
    } else if (arg === "-h" || arg === "--help") {
      console.log("Usage: create-project-macos.sh [target-folder] [--project <PROJECT_ID>] [--no-firebase] [--force]");
      process.exit(0);
    } else if (arg.startsWith("-")) {
      fail(`Unknown option: ${arg}`);
    } else if (options.target === "apnabazzar") {
      options.target = arg;
    } else {
      fail(`Unexpected argument: ${arg}`);
    }
  }
  return options;
}

function copyMissing(fromDir, toDir) {
  mkdirSync(toDir, { recursive: true });
  let copied = 0;
  for (const entry of readdirSync(fromDir, { withFileTypes: true })) {
    const source = join(fromDir, entry.name);
    const destination = join(toDir, entry.name);
    if (entry.isDirectory()) {
      copied += copyMissing(source, destination);
    } else if (!existsSync(destination)) {
      cpSync(source, destination);
      copied += 1;
    }
  }
  return copied;
}

function sha256(text) {
  return createHash("sha256").update(text).digest("hex");
}

function writeManifest(target) {
  const manifest = {};
  for (const file of MANAGED_FILES) {
    const fullPath = join(target, file);
    if (existsSync(fullPath)) {
      manifest[file] = sha256(readFileSync(fullPath, "utf8"));
    }
  }
  writeFileSync(join(target, ".course-manifest.json"), JSON.stringify(manifest, null, 2) + "\n");
}

function detectExistingStack(target) {
  const reasons = [];
  for (const pkgFile of ["package.json", "frontend/package.json", "backend/package.json"]) {
    const path = join(target, pkgFile);
    if (!existsSync(path)) continue;
    try {
      const pkg = JSON.parse(readFileSync(path, "utf8"));
      const deps = { ...pkg.dependencies, ...pkg.devDependencies };
      for (const forbidden of ["next", "gatsby", "nuxt", "@sveltejs/kit", "@remix-run/react"]) {
        if (deps?.[forbidden]) reasons.push(`${pkgFile} uses ${forbidden}`);
      }
    } catch {
      reasons.push(`${pkgFile} is not valid JSON`);
    }
  }
  for (const file of ["next.config.js", "next.config.mjs", "next.config.ts"]) {
    if (existsSync(join(target, file))) reasons.push(`${file} present`);
  }
  return reasons;
}

function firebaseArgs() {
  return process.platform === "win32" ? ["cmd", "/c", "firebase"] : ["firebase"];
}

function runFirebase(args, opts = {}) {
  const [command, ...prefix] = firebaseArgs();
  return spawnSync(command, [...prefix, ...args], {
    cwd: opts.cwd,
    encoding: "utf8",
    stdio: opts.inherit ? "inherit" : "pipe",
  });
}

async function ensureProjectId(options) {
  if (options.project) return options.project.trim();
  const prompt = async (promptInput, promptOutput) => {
    const rl = readline.createInterface({ input: promptInput, output: promptOutput });
    try {
      const answer = await rl.question("Firebase project ID: ");
      if (!answer.trim()) fail("No project ID provided");
      return answer.trim();
    } finally {
      rl.close();
      promptInput.pause?.();
    }
  };
  if (input.isTTY) return prompt(input, output);
  if (process.platform !== "win32" && existsSync("/dev/tty")) {
    let ttyStream;
    try {
      ttyStream = createReadStream("/dev/tty");
      return await prompt(ttyStream, process.stderr);
    } catch (error) {
      if (error?.message?.startsWith("No project ID")) throw error;
    } finally {
      ttyStream?.destroy();
    }
  }
  fail("Missing --project <PROJECT_ID> (or set FIREBASE_PROJECT_ID)");
}

function fetchFirebaseProjects() {
  let result = runFirebase(["projects:list", "--json"]);
  if (result.status !== 0) {
    console.warn("Firebase CLI is not authenticated; opening `firebase login`...");
    const login = runFirebase(["login"], { inherit: true });
    if (login.status !== 0) fail("firebase login failed");
    result = runFirebase(["projects:list", "--json"]);
  }
  if (result.status !== 0) {
    fail(`Could not list Firebase projects:\n${result.stderr || result.stdout}`);
  }
  const outputText = result.stdout || "";
  const start = outputText.indexOf("{");
  if (start === -1) fail("Unexpected firebase projects:list output");
  try {
    const parsed = JSON.parse(outputText.slice(start));
    return parsed.result || [];
  } catch (error) {
    fail(`Could not parse firebase projects:list output: ${error.message}`);
  }
}

function initFirebase(target, projectId, force) {
  const version = runFirebase(["--version"]);
  if (version.status !== 0) {
    fail("Firebase CLI not found. Run `npm install -g firebase-tools` first.");
  }
  const projects = fetchFirebaseProjects();
  const found = projects.some(
    (project) => project.projectId === projectId || project.project_id === projectId
  );
  if (!found) {
    const available = projects.map((p) => p.projectId || p.project_id).filter(Boolean);
    fail(`Firebase project "${projectId}" not accessible. Available: ${available.join(", ") || "(none)"}`);
  }
  const firebaserc = join(target, ".firebaserc");
  if (existsSync(firebaserc) && !force) {
    try {
      const current = JSON.parse(readFileSync(firebaserc, "utf8"));
      const currentId = current?.projects?.default;
      if (currentId && currentId !== projectId) {
        console.warn(`WARN: existing .firebaserc stays bound to "${currentId}" (pass --force to replace)`);
        return;
      }
    } catch {
      console.warn("WARN: existing .firebaserc is invalid; rewriting");
    }
  }
  writeFileSync(
    firebaserc,
    JSON.stringify({ projects: { default: projectId } }, null, 2) + "\n"
  );
  console.log(`Firebase project bound: ${projectId}`);
}

async function main() {
  const options = parseArgs(process.argv.slice(2));
  const target = resolve(process.cwd(), options.target);
  if (!existsSync(templateDir)) {
    fail(`Template directory not found: ${templateDir}`);
  }

  let mode = "new";
  if (existsSync(target)) {
    const entries = readdirSync(target);
    if (entries.length > 0) {
      mode = "adopt";
      const incompatible = detectExistingStack(target);
      if (incompatible.length > 0 && !options.force) {
        fail(
          `Existing folder does not match the stack (${incompatible.join("; ")}).\n` +
            "Open it in OpenCode and run the copy-stack command to migrate, or re-run with --force to copy only missing stack files."
        );
      }
    }
  }

  if (mode === "new") {
    mkdirSync(target, { recursive: true });
    cpSync(templateDir, target, { recursive: true });
    const fileCount = MANAGED_FILES.length;
    writeManifest(target);
    console.log(`Created project: ${target}`);
    console.log(`Copied stack files (${fileCount} managed files + project configs).`);
  } else {
    const copied = copyMissing(templateDir, target);
    writeManifest(target);
    console.log(`Adopted existing project: ${target}`);
    console.log(`Copied ${copied} missing file(s); existing files were not overwritten.`);
  }

  if (!options.noFirebase) {
    const projectId = await ensureProjectId(options);
    initFirebase(target, projectId, options.force);
  } else {
    console.log("Skipped Firebase init (--no-firebase).");
  }

  console.log("\nNext steps:");
  console.log(`  cd ${options.target}`);
  console.log("  npm run stack:check");
  console.log("  open the project in OpenCode (AGENTS.md + STACK.md load automatically)");
}

main().catch((error) => fail(error.stack || error.message));

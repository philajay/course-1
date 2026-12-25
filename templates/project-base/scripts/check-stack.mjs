#!/usr/bin/env node
import { readFileSync, writeFileSync, existsSync, statSync } from "node:fs";
import { createHash } from "node:crypto";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const root = resolve(dirname(fileURLToPath(import.meta.url)), "..");
const detectOnly = process.argv.includes("--detect");
const errors = [];
const warnings = [];

function readJson(path) {
  if (!existsSync(path)) return null;
  try {
    return JSON.parse(readFileSync(path, "utf8"));
  } catch (error) {
    errors.push(`${path}: invalid JSON (${error.message})`);
    return null;
  }
}

const stack = readJson(join(root, "stack.json"));
if (!stack) {
  console.error("stack.json missing or invalid");
  process.exit(1);
}

const packageFiles = [
  "package.json",
  "frontend/package.json",
  "backend/package.json",
].map((file) => ({
  file,
  json: readJson(join(root, file)),
  exists: existsSync(join(root, file)),
}));

for (const { file, json } of packageFiles) {
  if (!json) continue;
  const deps = {
    ...(json.dependencies || {}),
    ...(json.devDependencies || {}),
    ...(json.optionalDependencies || {}),
  };
  for (const bad of stack.forbiddenDeps || []) {
    if (deps[bad]) errors.push(`${file}: forbidden dependency "${bad}"`);
  }
}

const frontend = packageFiles.find((p) => p.file === "frontend/package.json");
if (frontend?.exists && frontend.json) {
  const all = { ...(frontend.json.dependencies || {}), ...(frontend.json.devDependencies || {}) };
  for (const dep of stack.frontend.requiredDeps) {
    if (!all[dep]) errors.push(`frontend/package.json: missing "${dep}"`);
  }
  if (!all.vite) errors.push('frontend/package.json: missing "vite"');
}

const backend = packageFiles.find((p) => p.file === "backend/package.json");
if (backend?.exists && backend.json) {
  const deps = backend.json.dependencies || {};
  for (const dep of stack.backend.requiredDeps) {
    if (!deps[dep]) errors.push(`backend/package.json: missing "${dep}"`);
  }
  if (deps["firebase-functions"]) {
    const major = Number(String(deps["firebase-functions"]).match(/\d+/)?.[0]);
    if (Number.isFinite(major) && major < 4) {
      errors.push("backend/package.json: firebase-functions v1 detected; use v2 API");
    }
  }
}

if (existsSync(join(root, ".firebaserc"))) {
  warnings.push(".firebaserc exists locally (ensure it is gitignored and not committed)");
}

const firebase = readJson(join(root, "firebase.json"));
if (firebase) {
  const hosting = firebase.hosting || {};
  const rewrites = Array.isArray(hosting.rewrites) ? hosting.rewrites : [];
  const apiRewrite = rewrites.find(
    (r) => r.source === stack.hosting.apiRewrite && r.function === stack.hosting.apiFunction
  );
  if (hosting.public && hosting.public !== stack.hosting.public) {
    warnings.push(`firebase.json hosting.public is "${hosting.public}", stack expects "${stack.hosting.public}"`);
  }
  if (!apiRewrite) {
    warnings.push(`firebase.json missing rewrite ${stack.hosting.apiRewrite} -> function ${stack.hosting.apiFunction}`);
  }
}

const detected = [];
if (frontend?.exists) detected.push("vite-react");
if (backend?.exists) detected.push("express-functions");
if (existsSync(join(root, "public/index.html"))) detected.push("static-public");
if (existsSync(join(root, "next.config.js")) || existsSync(join(root, "next.config.mjs")) || existsSync(join(root, "next.config.ts"))) {
  detected.push("nextjs");
  errors.push("next.config.* detected: migrate to Vite + React");
}

if (detectOnly) {
  console.log(JSON.stringify({ root, detected, errors, warnings }, null, 2));
  process.exit(errors.length ? 1 : 0);
}

for (const warning of warnings) console.warn(`WARN: ${warning}`);
if (errors.length) {
  for (const error of errors) console.error(`FAIL: ${error}`);
  process.exit(1);
}
console.log(`PASS: stack matches ${stack.stack} (${detected.join(", ") || "base"})`);

#!/usr/bin/env bash
set -euo pipefail

step() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
fail() { printf '\033[1;31mERROR:\033[0m %s\n' "$*" >&2; exit 1; }

if [[ "$(uname -s)" != "Darwin" ]]; then
  fail "This script is for macOS. On Windows use scripts\\create-project-windows.ps1"
fi

if ! command -v node >/dev/null 2>&1; then
  fail "Node.js was not found. Run scripts/install-macos.sh first, then re-run this script."
fi

SCRIPT_DIR=""
if [[ -n "${BASH_SOURCE[0]:-}" ]]; then
  SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fi

REPO_ROOT=""
TMP_DIR=""
cleanup() {
  if [[ -n "$TMP_DIR" && -d "$TMP_DIR" ]]; then
    rm -rf "$TMP_DIR"
  fi
}
trap cleanup EXIT

if [[ -n "$SCRIPT_DIR" && -f "$SCRIPT_DIR/create-project.mjs" && -d "$SCRIPT_DIR/../templates/project-base" ]]; then
  REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
else
  step "Fetching course templates from GitHub"
  TMP_DIR="$(mktemp -d)"
  git clone --depth 1 https://github.com/philajay/course-1.git "$TMP_DIR/course-1" >/dev/null 2>&1 \
    || fail "Could not clone https://github.com/philajay/course-1.git"
  REPO_ROOT="$TMP_DIR/course-1"
fi

node "$REPO_ROOT/scripts/create-project.mjs" "$@"

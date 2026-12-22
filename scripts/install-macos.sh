#!/usr/bin/env bash
set -euo pipefail

step() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
fail() { printf '\033[1;31mERROR:\033[0m %s\n' "$*" >&2; exit 1; }

if [[ "$(uname -s)" != "Darwin" ]]; then
  fail "This script is for macOS. On Windows use scripts\\install-windows.ps1"
fi

if [[ "${EUID:-$(id -u)}" -eq 0 ]]; then
  fail "Do not run this script with sudo. Run it as your normal user."
fi

if ! xcode-select -p >/dev/null 2>&1; then
  step "Installing Xcode Command Line Tools (needed by Git/Homebrew)"
  xcode-select --install || true
  printf 'Finish the Xcode Command Line Tools install, then re-run this script.\n'
  exit 0
fi

if ! command -v brew >/dev/null 2>&1; then
  step "Installing Homebrew"
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

if [[ -x /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -x /usr/local/bin/brew ]]; then
  eval "$(/usr/local/bin/brew shellenv)"
fi

step "Installing Git and Node.js (LTS/current)"
brew install git node

step "Installing Firebase CLI"
npm install -g firebase-tools

step "Refreshing shell command cache"
hash -r

step "Installed versions"
node --version
npm --version
git --version
firebase --version

printf '\nDone. Next: install OpenCode and buy a subscription — see docs/instructor-notes.md\n'

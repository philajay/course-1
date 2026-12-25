#!/usr/bin/env bash
set -euo pipefail

step() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
fail() { printf '\033[1;31mERROR:\033[0m %s\n' "$*" >&2; exit 1; }

if [[ "$(uname -s)" != "Darwin" ]]; then
  fail "This script is for macOS. On Windows use scripts\\create-project-windows.ps1"
fi

TARGET=""
PROJECT_ID="${FIREBASE_PROJECT_ID:-}"
NO_FIREBASE=false
FORCE=false

while (($#)); do
  case "$1" in
    --project)
      [[ $# -ge 2 ]] || fail "--project requires a PROJECT_ID"
      PROJECT_ID="$2"
      shift 2
      ;;
    --project=*)
      PROJECT_ID="${1#*=}"
      shift
      ;;
    --no-firebase)
      NO_FIREBASE=true
      shift
      ;;
    --force)
      FORCE=true
      shift
      ;;
    -h|--help)
      printf 'Usage: create-project-macos.sh [target-folder] [--project <PROJECT_ID>] [--no-firebase] [--force]\n'
      exit 0
      ;;
    -*)
      fail "Unknown option: $1"
      ;;
    *)
      [[ -z "$TARGET" ]] || fail "Unexpected argument: $1"
      TARGET="$1"
      shift
      ;;
  esac
done

TARGET="${TARGET:-course-project}"

SCRIPT_DIR=""
if [[ -n "${BASH_SOURCE[0]:-}" ]]; then
  SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fi

TMP_DIR=""
cleanup() {
  if [[ -n "$TMP_DIR" && -d "$TMP_DIR" ]]; then
    rm -rf "$TMP_DIR"
  fi
}
trap cleanup EXIT

if [[ -n "$SCRIPT_DIR" && -d "$SCRIPT_DIR/../templates/project-base" ]]; then
  TEMPLATE_DIR="$(cd "$SCRIPT_DIR/../templates/project-base" && pwd)"
else
  step "Fetching course templates from GitHub"
  command -v git >/dev/null 2>&1 || fail "git was not found. Run scripts/install-macos.sh first."
  TMP_DIR="$(mktemp -d)"
  git clone --depth 1 https://github.com/philajay/course-1.git "$TMP_DIR/course-1" >/dev/null 2>&1 \
    || fail "Could not clone https://github.com/philajay/course-1.git"
  TEMPLATE_DIR="$TMP_DIR/course-1/templates/project-base"
fi

copy_missing() {
  local src_root="$1"
  local dst_root="$2"
  local copied=0
  while IFS= read -r -d '' file; do
    local rel="${file#"$src_root"/}"
    local dest="$dst_root/$rel"
    if [[ ! -e "$dest" ]]; then
      mkdir -p "$(dirname "$dest")"
      cp "$file" "$dest"
      copied=$((copied + 1))
    fi
  done < <(find "$src_root" -type f -print0)
  printf '%s' "$copied"
}

if [[ -e "$TARGET" && ! -d "$TARGET" ]]; then
  fail "Target exists and is not a directory: $TARGET"
fi

MODE="new"
if [[ -d "$TARGET" && -n "$(ls -A "$TARGET" 2>/dev/null)" ]]; then
  MODE="adopt"
  if [[ "$FORCE" != true ]]; then
    if [[ -f "$TARGET/next.config.js" || -f "$TARGET/next.config.mjs" || -f "$TARGET/next.config.ts" ]]; then
      fail "Existing project uses Next.js; migrate it to Vite + React before copying stack files (or pass --force)."
    fi
    if [[ -f "$TARGET/package.json" ]] && grep -Eq '"next"[[:space:]]*:' "$TARGET/package.json"; then
      fail "Existing package.json includes Next.js; migrate it to Vite + React before copying stack files (or pass --force)."
    fi
  fi
fi

if [[ "$MODE" == "new" ]]; then
  mkdir -p "$TARGET"
  cp -R "$TEMPLATE_DIR"/. "$TARGET"/
  printf 'Created project: %s\n' "$TARGET"
  printf 'Copied stack files (AGENTS.md, STACK.md, stack.json, opencode.json, .opencode, scripts).\n'
else
  copied="$(copy_missing "$TEMPLATE_DIR" "$TARGET")"
  printf 'Adopted existing project: %s\n' "$TARGET"
  printf 'Copied %s missing file(s); existing files were not overwritten.\n' "$copied"
fi

if [[ "$NO_FIREBASE" == true ]]; then
  printf 'Skipped Firebase init (--no-firebase).\n'
else
  command -v firebase >/dev/null 2>&1 || fail "Firebase CLI not found. Run scripts/install-macos.sh first."

  if [[ -z "$PROJECT_ID" ]]; then
    if [[ -r /dev/tty ]]; then
      read -r -p "Firebase project ID: " PROJECT_ID < /dev/tty
    else
      fail "Missing --project <PROJECT_ID> (or set FIREBASE_PROJECT_ID)"
    fi
  fi
  [[ -n "${PROJECT_ID:-}" ]] || fail "No project ID provided"

  projects_json="$(firebase projects:list --json 2>/dev/null || true)"
  if [[ -z "$projects_json" ]]; then
    step "Firebase login required"
    firebase login
    projects_json="$(firebase projects:list --json 2>/dev/null || true)"
  fi
  [[ -n "$projects_json" ]] || fail "Could not list Firebase projects. Run firebase login and retry."

  if ! grep -Eq "\"projectId\"[[:space:]]*:[[:space:]]*\"$PROJECT_ID\"" <<<"$projects_json"; then
    fail "Firebase project \"$PROJECT_ID\" is not accessible for this account."
  fi

  if [[ -f "$TARGET/.firebaserc" && "$FORCE" != true ]]; then
    current_id="$(grep -Eo '"default"[[:space:]]*:[[:space:]]*"[^"]+"' "$TARGET/.firebaserc" | sed -E 's/.*"([^"]+)"$/\1/' | head -n 1 || true)"
    if [[ -n "$current_id" && "$current_id" != "$PROJECT_ID" ]]; then
      printf 'WARN: existing .firebaserc stays bound to "%s" (pass --force to replace)\n' "$current_id" >&2
      PROJECT_ID=""
    fi
  fi
  if [[ -n "$PROJECT_ID" ]]; then
    cat > "$TARGET/.firebaserc" <<EOF
{
  "projects": {
    "default": "$PROJECT_ID"
  }
}
EOF
    printf 'Firebase project bound: %s\n' "$PROJECT_ID"
  fi
fi

printf '\nNext steps:\n'
printf '  cd %s\n' "$TARGET"
printf '  Read the Day 2 guide: https://github.com/philajay/course-1/blob/main/day-02/README.md\n'
printf '  npm run stack:check\n'
printf '  open the project in OpenCode (AGENTS.md + STACK.md load automatically)\n'

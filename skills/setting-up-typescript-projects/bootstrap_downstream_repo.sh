#!/usr/bin/env bash

set -euo pipefail

# Bootstrap a new downstream TypeScript project from the coding_rules_ts
# templates.
#
# The source can be:
#   - a local checkout path (backward-compatible), e.g. /path/to/coding_rules_ts
#   - an upstream URL (git://, git@, https://, ssh://), defaulting to the
#     quick-brown-foxxx/coding_rules_ts repo on GitHub
#
# Rendered layout (PROJECT_NAME defaults to todo-project-name):
#   package.json            strict scripts + lint-staged + pinned devDeps
#   tsconfig.base.json      strict compiler floor
#   tsconfig.json           single include-all project config
#   eslint.shared.ts        shared rules (both modes)
#   eslint.config.ts        default UNTYPED config (editor + fast local)
#   eslint.config.typed.ts  type-aware config (pre-commit + CI)
#   src/reset.d.ts          ts-reset safety-only subset
#   src/                    starter module + Vitest test
#   .prettierrc .prettierignore .gitignore .gitattributes .npmrc .husky/pre-commit
#   AGENTS.md + CLAUDE.md symlink
#   .github/workflows/ci.yml cross-platform CI (Linux + Windows)
#
# It promotes the template files into place, renders the project name, creates
# the CLAUDE.md symlink, then runs:
#   pnpm install
#   pnpm exec prettier --write .
#   pnpm lint-full
#   pnpm test
#
# Usage: %s [--package-name NAME] [SOURCE_REPO] TARGET_REPO
#   --package-name NAME: npm package / project name (default: todo-project-name)
#   SOURCE_REPO: local checkout path or upstream URL (defaults to GitHub)
#   TARGET_REPO : destination directory for the new project
#
# GNU/Linux-first bootstrap helper: `realpath -m` lets us normalize a target
# path that may not exist yet. Broaden this when the bootstrap needs other
# platforms.

DEFAULT_SOURCE="https://github.com/quick-brown-foxxx/coding_rules_ts.git"
DEFAULT_PROJECT_NAME="todo-project-name"

is_url() {
  case "$1" in
    git@* | git://* | ssh://* | https://* | http://* | file://*) return 0 ;;
    *) return 1 ;;
  esac
}

require_missing_path() {
  local path="$1"
  if [ -e "$path" ] || [ -L "$path" ]; then
    printf 'Target path already exists: %s\n' "$path" >&2
    exit 1
  fi
}

require_source_file() {
  local path="$1"
  if [ ! -f "$path" ]; then
    printf 'Missing required source file: %s\n' "$path" >&2
    exit 1
  fi
}

require_source_dir() {
  local path="$1"
  if [ ! -d "$path" ]; then
    printf 'Missing required source directory: %s\n' "$path" >&2
    exit 1
  fi
}

copy_file() {
  local source_path="$1"
  local target_path="$2"

  require_source_file "$source_path"
  require_missing_path "$target_path"
  mkdir -p "$(dirname "$target_path")"
  cp "$source_path" "$target_path"
}

copy_directory() {
  local source_path="$1"
  local target_path="$2"

  require_source_dir "$source_path"
  require_missing_path "$target_path"
  mkdir -p "$(dirname "$target_path")"
  cp -R "$source_path" "$target_path"
}

# Render the project name into copied template files. Runs through Node (a
# prerequisite for any TypeScript project) so the same code works on GNU and
# BSD userlands without `sed` differences.
render_text_files() {
  local target_root="$1"
  local project_name="$2"

  TARGET_ROOT="$target_root" PROJECT_NAME="$project_name" node <<'NODE'
const fs = require('node:fs');
const path = require('node:path');

const root = process.env.TARGET_ROOT;
const projectName = process.env.PROJECT_NAME;
const extensions = new Set(['.ts', '.tsx', '.json', '.md', '.yml', '.yaml']);
const skipDirs = new Set(['node_modules', '.git', 'dist', 'build', 'coverage']);

function walk(dir) {
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) {
      if (!skipDirs.has(entry.name)) walk(full);
      continue;
    }
    if (!extensions.has(path.extname(entry.name))) continue;
    const original = fs.readFileSync(full, 'utf8');
    const rendered = original
      .split('todo-project-name')
      .join(projectName)
      .split('TODO_PROJECT_NAME')
      .join(projectName);
    if (rendered !== original) fs.writeFileSync(full, rendered);
  }
}

walk(root);
NODE
}

print_usage() {
  printf 'Usage: %s [--package-name NAME] [SOURCE_REPO] TARGET_REPO\n' "$0"
  printf '  --package-name NAME: npm package / project name (default: %s)\n' "$DEFAULT_PROJECT_NAME"
  printf '  SOURCE_REPO: local checkout path or upstream URL (default: %s)\n' "$DEFAULT_SOURCE"
  printf '  TARGET_REPO : destination directory for the new project\n'
}

show_help() {
  print_usage
  exit 0
}

usage() {
  print_usage >&2
  exit 1
}

PROJECT_NAME="$DEFAULT_PROJECT_NAME"
POSITIONAL=()

while [ "$#" -gt 0 ]; do
  case "$1" in
    --package-name)
      [ "$#" -ge 2 ] || usage
      PROJECT_NAME="$2"
      shift 2
      ;;
    --package-name=*)
      PROJECT_NAME="${1#*=}"
      shift
      ;;
    -h | --help)
      show_help
      ;;
    --)
      shift
      POSITIONAL+=("$@")
      break
      ;;
    -*)
      usage
      ;;
    *)
      POSITIONAL+=("$1")
      shift
      ;;
  esac
done

if [ "${#POSITIONAL[@]}" -lt 1 ] || [ "${#POSITIONAL[@]}" -gt 2 ]; then
  usage
fi

# npm package name: lowercase, URL-safe, must start with a letter or digit.
if [[ ! "$PROJECT_NAME" =~ ^[a-z0-9][a-z0-9._-]*$ ]]; then
  printf 'Invalid project name: %s (use a lowercase npm name, e.g. my-app)\n' "$PROJECT_NAME" >&2
  exit 1
fi

SOURCE_ARG="${POSITIONAL[0]}"
TARGET_ARG="${POSITIONAL[1]:-}"

# One positional argument means: default source, that argument is the target.
if [ -z "$TARGET_ARG" ]; then
  TARGET_ARG="$SOURCE_ARG"
  SOURCE_ARG="$DEFAULT_SOURCE"
fi

TARGET_ROOT=$(realpath -m "$TARGET_ARG")
require_missing_path "$TARGET_ROOT"
mkdir -p "$TARGET_ROOT"

TMP_SOURCE=""

# Resolve the source: fetch upstream into a temp dir, or use a local checkout.
if is_url "$SOURCE_ARG"; then
  TMP_SOURCE="$(mktemp -d)"
  trap 'rm -rf "$TMP_SOURCE"' EXIT

  printf 'Fetching upstream from %s\n' "$SOURCE_ARG"
  git clone --quiet --depth 1 "$SOURCE_ARG" "$TMP_SOURCE/source"

  SOURCE_ROOT="$TMP_SOURCE/source"
else
  SOURCE_ROOT=$(realpath "$SOURCE_ARG")
fi

copy_directory "$SOURCE_ROOT/templates/src" "$TARGET_ROOT/src"
copy_file "$SOURCE_ROOT/templates/reset.d.ts" "$TARGET_ROOT/src/reset.d.ts"

copy_file "$SOURCE_ROOT/templates/package.json" "$TARGET_ROOT/package.json"
copy_file "$SOURCE_ROOT/templates/tsconfig.base.json" "$TARGET_ROOT/tsconfig.base.json"
copy_file "$SOURCE_ROOT/templates/tsconfig.json" "$TARGET_ROOT/tsconfig.json"
copy_file "$SOURCE_ROOT/templates/eslint.shared.ts" "$TARGET_ROOT/eslint.shared.ts"
copy_file "$SOURCE_ROOT/templates/eslint.config.ts" "$TARGET_ROOT/eslint.config.ts"
copy_file "$SOURCE_ROOT/templates/eslint.config.typed.ts" "$TARGET_ROOT/eslint.config.typed.ts"
copy_file "$SOURCE_ROOT/templates/.prettierrc" "$TARGET_ROOT/.prettierrc"
copy_file "$SOURCE_ROOT/templates/.prettierignore" "$TARGET_ROOT/.prettierignore"
copy_file "$SOURCE_ROOT/templates/.gitignore" "$TARGET_ROOT/.gitignore"
copy_file "$SOURCE_ROOT/templates/.gitattributes" "$TARGET_ROOT/.gitattributes"
copy_file "$SOURCE_ROOT/templates/.npmrc" "$TARGET_ROOT/.npmrc"

copy_directory "$SOURCE_ROOT/templates/.husky" "$TARGET_ROOT/.husky"

copy_file "$SOURCE_ROOT/templates/AGENTS.md" "$TARGET_ROOT/AGENTS.md"
copy_directory "$SOURCE_ROOT/templates/.github" "$TARGET_ROOT/.github"

require_missing_path "$TARGET_ROOT/CLAUDE.md"
ln -s AGENTS.md "$TARGET_ROOT/CLAUDE.md"

chmod +x "$TARGET_ROOT/.husky/pre-commit"

render_text_files "$TARGET_ROOT" "$PROJECT_NAME"

(
  cd "$TARGET_ROOT"
  git init -q
  pnpm install
  pnpm exec prettier --write .
  pnpm lint-full
  pnpm test
)

printf 'Bootstrapped downstream repo in %s\n' "$TARGET_ROOT"

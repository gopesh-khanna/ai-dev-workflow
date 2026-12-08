#!/usr/bin/env bash
# Installs the AI-assisted development workflow kit into a project.
#
# Usage:
#   install.sh [TARGET_DIR] [--agent claude|codex|none] [--dry-run]
#
#   TARGET_DIR   Project folder. Created if missing. Default: current folder.
#   --agent      Agent adapter to install: claude or codex. Default: claude. "none" = core only.
#   --dry-run    Show what would be copied or skipped; change nothing.
#
# Behaviour:
#   - Copies kit/core/ and the chosen adapter into TARGET_DIR.
#   - Never overwrites: existing files are skipped and listed at the end.
#   - Runs `git init -b main` if TARGET_DIR is not already a git repository.
#   - Makes the scripts executable.
#
# Written for bash 3.2 (the macOS default), so no associative arrays or mapfile.
set -euo pipefail

KIT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET="."
AGENT="claude"
DRY_RUN=0

# ---- Parse arguments -------------------------------------------------------
while [[ $# -gt 0 ]]; do
  case "$1" in
    --agent)   AGENT="${2:-}"; shift 2 ;;
    --dry-run) DRY_RUN=1; shift ;;
    -h|--help) sed -n '2,18p' "$0"; exit 0 ;;
    -*)        echo "Unknown option: $1" >&2; exit 1 ;;
    *)         TARGET="$1"; shift ;;
  esac
done

if [[ "$AGENT" != "none" && ! -d "$KIT_DIR/kit/adapters/$AGENT" ]]; then
  echo "Unknown agent adapter: $AGENT (available: $(ls "$KIT_DIR/kit/adapters" | tr '\n' ' ')none)" >&2
  exit 1
fi

# ---- Prepare the target ----------------------------------------------------
if [[ $DRY_RUN -eq 0 ]]; then
  mkdir -p "$TARGET"
fi
TARGET_ABS="$(cd "$TARGET" 2>/dev/null && pwd || echo "$TARGET")"

if [[ "$TARGET_ABS" == "$KIT_DIR"* ]]; then
  echo "Refusing: the target is inside the kit itself." >&2
  exit 1
fi

copied=0
skipped_list=""

# Copy every file under SOURCE into the target, preserving paths, never overwriting.
copy_tree() {
  local source="$1"
  local rel dest
  while IFS= read -r file; do
    rel="${file#"$source"/}"
    dest="$TARGET_ABS/$rel"
    if [[ -e "$dest" ]]; then
      skipped_list="$skipped_list  $rel"$'\n'
    else
      if [[ $DRY_RUN -eq 1 ]]; then
        echo "  would copy  $rel"
      else
        mkdir -p "$(dirname "$dest")"
        cp "$file" "$dest"
      fi
      copied=$((copied + 1))
    fi
  done < <(find "$source" -type f | sort)
}

echo "Installing kit into $TARGET_ABS (agent: $AGENT)"
[[ $DRY_RUN -eq 1 ]] && echo "Dry run: nothing will be changed."

copy_tree "$KIT_DIR/kit/core"
if [[ "$AGENT" != "none" ]]; then
  copy_tree "$KIT_DIR/kit/adapters/$AGENT"
fi

# ---- Finish ----------------------------------------------------------------
if [[ $DRY_RUN -eq 0 ]]; then
  chmod +x "$TARGET_ABS"/scripts/*.sh "$TARGET_ABS"/scripts/agent-hooks/*.sh 2>/dev/null || true
  if ! git -C "$TARGET_ABS" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    git -C "$TARGET_ABS" init -b main >/dev/null
    echo "Initialised a new git repository (branch: main)."
  fi
fi

echo
echo "Files copied: $copied"
if [[ -n "$skipped_list" ]]; then
  echo "Skipped because they already exist (merge by hand if needed):"
  printf "%s" "$skipped_list"
fi

cat <<EOF

Next steps (see README.md, Phase 0):
  1. cd $TARGET_ABS
  2. uv init (new projects only), then: uv add --dev ruff pyright pytest
  3. Fill in AGENTS.md, starting with the Principles section.
  4. Copy the CI example for your platform from the kit's ci-examples/ folder.
  5. Add a remote (GitHub or Azure DevOps), push, and protect the main branch.
  6. Codex only: trust the project when Codex asks, then review and trust the hooks with /hooks.
EOF

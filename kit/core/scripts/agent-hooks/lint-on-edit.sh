#!/usr/bin/env bash
# Edit check: runs after each file edit. It cannot undo the edit; exit code 2
# sends the lint errors back so the agent fixes them while it has the context.
# Input on stdin, one of:
#   Claude Code: {"tool_input": {"file_path": "/repo/src/app.py"}}
#   Codex:       {"tool_name": "apply_patch", "tool_input": {"command": "*** Begin Patch\n*** Update File: src/app.py\n..."}}
set -uo pipefail

input=$(cat)
cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"

# Collect the edited files. Claude Code names one file; a Codex patch can touch
# several, each on an "*** Add File:", "*** Update File:" or "*** Move to:" line.
files=$(jq -r '.tool_input.file_path // empty' <<<"$input")
if [[ -z "$files" ]]; then
  files=$(jq -r '.tool_input.command // "" | if type == "array" then join("\n") else . end' <<<"$input" \
    | sed -n -E 's/^\*\*\* (Add File|Update File|Move to): (.*)$/\2/p')
fi

status=0
errors=""
while IFS= read -r file; do
  # Python files only, and only files that still exist. Extend for other languages.
  [[ "$file" == *.py && -f "$file" ]] || continue

  # Lint first: --fix can remove code (e.g. an unused import), which changes layout.
  # Then format, so the file is always left formatted.
  if ! out=$(uv run ruff check --fix "$file" 2>&1); then
    status=2
    errors+="Lint errors in $file:"$'\n'"$out"$'\n'
  fi
  uv run ruff format "$file" >/dev/null 2>&1
done <<<"$files"

if [[ $status -ne 0 ]]; then
  printf "%s" "$errors" >&2
  exit 2
fi

exit 0

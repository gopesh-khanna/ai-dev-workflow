#!/usr/bin/env bash
# Edit check: runs after each file edit. It cannot undo the edit; exit code 2
# sends the lint errors back so the agent fixes them while it has the context.
# Input on stdin, e.g. {"tool_input": {"file_path": "/repo/src/app.py"}}
set -uo pipefail

file=$(jq -r '.tool_input.file_path // ""')

# Python files only. Extend when the project adds other languages.
[[ "$file" == *.py ]] || exit 0

# Lint first: --fix can remove code (e.g. an unused import), which changes layout.
# Then format, so the file is always left formatted.
out=$(uv run ruff check --fix "$file" 2>&1)
lint_status=$?
uv run ruff format "$file" >/dev/null 2>&1

if [[ $lint_status -ne 0 ]]; then
  echo "Lint errors in $file:" >&2
  echo "$out" >&2
  exit 2
fi

exit 0

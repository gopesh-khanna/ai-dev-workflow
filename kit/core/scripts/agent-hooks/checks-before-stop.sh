#!/usr/bin/env bash
# Stop check: runs scripts/check.sh when the agent tries to finish.
# Exit code 2 refuses the stop and sends the failures back, so the agent keeps fixing.
# Input on stdin, e.g. {"stop_hook_active": false} (same field in Claude Code and Codex).
set -uo pipefail

input=$(cat)
cd "${CLAUDE_PROJECT_DIR:-$(git rev-parse --show-toplevel)}"

# Loop guard: if the agent is already continuing because of this check and the
# checks still fail, let it stop. CI and the review are the backstop.
if [[ $(jq -r '.stop_hook_active // false' <<<"$input") == "true" ]]; then
  exit 0
fi

# Skip when no Python changed (uncommitted, or on this branch versus main),
# so answering a question does not trigger a full check run.
changed=$( { git status --porcelain -- '*.py'; git diff --name-only main...HEAD -- '*.py' 2>/dev/null; } )
[[ -n "$changed" ]] || exit 0

if ! out=$(scripts/check.sh 2>&1); then
  echo "Checks failed. Fix these before finishing:" >&2
  echo "$out" | tail -n 40 >&2
  exit 2
fi

exit 0

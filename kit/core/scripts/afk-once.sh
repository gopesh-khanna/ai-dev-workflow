#!/usr/bin/env bash
# Runs ONE unattended (AFK) slice, then stops so the commit can be reviewed.
# Same permissions and hooks as a supervised session; nothing is switched off.
# Usage: scripts/afk-once.sh               (Claude Code)
#        AGENT=codex scripts/afk-once.sh   (Codex)
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"

if [[ $(git branch --show-current) == "main" ]]; then
  echo "Refusing: AFK work never runs on main." >&2; exit 1
fi
if [[ -n $(git status --porcelain) ]]; then
  echo "Refusing: commit or stash changes first." >&2; exit 1
fi

PROMPT="Read AGENTS.md. In issues/, pick the open issue tagged AFK with the lowest number whose blockers are all in issues/done/. Implement only that issue using the tdd skill. When scripts/check.sh passes, commit and move the issue file to issues/done/. If no AFK issue is ready, or the issue needs a human decision, stop and explain why."

case "${AGENT:-claude}" in
  # -p runs headless; acceptEdits allows file edits, while shell commands
  # still follow the allow and deny lists in .claude/settings.json
  claude) claude -p "$PROMPT" --permission-mode acceptEdits ;;
  # Check the sandbox and approval flags for your Codex version before first use
  codex)  codex exec "$PROMPT" ;;
  *) echo "Unknown AGENT: ${AGENT}" >&2; exit 1 ;;
esac

git log -1 --stat

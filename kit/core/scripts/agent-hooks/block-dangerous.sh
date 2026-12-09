#!/usr/bin/env bash
# Command guard: runs before every shell command the agent issues.
# Claude Code and Codex both pass the pending command as JSON on stdin, e.g.
#   {"tool_input": {"command": "rm -rf build"}}
# Exit code 2 blocks the command; text on stderr is shown to the agent.
set -euo pipefail

# The command may arrive as a string or as a list of arguments.
cmd=$(jq -r '.tool_input.command // "" | if type == "array" then join(" ") else . end')

# A tripwire, not a complete list. Permissions, git and CI are the other layers.
patterns=(
  'rm -rf' 'rm -fr'
  'git push --force' 'git push -f'
  'git reset --hard' 'git clean -f'
  'git branch -D'
  'DROP TABLE' 'DROP DATABASE' 'TRUNCATE'
  'chmod -R 777'
)

for p in "${patterns[@]}"; do
  # -i ignores case; -F matches plain text, not a regex
  if grep -qiF -- "$p" <<<"$cmd"; then
    echo "Blocked by block-dangerous.sh: '$p' is not allowed. Explain why it is needed and ask the developer to run it." >&2
    exit 2
  fi
done

exit 0

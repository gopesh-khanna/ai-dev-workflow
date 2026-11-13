#!/usr/bin/env bash
# All quality checks, defined once.
# Called by the stop hook, by CI (GitHub Actions or Azure Pipelines) and by hand.
# Exits non-zero on the first failure.
set -euo pipefail

# Run from the repository root wherever the script is called from.
cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"

echo "==> Format (ruff format --check)"
uv run ruff format --check

echo "==> Lint (ruff check)"
uv run ruff check

echo "==> Type check (pyright)"
uv run pyright

echo "==> Tests (pytest)"
# pytest exits with code 5 when it finds no tests. That is expected in a new
# project, so treat it as a pass with a warning instead of a failure.
set +e
uv run pytest -q
code=$?
set -e
if [[ $code -eq 5 ]]; then
  echo "No tests found yet. Add tests before the first feature is merged."
elif [[ $code -ne 0 ]]; then
  exit "$code"
fi

echo "==> All checks passed"

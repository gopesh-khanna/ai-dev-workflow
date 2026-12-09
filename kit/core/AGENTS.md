# <Project name>

<Two or three lines: what this project is and who uses it.>

## Principles
Non-negotiable. Every spec, ticket and review is checked against these.
- Every behaviour change ships with a test that failed before the change.
- The simplest design that meets the spec. No speculative abstractions.
- No new dependency without a record in docs/decisions/.
- Secrets come from environment variables. Never read, print or commit .env files.
- Never test against production data. Use fixtures in tests/fixtures/.
- When a decision is unclear or irreversible, stop and ask. Explain the trade-off.

## Commands
- Install: uv sync
- Format: uv run ruff format
- Lint: uv run ruff check --fix
- Type check: uv run pyright
- Test: uv run pytest
- All checks (what CI runs): scripts/check.sh

## How we work
- Specs live in docs/spec/. Tickets live in tickets/; finished tickets move to tickets/done/.
- Work on one ticket per session. Read the ticket and its spec before starting.
- Build with test-driven development: failing test, code to pass it, tidy up.
- Run scripts/check.sh before committing. One commit per ticket.
  Commit message: what changed, why, and any decision made.
- Never push, merge or change branch protection. The developer does that.
- Use the explorer subagent when a task needs many files read; work from its summary.
- Use the reviewer subagent when the developer asks for a review. Report its findings unchanged.

## Approved documents
<Documents the agent must follow, one line each: path and what it covers. Remove this section if there are none.>

## Structure
<Main folders and what lives in each.>

## Gotchas
<Lessons learned. Added in Phase 6.>

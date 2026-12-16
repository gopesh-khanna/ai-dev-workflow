---
name: implement
description: Build one ticket from tickets/ test-first, run the checks, commit, and move the ticket to tickets/done/.
disable-model-invocation: true
---

# Implement

Build one **ticket** from `tickets/`: test-first, with the checks passing, in one commit. One ticket per session. Review happens once per branch in Phase 5, not here.

## Process

### 1. Load the ticket

The developer names a ticket by path or number (`tickets/003-load-customers.md` or `003`). If the reference matches no ticket or more than one, ask. State the ticket's number and title before starting.

Read, in this order:
- the ticket
- the spec it names, in `docs/spec/`, and the user stories it covers
- `AGENTS.md`, the approved documents it lists that bear on this ticket, and the relevant records in `docs/decisions/`

If the ticket needs many files read, use the explorer subagent and work from its summary.

### 2. Check the ticket is ready

Stop and tell the developer, without writing code, if any of these fail:
- Every ticket under **Blocked by** is in `tickets/done/`.
- The **Slice approved by** line in Sign-off is filled in.
- The current branch is not `main`.

### 3. Agree the seams

From the ticket's **Tests that will prove it**, list the tests you will write, one per acceptance criterion, and the seam each tests at. Show the list and wait for the developer's approval before writing any test. Change the list if the developer asks; if the change alters what the ticket delivers, say so and suggest updating the ticket.

### 4. Build with TDD

Use the `tdd` skill at the agreed seams: one failing test, the code to pass it, then the next. While building:
- run the type check and single test files regularly, using the commands in `AGENTS.md`
- build only this ticket; note anything outside it as a candidate new ticket, and do not build it
- if the ticket turns out wrong or impossible as written, stop and ask; do not change its acceptance criteria to fit the code
- if the session grows long before the ticket is done, run the `handoff` skill and continue in a fresh session

### 5. Verify

Run `scripts/check.sh`. Fix every failure before going on. Then tick each acceptance criterion in the ticket that a passing test now proves. An unticked criterion means the ticket is not done: return to step 4, or ask.

### 6. Commit

1. Move the ticket to `tickets/done/` with `git mv`, so the move lands in the same commit as the code.
2. Commit everything on the current branch. Message: what changed, why, and any decision made, with the ticket number in the first line.
3. Do not push, and do not fill in Sign-off. Human testing and its sign-off happen in Phase 5.

### 7. Report

Tell the developer, briefly:
- what was built, and the tests that prove each acceptance criterion
- any decision made that is not in the spec or ticket; suggest a record in `docs/decisions/` if it is an architecture choice
- candidate new tickets found along the way
- the next ticket on the frontier: the lowest-numbered ticket whose blockers are all in `tickets/done/`

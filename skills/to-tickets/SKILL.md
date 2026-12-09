---
name: to-tickets
description: Break a spec into tracer-bullet tickets (slices), each with acceptance criteria, the tests that will prove them and its blocking tickets, saved as one file per ticket in tickets/.
disable-model-invocation: true
---

# To Tickets

Break a spec into a set of **tickets**: tracer-bullet vertical slices, each declaring the tickets that **block** it. Tickets live in `tickets/` as one markdown file each; finished tickets move to `tickets/done/`.

## Process

### 1. Gather context

Read the spec the user names (a path in `docs/spec/`), or the newest spec there if none is named. Read the approved documents it lists under Sources.

### 2. Explore the codebase (optional)

If you have not already explored the codebase, do so to understand the current state of the code. Ticket titles and descriptions should use the project's domain glossary vocabulary, and respect the approved documents listed in `AGENTS.md` and the decision records in `docs/decisions/`.

Look for opportunities to prefactor the code to make the implementation easier. "Make the change easy, then make the easy change."

### 3. Draft vertical slices

Break the work into **tracer bullet** tickets.

<vertical-slice-rules>

- Each slice cuts a narrow but COMPLETE path through every layer (schema, API, UI, tests): vertical, NOT a horizontal slice of one layer
- A completed slice is demoable or verifiable on its own
- Each slice is sized to fit in a single fresh context window
- Any prefactoring should be done first

</vertical-slice-rules>

Give each ticket its **blocking edges**: the other tickets that must complete before it can start. A ticket with no blockers can start immediately.

**Wide refactors are the exception to vertical slicing.** A **wide refactor** is one mechanical change (rename a column, retype a shared symbol) whose **blast radius** fans across the whole codebase, so a single edit breaks thousands of call sites at once and no vertical slice can land green. Don't force it into a tracer bullet; sequence it as **expand–contract**. First expand: add the new form beside the old so nothing breaks. Then migrate the call sites over in batches sized by blast radius (per package, per directory), each batch its own ticket blocked by the expand, keeping CI green batch to batch because the old form still exists. Finally contract: delete the old form once no caller remains, in a ticket blocked by every migrate batch. When even the batches can't stay green alone, keep the sequence but let them share an integration branch that all block a final integrate-and-verify ticket; green is promised only there.

### 4. Quiz the user

Present the proposed breakdown as a numbered list. For each ticket, show:

- **Title**: short descriptive name
- **Blocked by**: which other tickets (if any) must complete first
- **What it delivers**: the end-to-end behaviour this ticket makes work
- **User stories**: the spec user story numbers it covers

Ask the user:

- Does the granularity feel right? (too coarse / too fine)
- Are the blocking edges correct: does each ticket only depend on tickets that genuinely gate it?
- Should any tickets be merged or split further?

Iterate until the user approves the breakdown.

### 5. Save the tickets

Write the approved tickets as one file per ticket: `tickets/NNN-<slug>.md`, in dependency order (blockers first). `NNN` continues from the highest number already used in `tickets/` and `tickets/done/`, so numbers are never reused. Use the template below: one ticket per file, never a single combined file. Do not commit them.

Work the **frontier**: any ticket whose blockers are all done. For a purely linear chain that means top to bottom.

Do not edit the spec. Show the developer the list of files and ask them to approve the slices and fill in the Sign-off line of each ticket.

<ticket-template>

# <NNN>: <Ticket title>

**Spec:** `docs/spec/<NNN-name>.md`, user stories <numbers>

**What to build:** the end-to-end behaviour this ticket makes work, from the user's perspective, not a layer-by-layer implementation list.

**Blocked by:** the numbers and titles of the tickets that gate this one, or "None (can start immediately)".

## Acceptance criteria

- [ ] Criterion 1
- [ ] Criterion 2

## Tests that will prove it

One line per criterion: the behaviour the test checks and the seam it tests at. The tests are written first, before any code.

## Sign-off

- Slice approved by: <name>, <date>
- Human testing passed by: <name>, <date>

</ticket-template>

Avoid specific file paths or code snippets: they go stale fast. Exception: if a prototype produced a snippet that encodes a decision more precisely than prose can (state machine, reducer, schema, type shape), inline it and note briefly that it came from a prototype. Trim to the decision-rich parts, not a working demo, just the important bits.

# Harness skills

Workflow skills for this harness. Copy the skill folders into a project's `.agents/skills/` (Codex) or `~/.claude/skills/` (Claude Code).

| Skill | Workflow step | Source |
| --- | --- | --- |
| `brainstorm` | 1. Brainstorm | Adapted from `grilling` |
| `to-spec` | 2. Spec | Adapted from `to-spec` |
| `to-tickets` | 3. Slice | Adapted from `to-tickets` |
| `implement` | 4. Implement | Adapted from `implement` |
| `tdd` | 4 and 5. Write tests, write code | Unchanged |
| `handoff` | Long slices | Unchanged |

Based on [github.com/mattpocock/skills](https://github.com/mattpocock/skills), MIT licence (see `LICENSE`), copied 9 Dec 2026.

Changes from the originals:
- `brainstorm`: answers from `AGENTS.md`, its approved documents, `docs/decisions/` and the code before asking, citing file and section; ends with a summary (problem, scope, out of scope, decisions with sources, assumptions) and points to `to-spec`.
- `to-spec`: saves the spec to `docs/spec/NNN-<slug>.md` instead of an issue tracker; no triage labels; adds Sources, Assumptions and Sign-off sections.
- `to-tickets`: reads a spec from `docs/spec/`; saves one ticket per file to `tickets/NNN-<slug>.md`, numbered across `tickets/` and `tickets/done/`; no tracker or labels; each ticket lists its spec user stories, the tests that will prove each criterion, and a Sign-off section.
- `implement` (added 16 Dec 2026): reads the ticket from `tickets/` and its spec from `docs/spec/` instead of an issue tracker; stops if a blocker is not in `tickets/done/`, the slice is not approved or the branch is `main`; proposes the tests and seams from the ticket for approval before coding; runs `scripts/check.sh` instead of separate commands; ticks acceptance criteria, moves the ticket to `tickets/done/` in the same commit, and leaves Sign-off for Phase 5. Drops the per-session `code-review` call: review runs once per branch in Phase 5 with the reviewer subagent.

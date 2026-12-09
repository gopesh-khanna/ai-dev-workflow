# Harness skills

Workflow skills for this harness. Copy the skill folders into a project's `.agents/skills/` (Codex) or `~/.claude/skills/` (Claude Code).

| Skill | Workflow step | Source |
| --- | --- | --- |
| `brainstorm` | 1. Brainstorm | Adapted from `grilling` |
| `to-spec` | 2. Spec | Adapted from `to-spec` |
| `to-tickets` | 3. Slice | Adapted from `to-tickets` |
| `tdd` | 4 and 5. Write tests, write code | Unchanged |
| `handoff` | Long slices | Unchanged |

Based on [github.com/mattpocock/skills](https://github.com/mattpocock/skills), MIT licence (see `LICENSE`), copied 9 Dec 2026.

Changes from the originals:
- `brainstorm`: answers from `AGENTS.md`, its approved documents, `docs/decisions/` and the code before asking, citing file and section; ends with a summary (problem, scope, out of scope, decisions with sources, assumptions) and points to `to-spec`.
- `to-spec`: saves the spec to `docs/spec/NNN-<slug>.md` instead of an issue tracker; no triage labels; adds Sources, Assumptions and Sign-off sections.
- `to-tickets`: reads a spec from `docs/spec/`; saves one ticket per file to `tickets/NNN-<slug>.md`, numbered across `tickets/` and `tickets/done/`; no tracker or labels; each ticket lists its spec user stories, the tests that will prove each criterion, and a Sign-off section.

# AI-assisted development workflow

A workflow and starter kit for building software with an AI coding agent: new applications, features on existing code and data pipelines. It adapts Matt Pocock's seven phases of AI development, adds the constitution from GitHub Spec Kit and the fresh-context review from Superpowers, and wraps the agent in a safety harness of permissions, hooks, git, tests and CI.

The kit installs into any local folder, and the project can then be pushed to GitHub, Azure DevOps or any other git host.

## Contents

1. [Quick start](#quick-start)
2. [What is in the kit](#what-is-in-the-kit)
3. [Installing](#installing)
4. [Principles](#principles)
5. [Sizing a job](#sizing-a-job)
6. [The safety harness](#the-safety-harness)
7. [The phases](#the-phases)
8. [Quality checks and CI](#quality-checks-and-ci)
9. [File reference](#file-reference)
10. [Adding another agent](#adding-another-agent)
11. [Troubleshooting](#troubleshooting)
12. [Checklist](#checklist)
13. [Evolving the workflow](#evolving-the-workflow)

## Quick start

From inside a new or existing project folder:

```bash
git clone --depth 1 <kit-repo-url> /tmp/aidw && /tmp/aidw/install.sh . --agent claude && rm -rf /tmp/aidw
```

Use `--agent codex` for Codex. Then follow [Phase 0](#phase-0-set-up-the-repository-once).

## What is in the kit

```text
ai-dev-workflow/
  README.md                          this guide (the master copy)
  install.sh                         copies the kit into a project
  ci-examples/
    github-ci.yml                    CI for GitHub Actions
    azure-pipelines.yml              CI for Azure Pipelines
  skills/                            workflow skills; copy into each agent's skills folder
    brainstorm/ to-spec/ to-tickets/ implement/ tdd/ handoff/
    LICENSE  NOTICE.md               source, licence and changes
  kit/
    core/                            works with any agent
      AGENTS.md                      instructions every agent reads
      .gitignore                     keeps secrets and build files out of git
      docs/spec/                     specs, one per feature
      docs/decisions/                decision records
      docs/learning-log.md           lessons learned
      tickets/  tickets/done/        tickets (one slice each), open and finished
      scripts/check.sh               all quality checks, defined once
      scripts/agent-hooks/           command guard, edit check, stop check
    adapters/
      claude/                        Claude Code wiring
        CLAUDE.md                    imports AGENTS.md
        .claude/settings.json        permissions and hook registration
        .claude/agents/explorer.md   explorer subagent
        .claude/agents/reviewer.md   reviewer subagent
      codex/                         Codex wiring (Codex reads AGENTS.md natively)
        .codex/config.toml           sandbox, approvals, subagent limits
        .codex/hooks.json            hook registration
        .codex/rules/default.rules   command rules
        .codex/agents/explorer.toml  explorer subagent
        .codex/agents/reviewer.toml  reviewer subagent
```

**Core and adapters.** The core is everything that stays the same whatever agent is used: the instructions, the hook logic, the scripts and the folders. An adapter is the layer of files one agent needs in its own format and location: settings, hook registration and the subagent definitions. Each adapter holds the full subagent instructions in its own format, because each agent expects its subagents in a fixed place. Adding an agent means adding an adapter folder, without changing the core.

**CI is not an adapter.** All checks live in `scripts/check.sh`. A CI file only tells the host platform to run that script on a clean machine, so the kit ships one short example per platform in `ci-examples/`, copied into the project when its remote is chosen.

## Installing

### Once per machine

| Tool | Purpose | Install |
| --- | --- | --- |
| git | Version control | Usually preinstalled |
| uv | Python packages and environments | [docs.astral.sh/uv](https://docs.astral.sh/uv/) |
| jq | Lets the hook scripts read JSON | `brew install jq` (macOS) or your package manager |
| Claude Code or Codex | The coding agent | [docs.claude.com](https://docs.claude.com) or [developers.openai.com/codex](https://developers.openai.com/codex) |

Copy the workflow skills from this repository's `skills/` folder (`brainstorm`, `to-spec`, `to-tickets`, `implement`, `tdd`, `handoff`) into `~/.claude/skills/` (Claude Code) or the project's `.agents/skills/` (Codex). They are adapted from [github.com/mattpocock/skills](https://github.com/mattpocock/skills) to write to `docs/spec/` and `tickets/`; `skills/NOTICE.md` lists the changes. Read each before first use.

### Into a project

```bash
# Inside the project folder (created first if it is a new project)
git clone --depth 1 <kit-repo-url> /tmp/aidw && /tmp/aidw/install.sh . && rm -rf /tmp/aidw
```

`install.sh` options:

| Option | Effect |
| --- | --- |
| `TARGET_DIR` | Folder to install into. Created if missing. Default: the current folder |
| `--agent claude\|codex` | Agent adapter to install. Default: `claude`. `none` installs the core only |
| `--dry-run` | Lists what would be copied and skipped; changes nothing |

The installer copies the core and the chosen adapter, never overwrites an existing file, lists every file it skipped, makes the scripts executable, and runs `git init -b main` if the folder is not yet a repository.

### Existing repositories

Run with `--dry-run` first. Files the repository already has (commonly `.gitignore`, `AGENTS.md`, `.claude/settings.json` or `.codex/config.toml`) are skipped; merge the kit's version into them by hand. The kit's files can be read in the kit repository on the git host.

### Choosing a remote

The project is a plain local git repository until a remote is added. Create an empty repository on the chosen host, then:

```bash
git remote add origin <repository-url>
git push -u origin main
```

Then add CI and protect `main`.

**GitHub**

1. Copy `ci-examples/github-ci.yml` to `.github/workflows/ci.yml` and push.
2. In the repository: Settings, then Rules (or Branches), then add a rule for `main`. Require a pull request before merging, and require the `checks` status check to pass.

**Azure DevOps**

1. Copy `ci-examples/azure-pipelines.yml` to `azure-pipelines.yml` in the project root and push.
2. Pipelines, then New pipeline, then Existing Azure Pipelines YAML file, and select it.
3. Repos, then Branches, then the options menu on `main`, then Branch policies. Add Build validation with the pipeline. For a solo project, require one reviewer and allow requestors to approve their own changes.

### Updating the kit

Improve the kit in its own repository and record the change in [Evolving the workflow](#evolving-the-workflow). Projects keep the copy they were installed with; carry worthwhile changes across by hand. Each project adapts its files, so automatic updates would overwrite those changes.

## Principles

- **The developer decides; the agent executes.** Every phase that sets direction ends at a gate the developer approves.
- **Files carry the memory.** Each phase writes a file, and the next phase starts from that file in a fresh session. Context stays small and the agent stays accurate.
- **Proof before done.** Work is complete when the checks and CI pass, whatever the agent reports.
- **Small slices.** Each slice is a thin, working path through every layer, reviewable in one sitting.
- **Understand before approving.** When a decision or diff is unclear, ask the agent to explain the trade-off first. Record what you learn in `docs/learning-log.md`.
- **One set of instructions.** Agent instructions live in `AGENTS.md`. Agent-specific files only point to it or wire up the harness.

## Sizing a job

| Size | Example | Phases | Spec |
| --- | --- | --- | --- |
| Small | Bug fix, script, config change | 1 (short), 4, 5 | Five-line spec inside the ticket file |
| Medium | Feature on existing code | 1 to 6 | Spec |
| Large | New application, new pipeline, major change | 0 to 6 | Spec and decision records for architecture choices |

When unsure, size up. Complexity found mid-job moves the job up a size, never down.

## The safety harness

The harness has five layers, strictest first. Each layer catches what the one before it misses; no single layer is trusted alone.

| Layer | Job | Claude Code | Codex |
| --- | --- | --- | --- |
| 1. Permissions | Decide what the agent may do at all | Allow and deny lists in `.claude/settings.json` | Sandbox and approvals in `.codex/config.toml`; command rules in `.codex/rules/` |
| 2. Hooks | Run deterministic checks every time, whatever the model decides | `scripts/agent-hooks/`, registered in `.claude/settings.json` | `scripts/agent-hooks/`, registered in `.codex/hooks.json` |
| 3. Git | Make every change reversible | Branch per spec, commit per ticket | Same |
| 4. Tests and CI | Prove the code works on a clean machine | `scripts/check.sh`, run by the stop check and by CI | Same |
| 5. The developer | Judge direction and design | The gates in Phases 1, 2, 3 and 5 | Same |

CI is the only automated layer outside the agent's reach, so it is the final authority on whether code is ready to merge.

Rule of thumb: use permissions for fixed rules ("never read `.env`") and hooks for rules that need logic ("block `rm -rf` outside `tmp/`").

### Hooks

| Hook | Script | Fires | Purpose |
| --- | --- | --- | --- |
| Command guard | `block-dangerous.sh` | Before any shell command | Blocks destructive commands such as `rm -rf`, force push, `git reset --hard` and `DROP TABLE` |
| Edit check | `lint-on-edit.sh` | After each file edit | Lints, auto-fixes and formats the changed files; reports remaining errors so the agent fixes them while it has the context |
| Stop check | `checks-before-stop.sh` | When the agent tries to finish | Runs `scripts/check.sh`; on failure, sends the agent back to fix it |

A hook blocks an action by exiting with code 2; its message is shown to the agent. The stop check lets the agent stop after one failed retry, so it never loops forever; CI and review catch what remains.

The same three scripts serve both agents. Both send the pending command as `tool_input.command` and the stop loop guard as `stop_hook_active`. For edits, Claude Code sends `tool_input.file_path`, while Codex sends an `apply_patch` patch; the edit check reads the file names from either. Codex runs project hooks only after the developer has reviewed and trusted them with `/hooks`, and again after any change to them.

### Permissions (Claude Code)

- **Allow** lists commands the agent runs without asking: the quality checks and local git.
- **Deny** always wins over allow. The agent cannot read `.env` files or `secrets/`, push code, or fetch from the internet through the shell. Pushing is done by the developer in Phase 5.
- Anything in neither list prompts for approval. When a prompt keeps recurring for a safe command, add it to allow.

### Permissions (Codex)

- **Sandbox:** `workspace-write`. The agent edits files inside the project only. The sandbox keeps `.git`, `.codex` and `.agents` read-only, so the agent cannot change its own settings, rules, hooks or skills, and each commit asks the developer for approval.
- **Network:** off for agent commands. The developer installs packages (`uv sync`).
- **Approvals:** `on-request`. Anything that needs to leave the sandbox asks the developer first.
- **Command rules:** `git push`, `curl` and `wget` are forbidden; `git reset`, `git clean` and `git rebase` prompt every time. Test a rule with `codex execpolicy check`.
- **Secrets:** `config.toml` carries a commented-out permission profile that denies reads of `.env` files and `secrets/`. Permission profiles are a Codex beta feature; check the current documentation before enabling it.
- Codex loads project settings, rules and hooks only once the project is trusted.

### Agents within the agent

Both subagents are defined in each adapter, so every project has the same two whatever the agent.

| Agent | Used in | Why | Defined in |
| --- | --- | --- | --- |
| Explorer | Phase 1, and whenever a lot of code must be read | Reads widely and returns a summary, keeping the main session's context clean | `.claude/agents/explorer.md`, `.codex/agents/explorer.toml` |
| Reviewer | Phase 5 | Fresh context; instructed never to edit. It never saw the reasoning behind the code, so it judges the change only against the spec and `AGENTS.md` | `.claude/agents/reviewer.md`, `.codex/agents/reviewer.toml` |

The two definitions of each subagent carry the same instructions. When changing one, change the other in the kit. For a more independent review, set the reviewer to a different model from the one that writes the code (the `model` setting in either file).

Claude Code enforces each subagent's tool list, so neither can edit files. Codex subagents inherit the main session's sandbox, approvals and model provider, and a custom agent file can change only the model and reasoning effort; there, the instructions forbid edits, and any change would show in the diff at review.

## The phases

```mermaid
flowchart LR
    P0[0 Set up repository] --> P1[1 Brainstorm]
    P1 --> P2[2 Spec]
    P2 --> P3[3 Slice]
    P3 --> P4[4 Implement]
    P4 --> P5[5 Review and QA]
    P5 -->|gaps become new tickets| P4
    P5 --> P6[6 Ship and record]
```

Phase 0 runs once per repository; Phases 1 to 6 run for every spec. Phases 1, 2, 3 and 5 end at an approval gate. Every slice is built in a session the developer starts and watches. Start each phase in a fresh session (`/clear` in Claude Code, `/new` in Codex), because the file from the previous phase carries everything the next one needs.

### Phase 0: Set up the repository (once)

- **Purpose:** give every session the same rules, tools and safety checks.
- **Steps:**
    1. Install the kit ([Installing](#installing)).
    2. For a new project, run `uv init --package`. It creates a `src/` layout that tests can import without extra configuration.
    3. Add the development tools: `uv add --dev ruff pyright pytest`.
    4. Write the Principles section of `AGENTS.md` (the constitution, below), then the Structure section.
    5. Read every hook, setting and script, and adjust it to the project.
    6. Choose the remote, add CI and protect `main` ([Choosing a remote](#choosing-a-remote)).
    7. Codex only: trust the project, then review and trust the hooks with `/hooks`.
- **Output:** a repository where the hooks fire, CI runs and `AGENTS.md` is complete.
- **Gate:** make a trivial change and confirm the edit check, the stop check and CI all run.

**The constitution** is the Principles section of `AGENTS.md`: a short list of non-negotiable rules that every spec, ticket and review is checked against. The kit's defaults: every behaviour change has a test; the simplest design that meets the spec; no new dependency without a decision record; secrets never in code; no production data in tests; stop and ask when a decision is unclear. Write it in Phase 0, before the first brainstorm. For an existing repository, write it when the repository adopts this workflow. Change it only deliberately, in Phase 6.

### Phase 1: Brainstorm

- **Purpose:** agree what to build before anything is written down.
- **Steps:** run `brainstorm` with a one-paragraph description. The agent answers what it can from `AGENTS.md`, the approved documents, `docs/decisions/` and the code (through the explorer subagent), citing each source. It asks the rest in rounds, each question with a recommended answer. Challenge any recommendation you do not understand.
- **Output:** an approved summary: problem, scope, out of scope, decisions with sources, assumptions.
- **Gate:** you can state the problem, the scope and what is out of scope in three sentences.

### Phase 2: Spec

- **Purpose:** turn the brainstorm into the document all later work is checked against.
- **Steps:** in the same session, run `to-spec`. It saves `docs/spec/NNN-name.md` with the problem, the solution, numbered user stories, implementation and testing decisions, sources, assumptions and a sign-off section. Record each architecture choice in `docs/decisions/`.
- **Output:** the spec.
- **Gate:** the spec is approved and its sign-off filled in. If it cannot be explained to a colleague as written, it is not ready.

### Phase 3: Slice

- **Purpose:** break the spec into tickets an agent can finish in one session.
- **Steps:** in a new session, run `to-tickets` on the spec. Each ticket is one slice: a thin vertical path through every layer, saved as `tickets/NNN-short-title.md` with the user stories it covers, acceptance criteria, the tests that will prove them, blockers and a sign-off section.
- **Output:** the ticket files.
- **Gate:** the tickets are approved.

### Phase 4: Implement

- **Purpose:** build one slice at a time, with proof.
- **Steps:**
    1. Create a branch for the spec if none exists.
    2. One ticket per session: run `implement` with the ticket. It reads the ticket, its spec and the relevant approved documents, and stops if a blocker is not done, the slice is not approved or the branch is `main`.
    3. Approve the tests it proposes, one per acceptance criterion, and the seam each tests at.
    4. It builds with `tdd`: a failing test, the code to pass it, then the next. The edit check runs on every edit; the stop check blocks finishing until all checks pass.
    5. It ticks the proven acceptance criteria, moves the ticket to `tickets/done/` and makes one commit, stating what changed and why. Human testing and Sign-off wait for Phase 5.
    6. If a session grows long before the ticket is done, `implement` runs `handoff` to continue in a fresh session.
- **Review:** runs once per branch in Phase 5, not per ticket, so each ticket session stays short.
- **Supervision:** the developer starts each ticket, watches the session and answers questions as they arise.
- **Output:** commits on the branch, one per ticket.

### Phase 5: Review and QA

- **Purpose:** check the work against the spec with fresh eyes, then by hand.
- **Steps:**
    1. Push the branch and open a pull request. CI must pass before any review starts.
    2. Ask the reviewer subagent to review the branch against the spec.
    3. Test the feature by hand against each user story.
    4. Each gap becomes a new ticket and returns to Phase 4.
- **Output:** a pull request with passing CI and no open findings.
- **Gate:** the feature is ready to demonstrate.

### Phase 6: Ship and record

- **Purpose:** release, and make the next project easier.
- **Steps:** merge and release. Write a decision record for each architecture choice made along the way. Add lessons to `AGENTS.md` (Principles or Gotchas) and `docs/learning-log.md`. Improve the kit where the workflow did not work.
- **Output:** merged code, an updated `AGENTS.md` and a learning-log entry.

## Quality checks and CI

All checks are defined once, in `scripts/check.sh`, and run in the same way everywhere.

| Check | What it catches | Command |
| --- | --- | --- |
| Format | Inconsistent layout | `uv run ruff format --check` |
| Lint | Likely mistakes: unused imports, undefined names, risky patterns | `uv run ruff check` |
| Type check | Values of the wrong type, before the code runs | `uv run pyright` |
| Tests | Behaviour that is wrong when the code runs | `uv run pytest` |

`uv` installs and runs the tools; it checks nothing itself. Lint and type check read the code without running it; tests run it. Each catches failures the others miss. In a new project with no tests yet, `check.sh` passes with a warning.

| When | What runs | Through |
| --- | --- | --- |
| After every file edit | Lint, auto-fix and format on that file | Edit check |
| When the agent tries to finish | `scripts/check.sh` | Stop check |
| On every push to `main` and every pull request | `scripts/check.sh` on a clean machine | GitHub Actions or Azure Pipelines |
| Before merge | Requires CI to pass | Branch protection or branch policy on `main` |

Run `scripts/check.sh` by hand at any time.

### Data pipelines

- Tests are data tests: schema and type checks on outputs, row counts and reconciliations against the source, and small sample datasets with known correct outputs in `tests/fixtures/`.
- Never test against production data. Fixtures are small, synthetic or anonymised.
- Phase 5 adds a reconciliation of the pipeline's output against the source on a realistic sample.

## File reference

| File | Purpose | Edit per project? |
| --- | --- | --- |
| `AGENTS.md` | Principles, commands, working rules, structure, gotchas | Yes, always |
| `docs/learning-log.md` | Lessons learned | Yes, in Phase 6 |
| `scripts/check.sh` | The four checks | Only when the tools change |
| `scripts/agent-hooks/block-dangerous.sh` | Blocked command patterns | Add patterns as needed |
| `scripts/agent-hooks/lint-on-edit.sh` | Edit check | When adding languages |
| `scripts/agent-hooks/checks-before-stop.sh` | Stop check | Rarely |
| `.gitignore` | Keeps secrets and build files out of git | As needed |
| `CLAUDE.md` | Imports `AGENTS.md` for Claude Code | Only for Claude-only notes |
| `.claude/settings.json` | Permissions and hook registration | When a safe command keeps prompting |
| `.claude/agents/explorer.md`, `.claude/agents/reviewer.md` | Explorer and reviewer subagents for Claude Code | Rarely |
| `.codex/config.toml` | Codex sandbox, approvals and subagent limits | Rarely |
| `.codex/hooks.json` | Registers the three hooks with Codex | No |
| `.codex/rules/default.rules` | Codex command rules | When a command needs blocking or a prompt |
| `.codex/agents/explorer.toml`, `.codex/agents/reviewer.toml` | Explorer and reviewer subagents for Codex | To set the reviewer's model |

## Adding another agent

1. Create `kit/adapters/<agent>/`.
2. Add the file that makes the agent read `AGENTS.md`, if it does not read it natively.
3. Register the three hook scripts with the agent's hook system, if it has one. The scripts read `tool_input.command`, `tool_input.file_path` or an `apply_patch` patch, and `stop_hook_active`; write a short wrapper if the agent sends different fields.
4. Translate the allow and deny lists into the agent's permission or sandbox settings.
5. Define the explorer and reviewer subagents in the agent's own format, copying the instructions from an existing adapter.
6. Install with `--agent <agent>` and run the Phase 0 gate.

## Troubleshooting

| Symptom | Likely cause | Fix |
| --- | --- | --- |
| Hooks never fire | Scripts not executable, or `jq` missing | `chmod +x scripts/*.sh scripts/agent-hooks/*.sh`; install `jq` |
| Every hook fails with "command not found" | `uv` not on the path the agent uses | Install uv for the user running the agent; restart the agent |
| Tests fail with `ModuleNotFoundError` | Project is not a package, so tests cannot import the code | Use `uv init --package` (a `src/` layout), or set `pythonpath = ["."]` under `[tool.pytest.ini_options]` in `pyproject.toml` |
| Codex hooks never fire | Project or hooks not yet trusted | Trust the project, then review and trust the hooks with `/hooks` |
| Codex commands fail with network errors | Network is off in the sandbox | Run `uv sync` yourself before the session |
| The agent stops with failing checks | The stop check's loop guard allowed the stop after one retry | Read the failures; fix in a new session, or turn the gap into a ticket |
| CI fails on `uv sync --locked` | `uv.lock` is out of date | Run `uv lock` and commit the lock file |

## Checklist

**Every job**

- [ ] Job sized: small, medium or large
- [ ] Working on a feature branch, never `main`

**Phases 1 to 3 (fresh session each)**

- [ ] `brainstorm` summary approved: problem, scope, out of scope
- [ ] `to-spec` saved to `docs/spec/`; spec approved and signed off
- [ ] `to-tickets` saved to `tickets/`; tickets approved

**Phase 4 (per slice, fresh session)**

- [ ] `implement` run with the ticket; proposed tests and seams approved
- [ ] Built with `tdd`; stop check passed; acceptance criteria ticked
- [ ] One commit; ticket moved to `tickets/done/`

**Phase 5**

- [ ] Branch pushed, pull request open, CI passing
- [ ] Reviewer subagent run; blockers turned into new tickets and fixed
- [ ] Each user story tested by hand

**Phase 6**

- [ ] Merged and released
- [ ] Decision records written
- [ ] Lessons added to `AGENTS.md` and `docs/learning-log.md`

## Evolving the workflow

Change the workflow only after using it, and one thing at a time, so the effect of each change is clear. Record each change in the log below.

### Deferred until there is a reason

| Idea | Revisit when |
| --- | --- |
| Superpowers in place of Matt Pocock's skills | One spec is finished end to end; trial it on the next project and compare |
| Pre-commit hooks | Code is being written by hand as well as by the agent |
| Notification hook | Waiting for the agent's questions becomes a bottleneck |
| Packaging the installer as a Python tool run with `uvx` | Several people install the kit regularly |

### Change log

| Date | Change | Why |
| --- | --- | --- |
| 16 Dec 2026 | `implement` skill added in `skills/`, adapted to `tickets/` and the harness; `AGENTS.md` points to it for building tickets | Phase 4 gets one entry point like the other phases; the per-ticket procedure lives in one file |
| 9 Dec 2026 | `docs/prd/` renamed `docs/spec/`, `issues/` renamed `tickets/`; PRD and issue renamed spec and ticket throughout | Clearer names; tickets are local files, not tracker issues |
| 9 Dec 2026 | Workflow skills added in `skills/`: `brainstorm`, `to-spec`, `to-tickets` adapted to the kit's folders, `tdd` and `handoff` unchanged | Skills write where the kit expects, with sources and sign-offs |
| 8 Dec 2026 | Codex adapter: sandbox and approvals, command rules, hook registration, explorer and reviewer subagents. Edit check reads Codex patches | First project on Codex |
| 8 Dec 2026 | `AGENTS.md` template gains an Approved documents section | Projects with design documents need Codex to find them |
| 8 Dec 2026 | Explorer and reviewer defined in every adapter, with full instructions in each; `docs/agents/` removed | Each agent expects subagents in its own location and format |
| 8 Dec 2026 | Unattended (AFK) work removed: `afk-once.sh`, HITL/AFK slice tags and all references | Every slice is run and watched by the developer; simpler |
| 13 Nov 2026 | Kit repository with `install.sh`, `scripts/check.sh` and CI examples for GitHub and Azure DevOps | Install locally, push to any git host |
| 13 Nov 2026 | Neutral wording; core and adapter split | Shareable with colleagues; usable with agents other than Claude Code |
| 13 Nov 2026 | Version 1 | First defined workflow |

## Sources

- [Matt Pocock: My 7 phases of AI development](https://www.aihero.dev/my-7-phases-of-ai-development)
- [Matt Pocock's skills](https://github.com/mattpocock/skills)
- [GitHub Spec Kit](https://github.com/github/spec-kit)
- [Superpowers](https://github.com/obra/superpowers)
- [Codex hooks](https://developers.openai.com/codex/hooks), [rules](https://developers.openai.com/codex/rules) and [subagents](https://developers.openai.com/codex/subagents)

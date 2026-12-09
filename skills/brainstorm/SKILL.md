---
name: brainstorm
description: Interview the developer to agree a feature's problem, scope and decisions before the spec is written. Answers from the approved documents first, with citations. Use at the start of every medium or large feature.
---

Interview the developer until you reach a shared understanding of the feature. Map this as a **design tree**: every decision branches into the decisions that hang off it.

## Sources first

Before each round, look for answers yourself. Read `AGENTS.md`, the documents listed under its Approved documents section, the decision records in `docs/decisions/` and the code. When the reading is wide, use the explorer subagent and work from its summary.

- A question the sources answer is not asked. State the answer and cite its source: file and section (for example `docs/solution-architecture.md, section 4.2`).
- A question the sources answer only in part is asked, with the part they answer cited.
- Two sources that disagree are raised as a question. Name both.
- Finding _facts_ is your job, never the developer's. The _decisions_ are the developer's: put each to them and wait.

## Rounds

Work the tree in **rounds**. The **frontier** is every decision whose prerequisites are already settled: the questions you can ask _now_ without guessing at answers you haven't heard yet. Ask the whole frontier in one round: number each question and give your recommended answer. Then wait for the developer's answers before the next round.

Format a round like so:

```
**Answered from the documents**
- <decision>: <answer> (<file>, <section>)

**Q1 - <question title>**: <question body, might be multiple paragraphs, including multiple choices>

Recommended: <your recommended answer>

---

**Q2 - <question title>**: <question body>

Recommended: <your recommended answer>
```

Word each question so "yes" accepts your recommended answer.

Each round the developer answers reshapes the tree: settled decisions push the frontier outward and unblock questions that depended on them. Recompute the frontier and ask the next round. A question whose answer depends on another question still open in this round belongs to a _later_ round, not this one.

## Finishing

The session is done when the frontier is empty: every branch of the design tree visited, nothing left silently assumed. Then present a summary for approval:

- **Problem:** one or two sentences.
- **Scope:** what the feature includes.
- **Out of scope:** what it does not.
- **Decisions:** each with its source, or "decided by the developer".
- **Assumptions:** listed separately, each one a candidate question.

Do not act on it until the developer confirms you have reached a shared understanding. Once they do, tell them the next step is `$to-spec`, run in this same session so it can use this conversation.

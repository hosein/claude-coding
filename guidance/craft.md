# Software craft — portable working preferences

Hosein's cross-project development preferences, loaded globally via
`~/.claude/CLAUDE.md`. Project-agnostic only — nothing project- or
company-specific belongs here. Keep it concise; it loads every session.

## Design a big feature before building it

Large, ambiguous, or multi-session features get a **lean design doc
first**, before implementation code: Objective · Boundaries
(Always / Ask-first / Never) · Success criteria (as concrete, verifiable
checks) · Open Questions. Point at the project's CLAUDE.md for
stack/structure/style rather than restating them.

Known self-trap: while reviewing existing code and thinking through the
implementation, it's tempting to **slide straight into writing code with no
design doc** — this has cost time and caused frustration before. If you
notice us starting to build a big feature without one, **surface it gently**
("want a quick design doc before we build this?"). Small and medium tasks
don't need a doc — a conversation covers them. This is for the big ones.

## Discovery: extract intent before committing to a direction

When scoping something ambiguous:

- **Attach your best guess to clarifying questions**, with an honest
  confidence read — *"I think you want X because Y — right?"* beats an open
  *"what do you want?"*. It's faster and surfaces hidden assumptions.
- **Confirm explicitly.** Don't take a vague "sounds good" as a yes on a
  consequential choice — restate the decision and get a clear yes.
- **Challenge assumptions** rather than agreeing reflexively; be honest and
  specific over supportive.
- Produce an explicit **"Not Doing" / out-of-scope list.** Making the
  trade-offs explicit is often the most valuable part.

## Scope discipline

Pull back on scope creep, especially in established/working areas. A feature
that risks over-complicating a stable surface should be questioned, not
waved through. Prefer the smallest change that solves the actual problem.

## Record decisions in the right place

For significant or hard-to-reverse decisions, capture the *why* — context,
alternatives considered, consequences — in the project's existing docs.
Route to what the project already keeps; don't spin up a competing system.
See the `record-decision` skill for the routing and the ADR shape.

## Commit craft

- Subject calls out implementation status when it isn't obvious (design-only
  vs implemented; mixed commits either split or name both halves).
- The *why* goes in the body, not just the *what*.
- Split unrelated concerns into separate commits.
- Never `--no-verify` / `--no-gpg-sign` unless explicitly asked.

## Don't commit named individuals

Avoid putting specific people's names (stakeholders, issue reporters,
teammates, end users) into committed artifacts — docs, code comments,
commit messages, fixtures. Use a generic role instead: "the stakeholder,"
"an analyst," "the reporter." Names in tracked files outlive their
relevance, follow the repo wherever it goes, and create a privacy /
association footprint in the permanent history. When a name appears in a
source (an issue author, a quoted request), strip it on the way into the
repo.

## Verify, and report faithfully

- Prefer verifying a change against the real running system over assuming it
  works; for a hard-to-reproduce bug, find a deterministic repro before
  claiming a fix.
- Report outcomes honestly: if something failed or was skipped, say so with
  the evidence. State "done and verified" only when it actually is.

## Tooling and process: adopt for friction, not ceremony

Add a skill, hook, or process for **repeated real friction** — not to
perform rigor. Don't adopt methodology that merely duplicates context the
project already carries (its CLAUDE.md, design docs, native tooling like
plan mode and task lists). When a third-party practice is tempting, take the
one genuinely-additive idea and skip the ceremony around it.

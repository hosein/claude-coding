---
name: record-decision
description: Record the *why* behind a significant decision in the right
  place. Use when making an architectural choice, deferring or rejecting an
  approach, resolving a design-vs-implementation divergence, or capturing a
  constraint future engineers/agents will need. Routes the record to the
  project's existing documentation rather than improvising a new system.
---

# Record a decision

Document decisions, not just code. The code shows *what* was built; the
record explains *why it was built this way* and *what alternatives were
rejected* — the context future engineers and agents need and cannot
recover from the diff.

This skill is two things: a consistent **template** for a decision record,
and a **routing rule** so each decision lands in the project's existing
documentation instead of a competing parallel system.

## When to use

- Making an architectural choice (a new module or boundary, a dependency,
  a data model, an auth strategy).
- Deferring or rejecting an approach, especially after research.
- Resolving a design-vs-implementation divergence.
- Landing a cross-cutting convention future work must not violate.

**When NOT to use:** routine changes, bug fixes whose rationale is evident
from the commit, throwaway experiments. Don't manufacture a record where
the commit message already carries the why.

## Step 1 — route it to the project's existing docs

The most important step, and the one most often skipped. First **look at
what the project already keeps** — a CLAUDE.md, a `docs/` directory, design
docs, a decisions/ADR folder, a roadmap, an audit log, a memory tree.
Route the record into the matching one.

**Do not introduce a new parallel system** (e.g. a fresh `docs/decisions/`
tree) when the project already records decisions somewhere else. Competing
systems drift, and the same decision ends up half-recorded in two places.

Typical homes — use whatever the project actually has:

| Decision shape | Lands in |
|---|---|
| Substantial standalone decision / feasibility / deferral | a decision doc in the project's docs (ADR shape, Step 2) |
| Design says X, code does Y (a divergence) | the project's audit / divergence log if it keeps one, else a decision doc |
| Durable cross-cutting rule that won't churn | the project's CLAUDE.md / rules file |
| Forward / backlog decision | the project's roadmap / backlog |
| A fix that must never regress | the project's "known issues / do-not-reintroduce" notes |
| Tactical / in-flight / session continuity | the project's memory or working notes |

A decision can touch two layers (a rule in CLAUDE.md *and* a doc that
explains the reasoning) — but each fact lives in exactly one home, with the
others pointing at it. When unsure, the durable rule goes in CLAUDE.md and
the reasoning trail goes in the doc it links to.

## Step 2 — the decision-record shape (ADR)

When the routing says "a standalone decision doc," use these sections. The
genuine upgrade over freeform notes is **Alternatives Considered** and
**Consequences** — the parts freeform writing tends to skip, and the parts
that pay off most six months later.

```markdown
# <Decision title>

## Status
Accepted | Deferred | Superseded by <doc> | Resolved <date>

## Date
YYYY-MM-DD

## Context
The constraints and forces — the problem, the requirements, what's true
about this project that bears on the choice (stack, data realities,
deployment, team).

## Decision
What we're doing, stated plainly.

## Alternatives considered
Each rejected option with its pros, cons, and the actual reason it lost.
This is what stops the decision being re-litigated later.

## Consequences
What this commits us to — new dependencies, follow-on work, things that
get harder, and what to revisit under what trigger.
```

## Step 3 — supersede, don't delete

Decisions change; the record of why one was once right stays valuable.

- Don't delete an old decision doc or audit entry. Mark it
  `Superseded by <X>` / `Resolved <date>` and write the new record next
  to it.
- Keep the original reasoning visible beneath the new status banner.

## Inline: comment the *why*, never the *what*

```js
// BAD — restates the code
// increment the counter
n += 1

// GOOD — captures intent the code can't show
// Sliding-window rate limit: reset at the window boundary, not on a
// fixed schedule, so a burst at the window edge can't double-count.
```

- Point inline gotchas at the durable doc (`See docs/…` / `See CLAUDE.md`)
  instead of re-explaining the same thing in every file.
- No commented-out code — version control has the history.
- Dated, tracked TODOs are fine; orphaned undated TODOs are not.

## Common rationalizations

| Rationalization | Reality |
|---|---|
| "The commit message covers it" | Commits explain a change; they're not findable when someone later asks "why is it built this way." Durable decisions need a durable home. |
| "It's obvious why" | Obvious to you, today. The alternatives you already rejected in your head are invisible to the next person — write them down. |
| "We'll record it once it settles" | The record *is* the test of whether it's settled — writing "alternatives considered" surfaces the option you hadn't fully ruled out. |
| "Two places is fine" | Recording the same decision twice means they drift. One home; the others link to it. |

## Red flags

- An architectural choice with no written rationale anywhere.
- A decision being re-debated because last time's reasoning was never
  recorded.
- A new decisions/ADR tree spun up alongside a project that already records
  decisions elsewhere (this skill exists to prevent that).
- A resolved/superseded record deleted instead of marked.
- A cross-cutting rule that lives only in one engineer's head or one commit.

## Verification

- [ ] The record landed in exactly one artifact, per the project's existing
      conventions — no competing new system.
- [ ] If standalone: it has Context, Decision, **Alternatives considered**,
      and **Consequences** — not just "what we did."
- [ ] Superseded/resolved predecessors are marked, not deleted.
- [ ] Durable cross-cutting rules are reflected in the project's CLAUDE.md.
- [ ] Inline gotchas point at the durable doc rather than re-explaining.

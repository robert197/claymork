---
name: brainstorm
description: Explore an idea or feature with the user before any code or plan exists. Captures intent, constraints, and trade-offs into docs/brainstorms/. Use before /ce:plan when scope is unclear.
user-invokable: true
argument-hint: "<feature description or question>"
---

# Brainstorm

Goal: turn a vague idea into a written brief sharp enough to feed `/ce:plan`. No code written.

## Step 1: Restate

Read `$ARGUMENTS`. Restate the idea in one sentence. Confirm with user.

## Step 2: Probe

Ask 3–6 questions, one at a time. Cover:
- Who is the user? What problem does this solve for them?
- What's the smallest version that ships value?
- What MUST be true (constraints)? What's explicitly OUT of scope?
- What does success look like? Measurable?
- What existing patterns in CLAUDE.md / docs/solutions/ apply?
- What could break this? (race conditions, data loss, payment failures, etc.)

## Step 3: Map options

For non-trivial choices, list 2–3 approaches with trade-offs:

| Option | Pros | Cons | Recommendation |
|--------|------|------|----------------|
| ...    | ...  | ...  | ...            |

## Step 4: Write the brief

Save to `docs/brainstorms/<NNN>-<slug>.md`:

```markdown
# Brainstorm: <Title>

**Date**: <YYYY-MM-DD>
**Related issue**: #<N> (or "none yet")

## Problem
<One paragraph. Who hurts, why now.>

## Proposal
<What we'll build. Smallest version.>

## In scope
- ...

## Out of scope
- ...

## Open questions
- [ ] ...

## Decisions
- <Decision> — <reason>

## Next step
Run `/ce:plan` against this brief.
```

## Step 5: Hand off

Tell user the brief path and suggest:
```
/ce:plan docs/brainstorms/<NNN>-<slug>.md
```

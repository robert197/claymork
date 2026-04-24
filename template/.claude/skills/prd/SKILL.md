---
name: prd
description: Interactive PRD authoring. Walks the user through problem, users, scope, stack, features, constraints, success metrics. Output goes to docs/PRD.md and is the source for /roadmap-from-prd.
user-invokable: true
argument-hint: "[optional: short product description to seed the conversation]"
---

# Write the Product Requirements Document

Goal: produce `docs/PRD.md` — the single source of truth that `/roadmap-from-prd` reads to generate GitHub issues and the pinned roadmap.

## Step 0: Check for existing PRD

```bash
ls docs/PRD.md 2>/dev/null
```

If it exists, ask: "PRD already exists. Edit / replace / cancel?"

## Step 1: Seed

If `$ARGUMENTS` provided, restate the idea in one sentence and confirm.
Otherwise, ask: "One sentence — what are we building?"

## Step 2: Probe

Ask the questions below **one section at a time**. After each user answer, summarize back and confirm before moving on. Don't dump the full questionnaire at once.

### A. Problem & users
1. What problem does this solve? Who hurts today?
2. Who is the primary user persona? Secondary?
3. What does success look like for them?

### B. Scope
4. What's the smallest version that ships value (MVP)?
5. What's explicitly OUT of v1?
6. What features are v2 / later?

### C. Stack & constraints
7. Backend: Django default — confirm or override?
8. Database: Postgres default — confirm or override?
9. Frontend: Templates + Alpine + Tailwind default — confirm or override?
10. Deployment target? (Railway, Fly, Heroku, self-hosted, …)
11. External services / integrations? (Stripe, Sendgrid, S3, …)
12. Auth model? (Django Admin only, magic link, OAuth, B2B SSO, …)
13. Hard constraints? (compliance, latency, cost ceiling, locale, …)

### D. Data model sketch
14. List the 3–8 core entities and their relationships in one paragraph.
15. Any sensitive fields (encrypted)? Any flexible JSON schemas?

### E. Success & risks
16. Top 3 success metrics (quantitative if possible).
17. Top 3 risks / things that could break this.
18. What's the launch deadline / time budget?

### F. Design (optional but useful)
19. Aesthetic reference (URL or 3 adjectives).
20. Palette / typography preferences.
21. Mobile-first? Locale of UI copy?

## Step 3: Write the PRD

Save to `docs/PRD.md` using this exact structure:

```markdown
# {{PROJECT_NAME}} — PRD

**Version**: 1.0
**Date**: <YYYY-MM-DD>
**Owner**: <name / email>

## 1. Problem
<2–4 sentences. Who hurts, why now, why this is worth building.>

## 2. Users
- **Primary**: <persona>
- **Secondary**: <persona>

## 3. Goals
- <measurable goal 1>
- <measurable goal 2>
- <measurable goal 3>

## 4. Non-goals (descoped from v1)
- <thing we are NOT building>
- <thing we are NOT building>

## 5. Stack
| Layer | Choice |
|-------|--------|
| Backend | Django 5.x / Python 3.12 |
| DB | Postgres 16 |
| Frontend | Templates + Alpine + Tailwind |
| Deploy | <target> |
| Auth | <model> |
| Integrations | <list> |

## 6. Data model (sketch)
<one paragraph naming the core entities and how they relate>

Entities:
- **<Entity>** — <fields, key behavior>
- **<Entity>** — <fields, key behavior>

## 7. Features

### MVP (v1)
1. **<Feature>** — <one-line description>
2. **<Feature>** — <one-line description>
3. ...

### v2 / later
1. **<Feature>** — <description>
2. ...

## 8. Constraints
- <compliance / legal>
- <performance / cost>
- <locale / accessibility>

## 9. Success metrics
- <metric> = <target>
- <metric> = <target>

## 10. Risks & mitigations
| Risk | Mitigation |
|------|------------|
| <risk> | <mitigation> |

## 11. Design notes
- Aesthetic: <reference / adjectives>
- Palette: <tokens>
- Typography: <fonts>
- Mobile-first: <yes/no>
- UI copy locale: <en / de / …>

## 12. Open questions
- [ ] <question>
- [ ] <question>

## 13. Timeline
- Target launch: <date / "no deadline">
- Phases: <Phase 0 → Phase 1 → Phase 2>
```

Fill every section from the user's answers. Mark unknowns explicitly with `TBD` rather than inventing.

## Step 4: Confirm & next step

Print:
```
PRD saved to docs/PRD.md (<N> sections, <M> MVP features).
Next: /roadmap-from-prd  → turns this into GitHub issues + pinned roadmap.
Review the PRD first; edit freely before generating issues.
```

Optionally commit:
```bash
git add docs/PRD.md
git commit -m "docs: add PRD v1.0"
```

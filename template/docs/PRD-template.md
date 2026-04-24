# {{PROJECT_NAME}} — PRD

> Run `/prd` to generate this interactively. This file is a fallback / reference template if you'd rather write it yourself.

**Version**: 1.0
**Date**: YYYY-MM-DD
**Owner**: <name / email>

## 1. Problem
<2–4 sentences. Who hurts today, why now, why it's worth building.>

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

### v2 / later
1. **<Feature>** — <description>

## 8. Constraints
- <compliance / legal>
- <performance / cost>
- <locale / accessibility>

## 9. Success metrics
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

## 13. Timeline
- Target launch: <date / "no deadline">
- Phases: Phase 0 (bootstrap) → Phase 1 (domain) → Phase 2 (MVP) → Phase 3 (ship)

---

After this PRD is in shape, run `/roadmap-from-prd` to generate GitHub issues + the pinned roadmap.

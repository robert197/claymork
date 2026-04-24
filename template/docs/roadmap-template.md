# {{PROJECT_NAME}} Roadmap

> Pin this issue. Other issues link back here. The autopilot loop reads this list.
>
> Format: `- [ ] #N Title ← #dep1, #dep2`
> When `#N` is closed, tick the box. Loop picks next item with all deps closed.

## Phase 0 — Bootstrap

- [ ] #2 Dockerfile + docker-compose.yml
- [ ] #3 Django project skeleton (`config/`, settings, urls) ← #2
- [ ] #4 Postgres service in compose ← #2
- [ ] #5 pytest + factory_boy setup ← #3
- [ ] #6 ruff + djlint + pre-commit ← #3
- [ ] #7 Base template + Tailwind theme ← #3
- [ ] #8 CI: lint + test on PR ← #5, #6

## Phase 1 — Core domain

- [ ] #9 Primary app `{{DJANGO_APP}}` scaffolded ← #3
- [ ] #10 Core models + admin + factories ← #9, #5
- [ ] #11 Public landing page ← #7, #10
- [ ] #12 Seed fixture + `make seed` ← #10

## Phase 2 — Features

- [ ] #20 ...
- [ ] #21 ...

## Phase 3 — Ship

- [ ] #90 Production Dockerfile + Procfile
- [ ] #91 Deploy + smoke test
- [ ] #92 README final pass

---

**Conventions**

- Each ticked item ↔ a closed PR ↔ a closed issue.
- Dependencies declared inline with `← #N`.
- The autopilot exits when this list is fully ticked AND no other open issues exist.

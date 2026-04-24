# {{PROJECT_NAME}}

> Bootstrapped with [claymork](https://github.com/robert197/claymork) — a Claude-oriented Django framework.

## Project Overview

**{{PROJECT_NAME}}** is a Django application built with the **so einfach wie möglich** philosophy: Django Admin for everything that can be, no SPA framework, no background worker cluster, no premature abstractions.

- **Repo**: https://github.com/{{REPO}}
- **Roadmap**: https://github.com/{{REPO}}/issues/{{ROADMAP_ISSUE}} (pinned)
- **Primary app**: `{{DJANGO_APP}}`

## Tech Stack

| Layer           | Technology                                |
|-----------------|-------------------------------------------|
| Backend         | Django 5.x (Python 3.12)                  |
| Frontend        | Django Templates + Alpine.js + HTMX       |
| Styling         | Tailwind CSS                              |
| Database        | PostgreSQL 16                             |
| Deployment      | Docker → your platform of choice          |
| Web server      | Gunicorn + Whitenoise                     |
| Admin UI        | Django Admin + django-unfold              |
| Tests           | pytest + factory_boy                      |

> Edit this table to match your stack. Anything you remove here, also strip from `requirements/` and `Makefile`.

## Everything Runs in Docker

Docker is the only host prerequisite. `Makefile` is the developer CLI.

```bash
make up                  # Start all services
make down                # Stop
make migrate             # Run migrations
make makemigrations      # Create migrations
make test                # pytest
make lint                # ruff + djlint
make shell               # Django shell
make dbshell             # PostgreSQL shell
make createsuperuser     # Create admin
make seed                # Load fixtures
make logs                # Tail service logs
make manage CMD="..."    # Any manage.py command
make e2e                 # Playwright E2E
make validate            # lint + test + check
```

## Project Structure (target)

```
{{PROJECT_SLUG}}/
├── CLAUDE.md            # This file — single source of truth for conventions
├── README.md
├── Dockerfile
├── docker-compose.yml
├── Makefile             # Developer CLI
├── pyproject.toml
├── requirements/
├── config/              # Django project settings
│   ├── settings/
│   ├── urls.py
│   └── wsgi.py
├── {{DJANGO_APP}}/      # Primary app
│   ├── models.py
│   ├── admin.py
│   ├── views.py
│   ├── urls.py
│   └── tests/
├── templates/
├── theme/               # django-tailwind
├── static/
├── media/
├── docs/
│   ├── plans/           # /ce:plan output
│   ├── solutions/       # /ce:compound output
│   └── brainstorms/     # /ce:brainstorm output
├── .ralph/              # Autopilot loop config + logs
├── .claude/             # Skills + permissions
└── tests/
```

## Conventions

- **Tests**: Use factories — never hardcode test data. Tests hit real Postgres (no DB mocks). Mock external SDKs.
- **Commits**: Conventional (`feat(scope):`, `fix(scope):`, `docs:`, `test:`, `chore:`).
- **Branches**: `feat/<issue_number>-<slug>`.
- **PRs**: Always close with `Closes #N`. Always pass `make lint && make test && make manage CMD="check"` before merge.
- **Code language**: English for code, comments, commit messages, issues. User-facing copy in your project's locale.

## Compound Engineering

Every issue goes through:

```
/ce:plan  →  /ce:work  →  /ce:review --serial  →  /ce:compound  →  ship
```

No shortcuts. Plans live in `docs/plans/`. Learnings live in `docs/solutions/<category>/`.

## How to Build

See `.ralph/PROMPT.md` for the autopilot loop contract.
Run `./autopilot.sh --verbose` from repo root to start the automated build.

## Design System

> Define your design tokens here once. Skills (`/design-page` etc.) read from this section.

### Palette
| Token         | Hex     | Role               |
|---------------|---------|--------------------|
| `bg-primary`  | #FFFFFF | Body background    |
| `text-primary`| #0A0A0A | Primary text       |
| `text-accent` | #2563EB | CTAs, links        |

### Typography
- **Display**: Inter
- **Body**: Inter
- **Mono**: JetBrains Mono

### Principles
- Mobile-first. Design for 375px, scale up.
- Use design tokens — never hardcode hex.
- Sharp edges, generous whitespace, fast.

## Descoped from v1

> List explicitly what you are NOT building. Future-you will thank you.

- (add items here)

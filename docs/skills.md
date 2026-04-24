# Bundled Skills

claymork ships these skills under `.claude/skills/` in every stamped project. All are **user-invokable** (`/skill-name` from inside Claude Code).

## Bootstrap skills (run once per project)

| Skill | Purpose |
|-------|---------|
| `/prd`               | Interactive PRD authoring. Walks you through problem, users, scope, stack, features, constraints, success metrics. Outputs `docs/PRD.md`. |
| `/roadmap-from-prd`  | Reads `docs/PRD.md`, decomposes into Phase 0–3 GitHub issues with `← #dep` references, creates them via `gh`, builds + pins the roadmap issue, rewires the placeholder roadmap number into `.ralphrc`, `autopilot.sh`, `.ralph/PROMPT.md`, and the workflow skills. Has `--dry-run`. |

## Workflow skills

| Skill | Purpose |
|-------|---------|
| `/next-issue` | Read pinned roadmap, pick first unblocked `- [ ]`, create `feat/N-slug` branch. |
| `/done-issue` | Validate, commit, push, PR, merge, tick roadmap, return to main. |
| `/status`     | Branch + git log + open issues + roadmap progress %. |
| `/validate`   | `make lint && make test && make manage CMD="check"`. |

## Pre-plan skills

| Skill | Purpose |
|-------|---------|
| `/brainstorm`  | Capture intent + constraints into `docs/brainstorms/` before `/ce:plan`. |
| `/estimation`  | RICE + Fibonacci sizing. Flags > 8 points as "split first". |

## Scaffolding skills (Django)

| Skill | Purpose |
|-------|---------|
| `/new-django-app` | Scaffold an app: `apps.py`, `models.py`, `admin.py`, `urls.py`, tests, INSTALLED_APPS reg. |
| `/new-model`      | Model + admin + migration + factory + 5 tests minimum. |
| `/new-view`       | View + URL + template + 5 tests minimum. Types: `public`, `dashboard`, `api`. |

## Adding your own

Skills are markdown files with frontmatter. Minimal example:

```markdown
---
name: deploy-staging
description: Push current main to the staging environment.
user-invokable: true
argument-hint: "[optional: --no-migrate]"
---

# Deploy to staging

```bash
git push staging main
ssh staging "cd /app && ./deploy.sh"
```

Verify health:
```bash
curl -fsS https://staging.example.com/healthz
```
```

Save as `.claude/skills/deploy-staging/SKILL.md`. Restart Claude Code. Invoke with `/deploy-staging`.

## Conventions

- One skill = one folder under `.claude/skills/<name>/`.
- One markdown file: `SKILL.md`.
- Frontmatter: `name`, `description`, `user-invokable: true`, `argument-hint` (optional).
- Body: numbered steps, real bash blocks, exact commands. No "you should consider…" — the loop can't act on hedges.
- Reference vars from CLAUDE.md (`{{REPO}}`, `{{ROADMAP_ISSUE}}`) — these are stamped at `claymork init`.

## Updating bundled skills

When claymork ships new versions:

```bash
cd my-project
claymork upgrade        # re-copies .claude/skills/ + .ralph/PROMPT.md + .ralph/AGENT.md
git diff                # review what changed
```

Your local edits get overwritten. Commit before upgrading.

## See also

- [Anthropic skills docs](https://docs.claude.com/en/docs/claude-code/skills)
- The full [`compound-engineering`](https://github.com/every-inc/compound-engineering) plugin for `/ce:*` skills.

# Customizing

claymork is a stamp, not a runtime. After `claymork init`, every file is yours to edit.

## Change the stack

Default: Django + Postgres + Tailwind + pytest + Docker.

To swap:

| Want | Edit |
|------|------|
| FastAPI instead of Django | `CLAUDE.md` (stack table), `Makefile` (replace `python manage.py` with `uvicorn`/`alembic`), drop `/new-django-app` `/new-model` `/new-view` skills |
| SQLite instead of Postgres | `docker-compose.yml` (drop the db service), `Makefile` (`make dbshell` → `sqlite3 db.sqlite3`) |
| Vite + React instead of Tailwind+HTMX | `CLAUDE.md` (front-end section), add `make dev` for the Vite server, add `theme/` removal |
| Poetry instead of pip-tools | `pyproject.toml`, `Dockerfile` |

The autopilot loop doesn't care — it only needs `make lint`, `make test`, `make manage CMD=check` to succeed.

## Change the merge strategy

In `.ralph/PROMPT.md` Step 8:

```bash
gh pr merge --merge      # → --squash or --rebase
```

And in `.claude/skills/done-issue/SKILL.md`, same change.

## Add a hook

Want a slack ping when a PR merges? Edit `.claude/skills/done-issue/SKILL.md` Step 5:

```bash
gh pr merge --merge -R {{REPO}}
curl -X POST -H 'Content-Type: application/json' \
  --data "{\"text\": \"Shipped #${issue_num}\"}" "$SLACK_WEBHOOK"
```

Add `SLACK_WEBHOOK` to `.env`.

## Add Claude Code hooks (event-driven)

For things that must run **automatically** (not when Claude decides), use `settings.json` hooks:

```json
{
  "hooks": {
    "Stop": [{
      "matcher": "*",
      "hooks": [{ "type": "command", "command": "make validate" }]
    }]
  }
}
```

Hooks are executed by the Claude Code harness, not by Claude. Use them for invariants you can't trust the model to remember.

## Swap a skill

Drop your replacement at `.claude/skills/<name>/SKILL.md`. Claude picks it up next session.

## Remove a skill

Delete the folder. The `compound-engineering` `/ce:*` skills come from the plugin, not from claymork — they remain available regardless.

## Change the roadmap location

The framework assumes one pinned issue. If you prefer a Linear / Notion / file-based roadmap, edit:

- `.ralph/PROMPT.md` Step 3 — replace `gh issue view {{ROADMAP_ISSUE}}` with your reader.
- `.claude/skills/next-issue/SKILL.md` — same.
- `.claude/skills/status/SKILL.md` — same.
- `autopilot.sh` — replace the `gh issue list` count with your equivalent termination check.

The loop terminates when your termination check returns 0.

## Multiple environments / projects from one host

claymork itself lives once at `~/.claymork`. Stamp as many projects as you want — each gets its own `.ralph/`, `.claude/`, `autopilot.sh`. Run autopilots in parallel from different working directories.

## Version pinning

Each stamped project's CLAUDE.md notes the claymork version that bootstrapped it. After `claymork upgrade`, bump that line.

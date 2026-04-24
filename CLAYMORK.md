# claymork — architecture

> Why claymork exists, what it is, and what it deliberately is not.

## Origin

Two real Django projects (`baky`, `misscrowd`) converged on the same scaffolding:

1. A pinned **roadmap issue** with checkbox items and `← #dep` dependencies.
2. An **autopilot.sh** loop that runs Claude Code as a fresh process per issue.
3. A **Compound Engineering** pipeline: `/ce:plan → /ce:work → /ce:review → /ce:compound → ship`.
4. A small set of project-specific Claude **skills** (`/next-issue`, `/done-issue`, `/status`, `/validate`).
5. A **Docker-only** dev loop driven by `Makefile`.
6. A **CLAUDE.md** that is the single source of truth: stack, conventions, design tokens, descoped list.

claymork extracts the reusable 80% and parameterizes the project-specific 20%.

## What claymork is

A **stamping tool** + a **template tree** + a small set of **docs**.

- `bin/claymork` — bash CLI. `init` copies `template/` into a new dir and substitutes `{{VARS}}`.
- `template/` — every file you'd otherwise hand-write. Placeholders: `{{PROJECT_NAME}}`, `{{PROJECT_SLUG}}`, `{{REPO}}`, `{{ROADMAP_ISSUE}}`, `{{DJANGO_APP}}`.
- `docs/` — explanations, not code.

After `claymork init`, the new project has zero dependency on claymork. The framework is **self-erasing**.

## What claymork is not

- Not a Django package. Nothing to `pip install` in your project.
- Not a runtime. The loop is your `autopilot.sh` + your `claude` binary + `gh`.
- Not opinionated about the host: pick your own deploy target, your own DB, your own CI.
- Not a monorepo of skills. Bundled skills are intentionally few — the leverage comes from the loop, not the skill library.

## The two control loops

### Outer loop — `autopilot.sh`

```
while open_issues > 0:
    spawn fresh `claude -p` process
    feed it .ralph/PROMPT.md
    log to .ralph/logs/iteration-N.log
    sleep 5s
```

Fresh process every iteration → no context drift, no creeping memory bugs. State lives in:
- `git` (branches, commits)
- the **roadmap issue** body (checked vs unchecked items)
- `docs/plans/` (open plans)
- `docs/solutions/` (compounded learnings)

### Inner loop — `.ralph/PROMPT.md`

A 9-step contract Claude must execute every iteration:

1. **Assess + recover** — git status, kill leftover branches whose PR already merged.
2. **Resume** — if on a feature branch with open issue, jump to review.
3. **Pick** — read roadmap, find first unchecked item with all `← #deps` closed.
4. **Plan** — `Skill({ skill: "compound-engineering:ce-plan", args: <issue body> })`.
5. **Work** — `Skill({ skill: "compound-engineering:ce-work", args: <plan path> })`. TDD, tests after every change.
6. **Review** — `Skill({ skill: "compound-engineering:ce-review", args: "--serial" })`. Fix Critical/Important.
7. **Compound** — `Skill({ skill: "compound-engineering:ce-compound", args: <context> })` if learnings worth keeping.
8. **Ship** — push, create PR, merge, tick roadmap checkbox.
9. **Exit** — print `RALPH_STATUS` and stop. The shell loop spawns a fresh process.

Completion sentinel: when 0 open issues remain, the prompt emits `<promise>MVP_COMPLETE</promise>` and the shell loop exits clean.

## Why fresh-process-per-issue

- **Predictable cost.** Each iteration starts with the same input tokens (PROMPT.md + CLAUDE.md + git/gh state). No runaway context.
- **Isolation.** A wedged plan can't poison the next iteration. Recovery is a `git checkout main`.
- **Determinism.** Same prompt + same repo state → same first move. Easy to debug from a log.

## Why a pinned roadmap issue

- **Single source of truth** that lives where the work lives (GitHub, not a doc).
- **Cheap to read** with `gh issue view N`. Cheap to update with `sed`.
- **Reviewable** — humans can see the order and ungate items by closing dependencies.
- **Self-terminating** — empty list = build done.

## Why Compound Engineering, strictly

| Step | Without it |
|------|------------|
| `/ce:plan` | Claude writes 4 lines, declares done, ships a stub. |
| `/ce:work` (TDD) | Tests come last, lie about coverage, regressions land. |
| `/ce:review` | Critical bugs ship to main; reviewer was the author. |
| `/ce:compound` | Same workaround re-discovered three times across three PRs. |

The pipeline forces each weakness to be addressed by a different agent invocation with a different focus. None of the steps are optional.

## File layout (framework)

```
claymork/
├── bin/claymork         CLI: init, upgrade, skills, doctor
├── template/            stamped into projects (placeholders {{VAR}})
├── docs/                this directory: explanations
├── examples/            future: fully-stamped sample projects
├── README.md
├── CLAYMORK.md          (you are here)
└── LICENSE
```

## Versioning

Pre-1.0 — schema of the template + skill names may change. After `claymork upgrade`, diff your repo and reconcile.

## Future

- `claymork init --stack=fastapi` — alternative stack templates.
- `claymork roadmap import <md>` — turn a markdown spec into a pinned roadmap issue with deps.
- `claymork skill add <name>` — install community skills from a registry.
- An `examples/minimal-django` directory with a fully-stamped, runnable demo.

These are not promises. The framework's smallest useful version is the one you can stamp today.

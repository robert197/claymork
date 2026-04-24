# claymork

> A Claude-oriented Django framework. Skills + Ralph loop + Compound Engineering, stamped into a fresh repo in seconds.

**claymork** packages the conventions, skills, and autopilot loop that drive the [misscrowd](https://github.com/robert197/misscrowd) and [baky](https://github.com/robert197/baky) builds, and turns them into something reusable for any new Django project.

The promise:

```bash
claymork init my-project
cd my-project
gh repo create robert197/my-project --source . --private --push
gh issue create --title "Roadmap" --body-file docs/roadmap-template.md
./autopilot.sh --verbose
```

…and Claude builds the project issue-by-issue until the roadmap is empty.

---

## What you get

```
my-project/
├── CLAUDE.md            single source of truth: stack, conventions, design tokens
├── Makefile             docker-first dev CLI (up, migrate, test, lint, validate, …)
├── autopilot.sh         Ralph loop: fresh Claude process per issue
├── .ralphrc             rate limits + tool permissions
├── .ralph/
│   ├── PROMPT.md        loop contract: assess → plan → work → review → compound → ship
│   └── AGENT.md         per-iteration command crib sheet
├── .claude/
│   ├── settings.json    safe Bash allowlist (make, docker compose, git, gh, …)
│   └── skills/
│       ├── next-issue       pick + branch the next unblocked roadmap item
│       ├── done-issue       commit, PR, merge, tick roadmap, return to main
│       ├── status           where does the build stand
│       ├── validate         lint + test + manage check
│       ├── brainstorm       capture intent before /ce:plan
│       ├── estimation       RICE + Fibonacci sizing
│       ├── new-django-app   scaffold a Django app
│       ├── new-model        model + admin + migration + factory + tests
│       └── new-view         view + URL + template + tests
└── docs/
    ├── plans/           /ce:plan output
    ├── solutions/       /ce:compound output (compounded learnings)
    ├── brainstorms/     /brainstorm output
    └── roadmap-template.md
```

## The loop, in one diagram

```
roadmap #N (pinned issue)
        │
        ▼
   autopilot.sh
        │ fresh Claude process every iteration
        ▼
 .ralph/PROMPT.md
   1. assess + recover from crash
   2. resume in-progress branch (if any)
   3. pick next unblocked roadmap item
   4. /ce:plan      → docs/plans/<plan>.md
   5. /ce:work      → TDD execution, tests after every change
   6. /ce:review    → multi-agent review
   7. /ce:compound  → docs/solutions/ if non-obvious learning
   8. ship          → push, PR, merge, tick roadmap
   9. exit          → loop starts a fresh process
        │
        └── repeat until 0 open issues → <promise>MVP_COMPLETE</promise>
```

## Install

```bash
git clone https://github.com/robert197/claymork ~/.claymork
ln -s ~/.claymork/bin/claymork /usr/local/bin/claymork
claymork doctor       # verify gh, docker, claude, git
```

## Usage

```bash
claymork init <slug>     # stamp a new project
claymork upgrade         # re-copy bundled skills + ralph contract into existing project
claymork skills          # list bundled skills
claymork doctor          # check toolchain
```

## Philosophy

- **So einfach wie möglich.** Django Admin for everything that can be. No SPA framework. No background worker cluster. If it works with Django + Alpine.js, ship that.
- **Files are state.** The loop runs as a fresh Claude process every iteration. No memory between runs — git, the roadmap issue, `docs/plans/`, and `docs/solutions/` are the only state.
- **Compound engineering, no shortcuts.** Every issue: plan → work → review → compound → ship. The pipeline is the discipline.
- **Docker-first.** All commands via `make`. The host needs `docker`, `git`, `gh`, `claude` — that's it.
- **Roadmap is law.** One pinned issue with `- [ ]` items + `← #dep` deps. The loop reads it. The loop ticks it. When empty, `<promise>MVP_COMPLETE</promise>`.

## Customize

Everything claymork stamps is plain text. After `claymork init`, edit:

- `CLAUDE.md` — your stack, design tokens, conventions, descoped list
- `.ralph/PROMPT.md` — the loop contract (e.g. add lint targets, change merge strategy)
- `.claude/skills/*/SKILL.md` — tweak per-project workflows
- `Makefile` — your dev CLI

The framework gets out of the way once stamped. There is no runtime dependency on claymork.

## Docs

- [docs/quickstart.md](./docs/quickstart.md)
- [docs/ralph-loop.md](./docs/ralph-loop.md) — how the loop works, circuit breakers, exit signals
- [docs/compound-engineering.md](./docs/compound-engineering.md) — plan / work / review / compound / ship
- [docs/skills.md](./docs/skills.md) — bundled skills + how to write your own
- [docs/customizing.md](./docs/customizing.md) — change stack, swap skills, add hooks

## License

MIT. See [LICENSE](./LICENSE).

## Credits

Distilled from real builds:
- [misscrowd](https://github.com/robert197/misscrowd) — Django crowdfunding site
- [baky](https://github.com/robert197/baky) — Django property inspections

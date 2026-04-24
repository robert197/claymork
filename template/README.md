# {{PROJECT_NAME}}

> Bootstrapped with [claymork](https://github.com/robert197/claymork) v{{CLAYMORK_VERSION}}.

- Repo: https://github.com/{{REPO}}
- Roadmap: [issue #{{ROADMAP_ISSUE}}](https://github.com/{{REPO}}/issues/{{ROADMAP_ISSUE}}) (pinned)
- Conventions & stack: [CLAUDE.md](./CLAUDE.md)

## Autopilot build (recommended)

A Ralph-style autopilot loop picks the next unblocked issue, runs the Compound Engineering flow (`/ce:plan` → `/ce:work` → `/ce:review` → `/ce:compound` → ship), and exits. The loop restarts with a fresh Claude Code process each iteration.

```bash
# one-time
brew install gh
gh auth status            # must be logged in as the repo owner
docker info               # must be running

# start the loop
./autopilot.sh --verbose

# or quiet mode, logs go to .ralph/logs/
./autopilot.sh

# tail the latest log in another terminal
./autopilot.sh --tail
```

Loop stops when `gh issue list` returns 0 open issues (excluding roadmap #{{ROADMAP_ISSUE}}).

## Manual iteration

From inside Claude Code:

```
/next-issue      # pick next unblocked task and branch
/ce:plan         # create TDD plan in docs/plans/
/ce:work <plan>  # execute the plan
/ce:review --serial
/ce:compound "Issue #N: <note>"   # optional, when non-obvious
/done-issue      # commit, PR, merge, tick roadmap, return to main
```

Utility skills: `/validate`, `/status`, `/estimation`, `/brainstorm`,
`/new-django-app`, `/new-model`, `/new-view`.

## Local development

All commands run inside Docker. See [`Makefile`](./Makefile).

```bash
make up
make migrate
make seed
make createsuperuser
make test
make lint
```

## License

(set yours)

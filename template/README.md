# {{PROJECT_NAME}}

> Bootstrapped with [claymork](https://github.com/robert197/claymork) v{{CLAYMORK_VERSION}}.

- Repo: https://github.com/{{REPO}}
- Roadmap: [issue #{{ROADMAP_ISSUE}}](https://github.com/{{REPO}}/issues/{{ROADMAP_ISSUE}}) (pinned)
- Conventions & stack: [CLAUDE.md](./CLAUDE.md)

## Bootstrap (PRD → roadmap → autopilot)

```bash
# one-time
brew install gh
gh auth status            # must be logged in as the repo owner
docker info               # must be running
gh repo create {{REPO}} --source . --private --push
```

Then inside Claude Code:

```
/prd                # interactive PRD authoring → docs/PRD.md
/roadmap-from-prd   # decomposes PRD into GitHub issues + pinned roadmap,
                    # rewires the project files with the real roadmap number
```

Then start the autopilot:

```bash
./autopilot.sh --verbose      # picks next unblocked issue, runs ce:plan→work→review→compound→ship, exits, repeats
./autopilot.sh                # quiet — logs go to .ralph/logs/
./autopilot.sh --tail         # tail the latest log in another terminal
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

Bootstrap skills: `/prd`, `/roadmap-from-prd`.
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

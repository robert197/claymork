# claymork

> Stamp a Claude-driven Django project. Push it. Walk away. Come back to a built MVP.

claymork is a small Bash CLI that stamps a ready-to-run Django project wired for [Claude Code](https://docs.anthropic.com/en/docs/claude-code): bundled skills, a loop contract and an autopilot script that works through your GitHub roadmap one issue at a time.

```bash
claymork init my-project
cd my-project
gh repo create me/my-project --source . --private --push

# inside Claude Code:
/prd                  # interactive PRD authoring → docs/PRD.md
/roadmap-from-prd     # decomposes PRD into GitHub issues + pinned roadmap

# back in shell:
./autopilot.sh --verbose
```

That's it. Each iteration a fresh Claude process reads the roadmap, picks the next unblocked issue, plans → codes → tests → reviews → merges, ticks the box and exits. The loop then spawns the next one and stops when no open issues remain (the roadmap issue itself excluded).

> [!WARNING]
> `autopilot.sh` runs `claude -p --dangerously-skip-permissions`. Claude executes shell commands, pushes and merges **without asking**. Run it in a disposable environment (container/VM), on a repo you are fine with being changed, and keep an eye on API cost.

## Requirements

| Tool | Why |
|---|---|
| `git` | version control, initial commit |
| `gh` (authenticated: `gh auth login`) | issues, roadmap, PRs, merges |
| `docker` (daemon running) | the stamped `Makefile` is docker-first |
| `claude` (Claude Code CLI) | runs the skills and the loop |
| `python3` | formats the stream output of `./autopilot.sh --verbose` |
| [compound-engineering](https://github.com/EveryInc/compound-engineering-plugin) Claude Code plugin | provides `/ce:plan`, `/ce:work`, `/ce:review`, `/ce:compound` used by the loop |

`claymork doctor` checks `git`, `gh`, `docker`, `claude` and your `gh` auth status.

## Install

```bash
git clone https://github.com/robert197/claymork ~/.claymork
ln -s ~/.claymork/bin/claymork /usr/local/bin/claymork   # may need sudo
# or, without sudo:
# mkdir -p ~/.local/bin && ln -s ~/.claymork/bin/claymork ~/.local/bin/claymork

claymork doctor
```

Update later with `git -C ~/.claymork pull`.

## Create a project

```bash
claymork init my-project
```

You'll be prompted for:

- **Project display name** (default: the slug)
- **GitHub repo** `owner/repo`
- **Primary Django app name** (default: slug without dashes)
- **Roadmap issue number**: a placeholder, `/roadmap-from-prd` rewires it to the real number later

The result is `./my-project/` with all placeholders filled, `git init` done and a first commit.

## What gets stamped

```
my-project/
├── CLAUDE.md            stack, conventions, design tokens: your single source of truth
├── Makefile             docker-first dev CLI (up, migrate, test, lint, validate)
├── autopilot.sh         the loop: fresh Claude process per issue
├── .ralphrc             loop configuration
├── .ralph/
│   ├── PROMPT.md        loop contract: assess → plan → work → review → compound → ship
│   └── AGENT.md         agent instructions for each iteration
├── .claude/skills/      11 bundled skills (see below)
└── docs/                PRD-template.md, roadmap-template.md, plans/, solutions/, brainstorms/
```

## Bundled skills

Run from inside Claude Code with `/skill-name`.

| Skill | What it does |
|---|---|
| `/prd`               | Interactive PRD authoring → `docs/PRD.md`. |
| `/roadmap-from-prd`  | Decompose PRD into GitHub issues + pinned roadmap, rewire project files. Supports `--dry-run`. |
| `/next-issue`        | Pick next unblocked roadmap item, branch it. |
| `/done-issue`        | Validate, PR, merge, tick roadmap, return to main. |
| `/status`            | Where the build stands. |
| `/validate`          | `make lint && make test && make manage CMD=check`. |
| `/brainstorm`        | Capture intent before `/ce:plan`. |
| `/estimation`        | RICE + Fibonacci sizing. |
| `/new-django-app`    | Scaffold a Django app. |
| `/new-model`         | Model + admin + migration + factory + tests. |
| `/new-view`          | View + URL + template + tests. |

Plus the compound-engineering plugin's `/ce:plan`, `/ce:work`, `/ce:review`, `/ce:compound`. `claymork skills` lists the bundled skills with their descriptions.

## How the loop works

```
roadmap (pinned issue with - [ ] items + ← #deps)
        ↓
   autopilot.sh ── fresh `claude` process every iteration
        ↓
 .ralph/PROMPT.md
   1. assess + recover from any crash
   2. resume in-progress branch
   3. pick next unblocked roadmap item
   4. /ce:plan      → docs/plans/
   5. /ce:work      → TDD, tests after every change
   6. /ce:review    → multi-agent
   7. /ce:compound  → docs/solutions/ if non-obvious
   8. ship          → push, PR, merge, tick roadmap
   9. exit          → loop spawns fresh process
        ↓
   0 open issues (excl. roadmap) → <promise>MVP_COMPLETE</promise>
```

Fresh process per iteration = bounded context, predictable cost, clean recovery.
State lives in git, the roadmap issue and `docs/`, not in Claude's memory.

### Running and watching

```bash
./autopilot.sh            # quiet: logs to .ralph/logs/, progress dots in the terminal
./autopilot.sh --verbose  # stream Claude's actions and messages to the terminal
./autopilot.sh --tail     # in a second terminal: follow the latest iteration log
```

Stop with `Ctrl+C`. Inside Claude Code, `/status` shows where the build stands.

### Driving it by hand

The autopilot runs the same flow you can run yourself:

```
/next-issue
/ce:plan
/ce:work docs/plans/<plan>.md
/ce:review --serial
/done-issue
```

## Customize

Everything stamped is plain text. Edit `CLAUDE.md` for stack & tokens, `.ralph/PROMPT.md` for the loop contract, any `.claude/skills/*/SKILL.md` for per-project workflows. The framework gets out of the way once stamped: your project has zero runtime dependency on claymork.

## CLI

```bash
claymork init <slug>     stamp a new project (interactive prompts)
claymork upgrade         re-copy bundled skills + .ralph/PROMPT.md + .ralph/AGENT.md into an existing project
claymork skills          list bundled skills
claymork doctor          check toolchain and gh auth
claymork --version
```

> [!NOTE]
> `claymork upgrade` overwrites the bundled skills and `.ralph/` contract files with fresh template copies, so `{{PLACEHOLDERS}}` reappear and local edits to those files are replaced. `CLAUDE.md` is kept. Review with `git diff` and re-apply your values before committing.

## Docs

- [Quickstart](./docs/quickstart.md): step by step from install to running loop
- [Ralph loop](./docs/ralph-loop.md): mechanics, fresh-process rationale, circuit breakers
- [Compound engineering](./docs/compound-engineering.md): the 5-step pipeline
- [Skills](./docs/skills.md): bundled + writing your own
- [Customizing](./docs/customizing.md): change stack, swap skills, add hooks
- [Architecture](./CLAYMORK.md): deeper why

## Credits

Distilled from real Django builds, among them [baky](https://github.com/robert197/baky) (property inspections) and a crowdfunding platform.

## License

[MIT](./LICENSE)

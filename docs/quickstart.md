# Quickstart

Stamp a new project, push it to GitHub, kick off the autopilot.

## 0. Prereqs

```bash
brew install gh docker
gh auth status                # logged in
docker info                   # daemon running
which claude                  # Claude Code installed
```

`claymork doctor` runs all four checks.

## 1. Install claymork

```bash
git clone https://github.com/robert197/claymork ~/.claymork
ln -s ~/.claymork/bin/claymork /usr/local/bin/claymork
claymork --version
```

## 2. Stamp a new project

```bash
claymork init my-project
```

You'll be prompted for:
- **Project display name** — e.g. `My Project`
- **GitHub repo** — `owner/repo`
- **Primary Django app** — defaults to slug
- **Roadmap issue number** — placeholder, update after step 4

Result: `./my-project/` with everything pre-filled, git-initialized, and a first commit.

## 3. Push to GitHub

```bash
cd my-project
gh repo create <owner/repo> --source . --private --push
```

## 4. Author the PRD + generate the roadmap

Open the project in Claude Code:

```bash
claude
```

Then run two skills:

```
/prd
```

Interactive — Claude asks one section at a time (problem, users, scope, stack, features, constraints, success metrics). Output: `docs/PRD.md`.

Edit the PRD until you're happy, then:

```
/roadmap-from-prd
```

This:
1. Reads `docs/PRD.md`.
2. Decomposes it into Phase 0 (bootstrap) → Phase 1 (domain) → Phase 2 (MVP) → Phase 3 (ship) issues with `← #dep` cross-refs.
3. Previews the full list. You confirm with `y`.
4. Creates each issue via `gh issue create`.
5. Builds the roadmap body, creates + pins it.
6. Rewires the real roadmap issue number into `.ralphrc`, `autopilot.sh`, `.ralph/PROMPT.md`, and the workflow skills.
7. Commits the rewire.

Pass `--dry-run` to preview without creating anything:

```
/roadmap-from-prd --dry-run
```

## 5. Kick off the loop

```bash
./autopilot.sh --verbose
```

Loop iterates until `gh issue list --state open` returns 0 (excluding the roadmap).

## 6. Watch progress

In another terminal:

```bash
./autopilot.sh --tail
```

Or inside Claude Code:

```
/status
```

## 7. Iterate manually

```
/next-issue
/ce:plan
/ce:work docs/plans/<plan>.md
/ce:review --serial
/done-issue
```

That's the same flow the autopilot runs — just driven by you.

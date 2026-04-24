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

## 4. Create the roadmap issue

```bash
gh issue create \
  --title "Roadmap" \
  --body-file docs/roadmap-template.md
# note the issue number returned, e.g. #1
gh issue pin <N>
```

Re-substitute the real roadmap number into a few files:

```bash
grep -rl '{{ROADMAP_ISSUE}}' .   # should be empty after init; if not, edit:
sed -i '' 's/ROADMAP_ISSUE=1/ROADMAP_ISSUE=<N>/' .ralphrc autopilot.sh
```

(Or just answer the real number when `claymork init` prompted.)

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

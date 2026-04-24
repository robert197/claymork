---
name: done-issue
description: Ship the current feature branch — commit, create PR, merge, close issue, tick the roadmap, return to main.
user-invokable: true
argument-hint: "[optional: issue number; inferred from branch if omitted]"
---

# Ship the Current Issue

## Step 1: Infer context

```bash
branch=$(git branch --show-current)
issue_num=$(echo "$branch" | grep -oE '[0-9]+' | head -1)
# Or use $ARGUMENTS if provided
```

Confirm `$branch` is not `main`.

## Step 2: Validate

```bash
make lint
make test
make manage CMD="check"
```

All three must pass. Fix and re-run if not.

## Step 3: Commit any remaining changes

```bash
git add -A
if [ -n "$(git status --porcelain)" ]; then
  git commit -m "feat(<scope>): <what changed>"
fi
```

## Step 4: Push + PR

```bash
git push -u origin "$branch"
gh pr create -R {{REPO}} \
  --title "feat(<scope>): <short>" \
  --body "Closes #$issue_num

## Summary
...

## Validation
- [x] make lint
- [x] make test
- [x] make manage CMD=\"check\""
```

## Step 5: Merge

```bash
gh pr merge --merge -R {{REPO}}
```

GitHub closes the referenced issue automatically via `Closes #N`.

## Step 6: Tick the roadmap

```bash
gh issue view {{ROADMAP_ISSUE}} -R {{REPO}} --json body -q .body > /tmp/roadmap.md
sed -i '' "s/- \[ \] #${issue_num} /- [x] #${issue_num} /" /tmp/roadmap.md
gh issue edit {{ROADMAP_ISSUE}} -R {{REPO}} --body-file /tmp/roadmap.md
```

## Step 7: Return to main

```bash
git checkout main
git pull origin main
git branch -D "$branch" 2>/dev/null || true
```

Report: `Shipped #$issue_num. Remaining: $(gh issue list -R {{REPO}} --state open --json number -q '[.[] | select(.number != {{ROADMAP_ISSUE}})] | length')`

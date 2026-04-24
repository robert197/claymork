---
name: next-issue
description: Pick the next issue to work on from the {{PROJECT_SLUG}} roadmap. Reads pinned roadmap #{{ROADMAP_ISSUE}}, finds the first unblocked task, sets up the feature branch.
user-invokable: true
argument-hint: "[optional: specific issue number to work on]"
---

# Pick and Start the Next Issue

## Step 1: Check current state

```bash
git status
git branch --show-current
```

If there's uncommitted work on a feature branch, warn the user and ask whether to continue or stash/commit first.

## Step 2: Read the roadmap

```bash
gh issue view {{ROADMAP_ISSUE}} -R {{REPO}}
```

If `$ARGUMENTS` contains an issue number, use that directly. Otherwise:

1. Find all unchecked items (`- [ ]`)
2. For each, check if dependencies (after `←`) are closed:
   ```bash
   gh issue view <dep> -R {{REPO}} --json state -q .state
   ```
3. The first unchecked item with ALL dependencies closed is the next task

## Step 3: Read the issue

```bash
gh issue view <issue_number> -R {{REPO}}
```

Understand requirements and acceptance criteria.

## Step 4: Set up the branch

```bash
git checkout main
git pull origin main
git checkout -b feat/<issue_number>-<short-description>
```

Descriptive branch name, lowercase, hyphens, max 50 chars.

## Step 5: Present the plan

Tell the user:
1. Which issue you're starting and why (deps satisfied)
2. Brief summary of what needs to be built
3. Suggest: "Should I run `/ce:plan`, or start coding directly?"

For complex issues (data models, multi-step flows, integrations) → recommend `/ce:plan`.
For simple issues (config, fixtures, single-file changes) → start directly.

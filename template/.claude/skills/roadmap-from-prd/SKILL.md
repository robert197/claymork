---
name: roadmap-from-prd
description: Read docs/PRD.md, decompose into phased GitHub issues with dependencies, create them via gh, build + pin the roadmap issue, wire the real roadmap number into project files. Run once after /prd.
user-invokable: true
argument-hint: "[optional: --dry-run to preview without creating issues]"
---

# Generate GitHub Issues + Roadmap from PRD

This is a **destructive, network-touching** skill. It creates real GitHub issues. Always preview before committing.

## Step 0: Preconditions

```bash
[ -f docs/PRD.md ] || { echo "no docs/PRD.md — run /prd first"; exit 1; }
gh auth status >/dev/null 2>&1 || { echo "gh not authenticated"; exit 1; }
gh repo view {{REPO}} >/dev/null 2>&1 || { echo "repo {{REPO}} not reachable"; exit 1; }

existing=$(gh issue list -R {{REPO}} --state open --limit 1 --json number -q 'length')
if [ "$existing" != "0" ]; then
  echo "WARNING: open issues already exist on {{REPO}}. Continue? (y/N)"
  # ask user before proceeding
fi
```

If `$ARGUMENTS` contains `--dry-run`, do everything except `gh issue create` / `gh issue edit`. Just print what would happen.

## Step 1: Read & decompose

Read `docs/PRD.md` end-to-end. Build the issue list using these decomposition rules:

### Phase 0 — Bootstrap (always)
Standard scaffolding. Create these even if PRD doesn't mention them:
- `chore: Dockerfile + docker-compose.yml`
- `chore: Django project skeleton (config/, settings split, urls)` ← Dockerfile
- `chore: Postgres service in compose` ← Dockerfile
- `chore: pytest + factory_boy + coverage setup` ← Django skeleton
- `chore: ruff + djlint + pre-commit` ← Django skeleton
- `chore: base template + Tailwind theme` ← Django skeleton
- `chore: CI on PR (lint + test)` ← pytest, ruff

(Adapt if PRD overrides stack — e.g. drop Tailwind row if PRD says Bulma.)

### Phase 1 — Core domain
For EACH entity in PRD §6:
- one issue: `feat({entity}): model + admin + factory + tests` ← pytest setup
- one issue per non-trivial relationship or constraint

Plus:
- `feat(seed): initial fixture + make seed` ← all model issues

### Phase 2 — MVP features
For EACH item in PRD §7 MVP:
- one issue per user-facing flow (form, view, integration)
- split if implementation crosses 3+ files OR introduces an external service
- annotate dependencies on Phase 1 entities

### Phase 3 — Ship
- `chore: production Dockerfile + Procfile / deploy config`
- `chore: deploy to <target> + smoke test` ← all MVP features
- `docs: README final pass + screenshots` ← deploy

### Sizing
For each candidate issue, estimate effort (1, 2, 3, 5, 8 points). If 13+ → split before creating.

## Step 2: Preview

Print the full issue list:

```
PHASE 0 — Bootstrap
  [3pt] chore: Dockerfile + docker-compose.yml
  [2pt] chore: Django project skeleton ← (depends on previous)
  ...

PHASE 1 — Core domain  (entities: Campaign, RewardTier, Pledge)
  [5pt] feat(campaign): model + admin + factory + tests ← #5 pytest setup
  ...

PHASE 2 — MVP
  [8pt] feat(pledge): Stripe Checkout flow ← #N RewardTier model
  ...

PHASE 3 — Ship
  ...

Total: <N> issues, <X> story points
Confirm? (y/N)
```

Wait for explicit `y` from user. On `--dry-run` or anything other than `y`, exit.

## Step 3: Create issues

For each issue in dependency order:

```bash
body=$(cat <<EOF
## Context
<extracted from PRD §relevant section>

## Acceptance criteria
- [ ] <criterion>
- [ ] <criterion>

## Out of scope
- <thing>

## Dependencies
- <none / #N references will be filled after creation>

## Notes
- Effort: <N> points
- Phase: <0|1|2|3>

---
Generated from docs/PRD.md by /roadmap-from-prd.
EOF
)

num=$(gh issue create -R {{REPO}} \
  --title "<title>" \
  --label "phase-<n>" \
  --body "$body" \
  --json number -q .number)

echo "Created #$num: <title>"
# remember $num for downstream dep references
```

After all issues created, edit each issue to fill in `← #N` dependency refs in its body using `gh issue edit`.

## Step 4: Build & create the roadmap issue

```bash
roadmap_body=$(cat <<EOF
# {{PROJECT_NAME}} Roadmap

> Source: docs/PRD.md
> Generated: <date> by /roadmap-from-prd
>
> Format: \`- [ ] #N Title ← #dep1, #dep2\`
> Tick each box when its issue closes. Autopilot reads this.

## Phase 0 — Bootstrap
- [ ] #<n> chore: Dockerfile + docker-compose.yml
- [ ] #<n> chore: Django project skeleton ← #<dep>
...

## Phase 1 — Core domain
- [ ] #<n> feat(<entity>): model + admin + factory + tests ← #<dep>
...

## Phase 2 — MVP
- [ ] #<n> feat(<feature>) ← #<dep>
...

## Phase 3 — Ship
- [ ] #<n> chore: production Dockerfile + Procfile
- [ ] #<n> chore: deploy + smoke test ← <all MVP>
- [ ] #<n> docs: README final pass

---

**Conventions**

- Each ticked item ↔ closed PR ↔ closed issue.
- Autopilot exits when all boxes ticked AND no other open issues exist.
- Edit this body manually to re-prioritize. Autopilot picks first unblocked \`- [ ]\`.
EOF
)

roadmap_num=$(gh issue create -R {{REPO}} \
  --title "Roadmap" \
  --label "roadmap" \
  --body "$roadmap_body" \
  --json number -q .number)

gh issue pin $roadmap_num -R {{REPO}}
echo "Roadmap pinned at #$roadmap_num"
```

## Step 5: Wire the real roadmap number into the project

The placeholder `{{ROADMAP_ISSUE}}` was set at `claymork init` time (probably `1` or a guess). Replace it with `$roadmap_num` everywhere it appears literally as a number — but only in the files where the autopilot reads it:

```bash
old=<the number currently in .ralphrc, e.g. 1>
new=$roadmap_num

for f in .ralphrc autopilot.sh .ralph/PROMPT.md .ralph/AGENT.md \
         .claude/skills/next-issue/SKILL.md \
         .claude/skills/done-issue/SKILL.md \
         .claude/skills/status/SKILL.md \
         CLAUDE.md README.md; do
  [ -f "$f" ] || continue
  # Be conservative — only swap occurrences clearly tagged as roadmap refs
  sed -i '' "s/issues\\/${old}/issues\\/${new}/g" "$f"
  sed -i '' "s/issue #${old}\\b/issue #${new}/g" "$f"
  sed -i '' "s/ROADMAP_ISSUE=${old}/ROADMAP_ISSUE=${new}/" "$f"
  sed -i '' "s/ROADMAP=${old}/ROADMAP=${new}/" "$f"
  sed -i '' "s/select(.number != ${old})/select(.number != ${new})/g" "$f"
  sed -i '' "s/gh issue view ${old}/gh issue view ${new}/g" "$f"
  sed -i '' "s/gh issue edit ${old}/gh issue edit ${new}/g" "$f"
done

git add -A
git commit -m "chore: wire real roadmap issue #${new}"
```

## Step 6: Report

```
PRD decomposed into <N> issues across 4 phases.
Roadmap pinned: https://github.com/{{REPO}}/issues/$roadmap_num
Project files rewired: $roadmap_num replaces the bootstrap placeholder.

Next:
  ./autopilot.sh --verbose
```

## Notes & guardrails

- Do NOT create issues if `--dry-run`.
- Do NOT recreate issues if any open issue already exists with a `phase-` label — the user re-running this skill probably wants to ADD, not duplicate. Ask first.
- The issue bodies must include a clear `## Acceptance criteria` checklist — `/ce:plan` reads this.
- Story-point estimates go in issue body, not labels (labels are reserved for `phase-N` and `roadmap`).

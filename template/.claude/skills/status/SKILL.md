---
name: status
description: Show where the {{PROJECT_SLUG}} build stands — roadmap progress, open issues, current branch, last commits.
user-invokable: true
---

# {{PROJECT_SLUG}} Status

```bash
echo "=== Branch ==="
git branch --show-current
git status --short

echo ""
echo "=== Recent commits ==="
git log --oneline -10

echo ""
echo "=== Open issues (excluding roadmap #{{ROADMAP_ISSUE}}) ==="
gh issue list -R {{REPO}} --state open --limit 100 --json number,title,labels \
  -q '.[] | select(.number != {{ROADMAP_ISSUE}}) | "#\(.number) [\(.labels | map(.name) | join(","))] \(.title)"'

echo ""
echo "=== Roadmap progress ==="
gh issue view {{ROADMAP_ISSUE}} -R {{REPO}} --json body -q .body | \
  awk '/^- \[/ {total++; if (/\[x\]/) done++} END {printf "  %d / %d tasks shipped (%.0f%%)\n", done, total, 100*done/total}'
```

Report counts + next 3 unblocked tasks.

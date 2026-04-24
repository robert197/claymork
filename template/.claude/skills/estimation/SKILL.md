---
name: estimation
description: Story-point estimation using RICE adapted for solo / small-team Django builds. Use when sizing issues or prioritizing the roadmap.
user-invokable: true
argument-hint: "[issue_number or feature description]"
---

# Estimation Framework

Use **RICE** scoring. Output: a single point estimate (1, 2, 3, 5, 8, 13) and a priority bucket.

## Inputs

For `$ARGUMENTS` (issue number or description):
1. Read the issue: `gh issue view <N> -R {{REPO}}`
2. Skim CLAUDE.md for relevant conventions
3. Skim `docs/solutions/` for related learnings

## Score

| Dimension | Scale | Question |
|-----------|-------|----------|
| **Reach** | 1–10 | How many users / how often does this fire? |
| **Impact** | 0.25, 0.5, 1, 2, 3 | How much does it move the metric? |
| **Confidence** | 0.5, 0.8, 1.0 | How sure are we about R and I? |
| **Effort** | 0.5, 1, 2, 3, 5, 8 | Person-days to ship (incl. tests + review) |

`RICE = (Reach × Impact × Confidence) / Effort`

## Story points (Fibonacci)

Map effort → points:

| Effort (days) | Points | Description |
|---------------|--------|-------------|
| < 0.5         | 1      | Trivial: config tweak, copy edit |
| 0.5–1         | 2      | Small: one model, one view |
| 1–2           | 3      | Medium: feature touching 2–3 files + tests |
| 2–3           | 5      | Big: multi-step flow, integration |
| 3–5           | 8      | Large: new app, schema migration, payment integration |
| > 5           | 13     | **Split**. Too big for one issue. |

## Priority buckets

| RICE score | Bucket | Meaning |
|------------|--------|---------|
| > 4        | P0     | Ship next |
| 1–4        | P1     | Ship this sprint |
| 0.3–1      | P2     | Backlog |
| < 0.3      | P3     | Park / consider closing |

## Output

```
Issue #<N>: <title>
  Reach: <n> · Impact: <n> · Confidence: <n> · Effort: <n>d
  RICE: <score>  →  P<n>
  Story points: <n>
  Recommendation: <ship next | split | park>
```

If points = 13 → STOP and split into smaller issues. Suggest 2–3 child issues.

# Compound Engineering

Five steps. Every issue. No shortcuts.

```
/ce:plan  →  /ce:work  →  /ce:review  →  /ce:compound  →  ship
```

These are skills provided by the [`compound-engineering`](https://github.com/every-inc/compound-engineering) plugin. claymork's PROMPT.md teaches the autopilot to invoke them in order.

## /ce:plan

**Input**: an issue body (or a brainstorm doc).
**Output**: `docs/plans/<NNN>-<slug>.md` containing bite-sized TDD tasks.

Each task in the plan has:
- exact file paths to touch
- the failing test to write first
- the implementation to make it pass
- the verification command (`make test ARGS="-k …"`, `make lint`)

If the plan is more than ~15 tasks long, split the issue.

## /ce:work

**Input**: a plan path.
**Output**: code commits per task + a green test suite.

Iterates the plan task-by-task. For each:
1. Write the failing test from the plan.
2. Run it — confirm it fails for the right reason.
3. Implement the change.
4. Run the test — confirm green.
5. Commit (`feat(scope): <task>`).
6. Run `make lint` and the full `make test`.

No skipping tests. No commenting out broken tests to "ship faster".

## /ce:review

**Input**: the diff against `main`.
**Output**: review comments tagged Critical / Important / Minor.

Runs in `--serial` mode — multiple reviewer agents (security, performance, simplicity, etc.) one after another. Critical → fix immediately. Important → fix before PR. Minor → note in PR description.

Why this matters: the author of the code can't review the code. The review must be a second invocation with a different prompt focus.

## /ce:compound

**Input**: a free-form note about what was non-obvious.
**Output**: `docs/solutions/<category>/<slug>.md`.

Trigger when ANY of these happened:
- A non-obvious bug was found and fixed.
- A pattern was discovered that future features should follow.
- Configuration or setup needed trial-and-error.
- A library limitation needed a workaround.
- A test approach is worth reusing.

The next iteration's `/ce:plan` reads `docs/solutions/` first. That's how the project gets smarter without anyone retraining a model.

## Ship

Mechanical, scripted in PROMPT.md Step 8:

```bash
git push -u origin <branch>
gh pr create --title "..." --body "Closes #N · Validation: lint test check ..."
gh pr merge --merge
git checkout main && git pull
git branch -D <branch>
# tick the roadmap checkbox via gh issue edit
```

GitHub closes the linked issue automatically via `Closes #N`.

## What if I skip a step?

| Skip | Failure mode |
|------|--------------|
| `/ce:plan` | Drift mid-feature, no TDD tasks, scope creep, abandoned half-implementations. |
| `/ce:work` (TDD) | Tests-after, regressions land, coverage lies. |
| `/ce:review` | Author-reviewed code; security holes and dead branches survive. |
| `/ce:compound` | Same workaround re-discovered next sprint. |

The pipeline is the discipline. Each step compensates for a known failure mode of LLM-driven coding.

## Related skills (claymork-bundled)

- `/brainstorm` — pre-`/ce:plan` when intent is unclear; produces a brief in `docs/brainstorms/`.
- `/estimation` — RICE + Fibonacci sizing; flags issues > 8 points as "split first".
- `/next-issue` — picks the next unblocked roadmap item, sets up the branch.
- `/done-issue` — runs the Ship step manually.
- `/validate` — runs `make lint && make test && make manage CMD=check`.
- `/status` — current branch + open issues + roadmap progress.

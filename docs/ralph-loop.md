# The Ralph Loop

> Named after the [Ralph Wiggum](https://en.wikipedia.org/wiki/Ralph_Wiggum) school of programming: keep doing the same simple thing, in a loop, until done.

## Mechanics

`autopilot.sh` is a `while true` shell loop. Each iteration:

1. **Count open issues** (excluding the pinned roadmap).
2. If 0 → exit clean.
3. Otherwise, spawn a fresh `claude -p --dangerously-skip-permissions <prompt>` process, where `<prompt>` is the contents of `.ralph/PROMPT.md`.
4. Wait for the process to exit. Capture stdout to `.ralph/logs/iteration-N-TIMESTAMP.log`.
5. Re-count open issues. If decreased → log "shipped N issue(s)".
6. Sleep 5s. Loop.

That's it. No daemon, no orchestrator, no queue. A bash script.

## Why a fresh process per iteration

| Concern | Without fresh process | With fresh process |
|---------|----------------------|-------------------|
| Context bloat | Grows per iteration, eventually OOM | Bounded — `PROMPT.md` + `CLAUDE.md` + git state |
| Cost | Unpredictable | Predictable: same input tokens each iteration |
| Recovery | Wedged conversation kills the build | One bad iteration → next one starts clean |
| Determinism | First move depends on session history | First move depends only on repo state |

## State lives in files

Claude has no memory across iterations. State on disk:

| File / source | What it tells the next iteration |
|---------------|----------------------------------|
| `git branch` | Are we mid-feature? On `main`? |
| `git status` | Was there a crash mid-commit? |
| `gh issue view <ROADMAP>` | What's been shipped (`[x]`) and what's next (`[ ]`) |
| `gh issue list --state open` | What unfinished work exists |
| `docs/plans/*.md` | Open plans that may still be in flight |
| `docs/solutions/**/*.md` | Compounded learnings to consult |

The PROMPT.md teaches Claude how to read these and decide.

## Recovery from a crashed iteration

PROMPT.md Step 1 explicitly handles three failure modes:

1. **Crash on `main` with dirty tree** → `git checkout -- . && git clean -fd`. Leftover edits get discarded.
2. **On a feature branch whose PR already merged** → `git checkout main && git pull && git branch -D <branch>`.
3. **On a feature branch whose issue is CLOSED** → same cleanup.

After recovery, the loop continues from a clean main.

## Circuit breakers (configurable)

`.ralphrc` exposes thresholds in case Claude gets stuck in a degenerate cycle:

```
CB_NO_PROGRESS_THRESHOLD=5         # 5 iterations without closing an issue → cool down
CB_SAME_ERROR_THRESHOLD=5          # 5 iterations hitting the same error → cool down
CB_OUTPUT_DECLINE_THRESHOLD=70     # output shrinking 70% suggests Claude is giving up
CB_PERMISSION_DENIAL_THRESHOLD=2   # 2 permission denials → stop, ask human
CB_COOLDOWN_MINUTES=15
CB_AUTO_RESET=true
```

These are advisory only — the bundled `autopilot.sh` doesn't read them yet. Wire them up if/when you build a smarter runner.

## Exit signals

Claude must NEVER use the words `complete`, `done`, `finished`, `ready`, or `all requirements met` in its final output unless it really shipped everything. Why: those words are pattern-matched by some loop runners as "stop". Safe alternatives: `shipped`, `remaining`, `picking up next`.

The single canonical "build is over" sentinel:

```
<promise>MVP_COMPLETE</promise>
```

## Verbosity modes

```bash
./autopilot.sh             # quiet: print "." while Claude runs, summary after
./autopilot.sh --verbose   # stream parsed JSON: tool calls + assistant text live
./autopilot.sh --tail      # tail the latest log file
```

`--verbose` uses `claude -p --output-format stream-json` and a small Python parser inline. Logs always land in `.ralph/logs/`.

## Scaling out

Two parallel autopilot processes on the same repo will fight over branches. If you want concurrency:

- one autopilot per worktree (`git worktree add ../my-project-w2 main`)
- separate `.ralph/logs/` per worktree
- the roadmap is still the single contended resource — pick disjoint phases per worktree

Generally not worth it. One autopilot is fast enough for a solo project.

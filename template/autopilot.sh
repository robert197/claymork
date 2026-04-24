#!/bin/bash
# {{PROJECT_SLUG}} Autopilot — Loop until no open issues remain on {{REPO}}.
# Each iteration: fresh Claude process → build one issue → exit → repeat.
#
# Usage:
#   ./autopilot.sh              # Normal (logs to file, summary to terminal)
#   ./autopilot.sh --verbose    # Verbose (full Claude output streams to terminal)
#   ./autopilot.sh --tail       # Tail the latest log
#
# Stop: Ctrl+C

set -e

REPO="{{REPO}}"
ROADMAP={{ROADMAP_ISSUE}}
PROMPT_FILE=".ralph/PROMPT.md"
LOG_DIR=".ralph/logs"
mkdir -p "$LOG_DIR"

VERBOSE=false
TAIL_MODE=false
for arg in "$@"; do
    case $arg in
        --verbose|-v) VERBOSE=true ;;
        --tail|-t) TAIL_MODE=true ;;
    esac
done

if [ "$TAIL_MODE" = true ]; then
    latest=$(ls -t "$LOG_DIR"/iteration-*.log 2>/dev/null | head -1)
    if [ -z "$latest" ]; then
        echo "No logs yet. Start autopilot first, then run: ./autopilot.sh --tail"
        exit 1
    fi
    echo "Tailing: $latest (Ctrl+C to stop)"
    tail -f "$latest"
    exit 0
fi

GREEN='\033[0;32m'; YELLOW='\033[1;33m'; RED='\033[0;31m'
BLUE='\033[0;34m'; CYAN='\033[0;36m'; DIM='\033[2m'; NC='\033[0m'

iteration=0
started_at=$(date '+%Y-%m-%d %H:%M:%S')
issues_shipped=0

while true; do
    iteration=$((iteration + 1))
    timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    log_file="$LOG_DIR/iteration-${iteration}-$(date '+%Y%m%d-%H%M%S').log"

    remaining=$(gh issue list -R "$REPO" --state open --json number -q "[.[] | select(.number != $ROADMAP)] | length" 2>/dev/null || echo "?")

    if [ "$remaining" = "0" ]; then
        echo ""
        echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
        echo -e "${GREEN}  SHIPPED — All issues closed!${NC}"
        echo -e "${GREEN}  Total iterations: ${iteration}${NC}"
        echo -e "${GREEN}  Issues shipped:   ${issues_shipped}${NC}"
        echo -e "${GREEN}  Started:  ${started_at}${NC}"
        echo -e "${GREEN}  Finished: $(date '+%Y-%m-%d %H:%M:%S')${NC}"
        echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
        exit 0
    fi

    open_issues=$(gh issue list -R "$REPO" --state open --json number,title -q ".[] | select(.number != $ROADMAP) | \"  #\(.number) \(.title)\"" 2>/dev/null || echo "  (could not fetch)")

    echo ""
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${BLUE}  Iteration #${iteration} — ${timestamp}${NC}"
    echo -e "${BLUE}  Open issues: ${remaining}${NC}"
    echo -e "${DIM}${open_issues}${NC}"
    echo -e "${BLUE}  Log: ${log_file}${NC}"
    if [ "$VERBOSE" = true ]; then
        echo -e "${CYAN}  Mode: VERBOSE${NC}"
    else
        echo -e "${DIM}  Mode: quiet (--verbose or --tail to see output)${NC}"
    fi
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

    before_count=$remaining
    prompt=$(cat "$PROMPT_FILE")
    iter_start=$(date +%s)

    if [ "$VERBOSE" = true ]; then
        claude -p --dangerously-skip-permissions \
            --output-format stream-json \
            "$prompt" \
            2>"$log_file.stderr" | tee "$log_file.raw" | \
            python3 -c "
import sys, json
for line in sys.stdin:
    line = line.strip()
    if not line: continue
    try:
        obj = json.loads(line)
        if obj.get('type') == 'tool_use':
            name = obj.get('tool', {}).get('name', obj.get('name', ''))
            inp = obj.get('tool', {}).get('input', obj.get('input', ''))
            if name == 'Bash':
                cmd = inp.get('command', '') if isinstance(inp, dict) else ''
                print(f'\033[2m  ⚡ {name}: {cmd[:120]}\033[0m', flush=True)
            elif name in ('Read', 'Write', 'Edit', 'Glob', 'Grep'):
                path = inp.get('file_path', inp.get('pattern', '')) if isinstance(inp, dict) else ''
                print(f'\033[2m  ⚡ {name}: {path[:120]}\033[0m', flush=True)
            else:
                print(f'\033[2m  ⚡ {name}\033[0m', flush=True)
        elif obj.get('type') == 'assistant' and 'message' in obj:
            text = ''
            for block in obj['message'].get('content', []):
                if isinstance(block, dict) and block.get('type') == 'text':
                    text += block.get('text', '')
                elif isinstance(block, str):
                    text += block
            if text.strip():
                print(text.strip(), flush=True)
        elif obj.get('type') == 'result':
            t = obj.get('result', '')
            if t: print(t[:500], flush=True)
    except (json.JSONDecodeError, KeyError, TypeError):
        pass
" || true
        python3 -c "
import json
for line in open('$log_file.raw'):
    try:
        o = json.loads(line.strip())
        if o.get('type') == 'assistant':
            for b in o.get('message',{}).get('content',[]):
                if isinstance(b,dict) and b.get('type')=='text': print(b['text'])
        elif o.get('type') == 'result':
            print(o.get('result',''))
    except: pass
" > "$log_file" 2>/dev/null || cp "$log_file.raw" "$log_file"
    else
        claude -p --dangerously-skip-permissions "$prompt" \
            > "$log_file" 2>&1 &
        claude_pid=$!
        while kill -0 $claude_pid 2>/dev/null; do
            printf "."
            sleep 10
        done
        wait $claude_pid 2>/dev/null || true
        echo ""
    fi

    iter_end=$(date +%s)
    duration=$(( iter_end - iter_start ))
    minutes=$(( duration / 60 )); seconds=$(( duration % 60 ))

    after_count=$(gh issue list -R "$REPO" --state open --json number -q "[.[] | select(.number != $ROADMAP)] | length" 2>/dev/null || echo "?")

    if [ "$after_count" != "?" ] && [ "$before_count" != "?" ] && [ "$after_count" -lt "$before_count" ]; then
        shipped=$(( before_count - after_count ))
        issues_shipped=$(( issues_shipped + shipped ))
        echo -e "${GREEN}  ✓ Shipped ${shipped} issue(s) in ${minutes}m ${seconds}s (${issues_shipped} total)${NC}"
    else
        tail_output=$(tail -5 "$log_file" 2>/dev/null | head -3)
        echo -e "${YELLOW}  ○ No issues shipped this iteration (${minutes}m ${seconds}s)${NC}"
        echo -e "${DIM}  Last: ${tail_output}${NC}"
    fi

    echo -e "${DIM}  Next iteration in 5s...${NC}"
    sleep 5
done

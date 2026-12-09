#!/usr/bin/env bash
# Stop: if Swift files changed this turn, run scripts/check and refuse to stop until it passes.
# Exit 2 = keep working; stderr (≤25 lines of failures) becomes Claude's next instruction.
# After 3 consecutive blocks it lets Claude stop and tells the user, to avoid loops.
set -uo pipefail
state="$CLAUDE_PROJECT_DIR/.claude/.state"
[[ -f "$state/dirty" ]] || exit 0

cd "$CLAUDE_PROJECT_DIR"
if result="$(scripts/check 2>&1)"; then
    rm -f "$state/dirty" "$state/blocks"
    exit 0
fi

blocks=$(( $(cat "$state/blocks" 2>/dev/null || echo 0) + 1 ))
echo "$blocks" > "$state/blocks"
if (( blocks > 3 )); then
    rm -f "$state/blocks"
    jq -n --arg msg "Stop gate: scripts/check still fails after 3 attempts. Review before continuing." \
        '{systemMessage: $msg}'
    exit 0
fi

{
    echo "scripts/check failed (attempt $blocks of 3). Fix these before finishing:"
    echo "$result"
} >&2
exit 2

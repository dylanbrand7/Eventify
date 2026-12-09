#!/usr/bin/env bash
# PostToolUse (Edit|Write|MultiEdit): format the edited Swift file and mark the turn "dirty"
# so the Stop gate knows to run scripts/check. Silent on success to save tokens.
set -uo pipefail
path="$(jq -r '.tool_input.file_path // empty')"
[[ "$path" != *.swift ]] && exit 0

state="$CLAUDE_PROJECT_DIR/.claude/.state"
mkdir -p "$state"
touch "$state/dirty"

cd "$CLAUDE_PROJECT_DIR"
source scripts/lib.sh
if ! out="$(xcrun swift format format --in-place --configuration .swift-format "$path" 2>&1)"; then
    # Formatting failed, usually because the file doesn't parse. Tell Claude briefly.
    echo "swift format could not format $(basename "$path"): $(echo "$out" | head -3)" >&2
    exit 2
fi
exit 0

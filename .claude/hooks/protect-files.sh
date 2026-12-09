#!/usr/bin/env bash
# PreToolUse (Edit|Write|MultiEdit): block edits to files that must only change through Xcode
# or must never be touched by an agent. Exit 2 = block; stderr is shown to Claude.
set -euo pipefail
path="$(jq -r '.tool_input.file_path // .tool_input.path // empty')"
[[ -z "$path" ]] && exit 0

case "$path" in
    *.pbxproj|*.xcproj|*.xcworkspacedata|*.xcscheme)
        echo "Blocked: $path is managed by Xcode. Synchronized folders pick up new files automatically; ask the user to change project or scheme settings in Xcode." >&2
        exit 2 ;;
    *PrivacyInfo.xcprivacy)
        echo "Blocked: the privacy manifest changes only with the user's review. Describe the change you need." >&2
        exit 2 ;;
    */Config/Secrets.xcconfig|*.env|*.env.*|*.p8|*.p12|*.mobileprovision)
        echo "Blocked: $path holds secrets. Edit Config/Secrets.example.xcconfig instead." >&2
        exit 2 ;;
    */Samples/*.json)
        echo "Blocked: recorded samples are never edited by hand. Record a new sample case instead." >&2
        exit 2 ;;
esac
exit 0

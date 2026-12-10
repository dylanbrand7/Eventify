#!/usr/bin/env bash
# PreToolUse (Edit|Write|MultiEdit|Bash): block changes to files that must only change through Xcode
# or must never be touched by an agent, and any shell command that names a secret file.
# Exit 2 = block; stderr is shown to Claude.
set -euo pipefail
input="$(cat)"

# Shell commands: Read-tool deny rules don't cover `cat`, `grep`, `cp`… so check the command text.
command="$(jq -r '.tool_input.command // empty' <<<"$input")"
if [[ -n "$command" ]]; then
    if grep -qE 'Secrets\.xcconfig|\.env([^a-zA-Z]|$)|\.p8([^a-zA-Z0-9]|$)|\.p12([^a-zA-Z0-9]|$)|\.mobileprovision' <<<"$command"; then
        echo "Blocked: this command touches a secrets file. Claude never reads or copies secrets; ask the user if a key is needed." >&2
        exit 2
    fi
    exit 0
fi

path="$(jq -r '.tool_input.file_path // .tool_input.path // empty' <<<"$input")"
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
        # New recordings are fine; editing an existing one by hand is not.
        if [[ -e "$path" ]]; then
            echo "Blocked: $(basename "$path") is a recorded response and is never edited by hand. Save a new recording under a new name instead." >&2
            exit 2
        fi ;;
esac
exit 0

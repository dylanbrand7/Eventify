# Shared helpers for scripts/*. Sourced, not executed.

# Prefer Xcode's toolchain even if xcode-select points at the Command Line Tools.
if [[ -z "${DEVELOPER_DIR:-}" ]] && [[ "$(xcode-select -p 2>/dev/null)" == *CommandLineTools* ]] \
    && [[ -d /Applications/Xcode.app ]]; then
    export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
fi

# Override per machine or in CI: SIM_DESTINATION="platform=iOS Simulator,name=iPad Air 11-inch (M4)"
SIM_DESTINATION="${SIM_DESTINATION:-platform=iOS Simulator,name=iPhone 17}"

# Print at most 25 lines of errors and failing tests from a build/test log.
summarize_failures() {
    local log="$1"
    local clean hits
    # Strip ANSI colour codes (perl, because BSD sed has no \x1b escape).
    clean="$(perl -pe 's/\e\[[0-9;]*m//g' "$log")"
    # Prefer precise compiler diagnostics and test failures (file:line: message)...
    hits="$(echo "$clean" | grep -E "^/.+:[0-9]+:[0-9]+: error:|^/.+:[0-9]+: error|✘|Test Case .* failed|Expectation failed|recorded an issue" \
        | awk -v root="$PWD/" '{ if (index($0, root) == 1) $0 = substr($0, length(root) + 1); if (!seen[$0]++) print }' \
        | head -25)"
    # ...and fall back to generic error lines.
    [[ -z "$hits" ]] && hits="$(echo "$clean" | grep -E "error:|failed|FAILED" | awk '!seen[$0]++' | head -25)"
    if [[ -n "$hits" ]]; then
        echo "$hits"
    else
        tail -15 "$log"
    fi
}

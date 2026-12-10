#!/usr/bin/env bash
# Select the Xcode CI should use: XCODE_VERSION (e.g. 27.2) if set and installed,
# otherwise the newest Xcode 27.x by its reported version. Fails loudly rather than
# silently building with an older SDK.
set -euo pipefail

version_of() { DEVELOPER_DIR="$1/Contents/Developer" xcodebuild -version 2>/dev/null | awk 'NR==1 {print $2}'; }

xcode=""
if [[ -n "${XCODE_VERSION:-}" && -d "/Applications/Xcode_${XCODE_VERSION}.app" ]]; then
    xcode="/Applications/Xcode_${XCODE_VERSION}.app"
else
    best=""
    for app in /Applications/Xcode_27*.app /Applications/Xcode.app; do
        [[ -d "$app" ]] || continue
        v="$(version_of "$app")"
        [[ "$v" == 27* ]] || continue
        if [[ -z "$best" ]] || [[ "$(printf '%s\n%s\n' "$best" "$v" | sort -V | tail -1)" == "$v" ]]; then
            best="$v"; xcode="$app"
        fi
    done
fi

if [[ -z "$xcode" ]]; then
    echo "::error::No Xcode 27 on this runner image. Installed: $(ls -d /Applications/Xcode*.app | xargs -n1 basename | tr '\n' ' ')"
    exit 1
fi
sudo xcode-select -s "$xcode/Contents/Developer"
xcodebuild -version
xcrun simctl list runtimes | grep iOS || true

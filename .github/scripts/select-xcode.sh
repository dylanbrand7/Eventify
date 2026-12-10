#!/usr/bin/env bash
# Pick the newest Xcode 27 on the runner. Fails loudly if the image has none,
# rather than silently building with an older SDK.
set -euo pipefail

xcode="$(ls -d /Applications/Xcode_27*.app 2>/dev/null | sort -V | tail -1 || true)"
# Some images ship only /Applications/Xcode.app; accept it if it is Xcode 27.
if [[ -z "$xcode" ]] && [[ -d /Applications/Xcode.app ]] \
    && DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcodebuild -version | grep -q "^Xcode 27"; then
    xcode=/Applications/Xcode.app
fi

if [[ -z "$xcode" ]]; then
    echo "::error::No Xcode 27 on this runner image. Installed: $(ls -d /Applications/Xcode*.app | xargs -n1 basename | tr '\n' ' ')"
    exit 1
fi
sudo xcode-select -s "$xcode/Contents/Developer"
xcodebuild -version
xcrun simctl list runtimes | grep iOS || true

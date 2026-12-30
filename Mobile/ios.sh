#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
python3 Mobile/ios.py
base="$PWD/.build/mobile"
sdk="${1:-iphonesimulator}"
xcodebuild -project "$base/Kitsu-iOS/Kitsu.xcodeproj" -scheme Kitsu -sdk "$sdk" -configuration Release \
    -derivedDataPath "$base/derived" -destination "generic/platform=$([ "$sdk" = iphoneos ] && echo iOS || echo 'iOS Simulator')" \
    ARCHS=arm64 CODE_SIGNING_ALLOWED=NO build

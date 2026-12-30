#!/bin/bash
# Build a shareable universal app without touching a running copy of Kitsu.
set -euo pipefail
cd "$(dirname "$0")/.."
base="$PWD/.build/mobile"
mkdir -p "$base"
app="$base/Kitsu.app"
xcrun swiftc -swift-version 5 -target x86_64-apple-macosx13.0 -O -whole-module-optimization Sources/*.swift -o "$base/intel"
KITSU_OUTPUT="$app" ./build.sh
xcrun lipo -create "$app/Contents/MacOS/Kitsu" "$base/intel" -output "$base/universal"
mv "$base/universal" "$app/Contents/MacOS/Kitsu"
codesign --force --sign - "$app"
codesign --verify --deep --strict "$app"
ditto -c -k --keepParent "$app" Kitsu-macOS.zip

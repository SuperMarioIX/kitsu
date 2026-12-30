#!/bin/bash
# Run from the Mac source tree. The host test exercises the C ABI with no GPU or user saves.
set -euo pipefail
cd "$(dirname "$0")/.."
python3 PC/export.py
dir="$(mktemp -d)"
trap 'rm -rf "$dir"' EXIT
game=.build/pc/Kitsu-Windows
sed '/^import simd$/d' Tests/main.swift > "$dir/main.swift"
core=()
for file in $(grep -o 'Sources/[A-Za-z]*\.swift' test.sh); do
    core+=("$game/Game/$(basename "$file")")
done
xcrun swiftc -swift-version 5 -D KITSU_PC "$game/Math.swift" "${core[@]}" "$dir/main.swift" -o "$dir/core"
"$dir/core"
target=()
if [[ "$(uname -m)" == arm64 ]] && /usr/bin/arch -x86_64 /usr/bin/true 2>/dev/null; then
    target=(-target x86_64-apple-macosx15.0)
else
    target=(-target "$(uname -m)-apple-macosx15.0")
fi
xcrun clang "${target[@]}" -I "$game" -c Tests/PCSmoke.c -o "$dir/host.o"
xcrun swiftc "${target[@]}" -swift-version 5 -D KITSU_PC -O -whole-module-optimization \
    -I "$game" "$game"/Game/*.swift "$game"/*.swift "$dir/host.o" -o "$dir/smoke"
file "$dir/smoke"
LOCALAPPDATA="$dir/test" "$dir/smoke"
TEST_NO_RTX=1 LOCALAPPDATA="$dir/fallback" "$dir/smoke"
test -s "$dir/test/Kitsu/slot-1.json"
test -s "$dir/test/Kitsu/graphics.json"

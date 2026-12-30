#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
python3 PC/export.py
folder=$(mktemp -d)
trap 'rm -rf "$folder"' EXIT
src=.build/pc/Kitsu-Windows
xcrun clang -I "$src" -c Tests/PCSmoke.c -o "$folder/host.o"
xcrun swiftc -swift-version 5 -parse-as-library -D KITSU_TOUCH -I "$src" \
  "$src"/Game/*.swift "$src/Math.swift" "$src/DirectCanvas.swift" Mobile/Touch.swift Mobile/Android/SaveImport.swift Tests/Mobile.swift \
  "$folder/host.o" -o "$folder/test"
"$folder/test"

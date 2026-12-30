#!/bin/bash
set -eu
cd "$(dirname "$0")"
app="${KITSU_OUTPUT:-../Kitsu.app}"
work=$(mktemp -d)
icons="$work/Kitsu.iconset"
mkdir -p "$icons" "$app/Contents/MacOS" "$app/Contents/Resources"
cp Info.plist "$app/Contents/Info.plist"
cp Resources/* "$app/Contents/Resources/"
xcrun swiftc -swift-version 5 -target arm64-apple-macosx13.0 -O -whole-module-optimization Sources/*.swift -o "$work/Kitsu"
mv "$work/Kitsu" "$app/Contents/MacOS/Kitsu"
"$app/Contents/MacOS/Kitsu" --icon "$work/icon.png"
for pixels in 16 32 128 256 512; do
    sips -z "$pixels" "$pixels" "$work/icon.png" --out "$icons/icon_${pixels}x${pixels}.png" >/dev/null
    sips -z "$((pixels*2))" "$((pixels*2))" "$work/icon.png" --out "$icons/icon_${pixels}x${pixels}@2x.png" >/dev/null
done
iconutil -c icns "$icons" -o "$app/Contents/Resources/Kitsu.icns"
codesign --force --sign - "$app"
codesign --verify --deep --strict "$app"
python3 -c 'import shutil,sys; shutil.rmtree(sys.argv[1])' "$work"

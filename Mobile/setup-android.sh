#!/bin/bash
# macOS / Apple silicon. Keep this cross-compiler separate from Xcode and any personal SDKs.
set -euo pipefail
cd "$(dirname "$0")/.."
dir="${KITSU_TOOLS:-$PWD/.build/mobile/tools}"
mkdir -p "$dir"
cd "$dir"
fetch() {
    if [ ! -f "$1" ]; then
        curl --fail --location --retry 3 --continue-at - "$2" -o "$1.part"
        mv "$1.part" "$1"
    fi
    echo "$3  $1" | shasum -a 256 -c -
}
google=https://dl.google.com/android/repository
swift=https://download.swift.org/swift-6.4.4-release
if [ ! -x expanded/swift-6.4.4-RELEASE-osx-package.pkg/Payload/usr/bin/swift ]; then
    fetch swift.pkg "$swift/xcode/swift-6.4.4-RELEASE/swift-6.4.4-RELEASE-osx.pkg" \
        8ecb914aee986ea04776d845a1c9409293ff125e212945763bb6890756c005e1
    pkgutil --check-signature swift.pkg
    pkgutil --expand-full swift.pkg expanded
fi
if [ ! -d swift-6.4.4-RELEASE_android.artifactbundle ]; then
    fetch sdk.tar.gz "$swift/android-sdk/swift-6.4.4-RELEASE/swift-6.4.4-RELEASE_android.artifactbundle.tar.gz" \
        02cbb6152920de71709c135d21e4b6797ee136825f834ed68396246f4a20f770
    tar xf sdk.tar.gz
fi
if [ ! -d android-ndk-r30 ]; then
    fetch ndk.zip "$google/android-ndk-r30-darwin.zip" d125634de97b26deb1e1bb1a562f9d839aa5803d1784a1e414485f5ccbe6739f
    unzip -q ndk.zip
fi
mkdir -p ndk
if [ ! -d ndk/30.0.16248370 ]; then ln -s ../android-ndk-r30 ndk/30.0.16248370; fi
if [ ! -d amazon-corretto-17.jdk ]; then
    fetch jdk.tar.gz https://corretto.aws/downloads/resources/17.0.21.1.2/amazon-corretto-17.0.21.1.2-macosx-aarch64.tar.gz \
        111f743800958e4b013f46a53c7f86dd43a0815a0ca8407a52ed699d2d855b60
    tar xf jdk.tar.gz
fi
if [ ! -d android-15 ]; then
    fetch build.zip "$google/build-tools_r35_macosx.zip" 530cdbd1ec315e1477624d7ed2f0f2962108d69f36eddba5894cef9ea2cedb48
    unzip -q build.zip
fi
if [ ! -d android-35 ]; then
    fetch platform.zip "$google/platform-35_r02.zip" 0988cacad01b38a18a47bac14a0695f246bc76c1b06c0eeb8eb0dc825ab0c8e0
    unzip -q platform.zip
fi
echo "Android tools ready in $dir"

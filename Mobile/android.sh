#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
base="$PWD/.build/mobile"
export tools="${KITSU_TOOLS:-$base/tools}"
export ANDROID_NDK_HOME="${ANDROID_NDK_HOME:-$tools/android-ndk-r30}"
export ANDROID_HOME="$tools" ANDROID_NDK_ROOT="$ANDROID_NDK_HOME"
export JAVA_HOME="${JAVA_HOME:-$tools/amazon-corretto-17.jdk/Contents/Home}"
export ndkbin=$(echo "$ANDROID_NDK_HOME"/toolchains/llvm/prebuilt/*/bin)
export PATH="$tools/expanded/swift-6.4.4-RELEASE-osx-package.pkg/Payload/usr/bin:$JAVA_HOME/bin:$PATH:$ndkbin"
export sdkroot="$tools/swift-6.4.4-RELEASE_android.artifactbundle/swift-android"
export buildtools="${ANDROID_BUILD_TOOLS:-$tools/android-15}"
export androidjar="${ANDROID_JAR:-$tools/android-35/android.jar}"
export SWIFT_ANDROID_SDK_PATH="$tools"
if [ ! -d "$sdkroot/ndk-sysroot" ]; then bash "$sdkroot/scripts/setup-android-sdk.sh"; fi
if [ "${1:-}" != package ]; then
    python3 Mobile/android.py
    swift build --package-path "$base/android" --swift-sdks-path "$tools" --swift-sdk aarch64-unknown-linux-android26 -c release --product Kitsu -j 5
fi
if [ "${1:-}" != engine ]; then
    python3 Mobile/apk.py
fi

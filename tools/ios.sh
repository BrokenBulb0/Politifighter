#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
python3 tools/build_web.py
dev="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"
clang="$dev/Toolchains/XcodeDefault.xctoolchain/usr/bin/clang"
work=$(mktemp -d "${TMPDIR:-/tmp}/pf-ios.XXXXXXXX")
trap 'rm -rf "$work"' EXIT
mkdir -p builds/ios
for platform in iPhoneSimulator iPhoneOS; do
    app="$work/$platform/Politifighter.app"
    sdk="$dev/Platforms/$platform.platform/Developer/SDKs/$platform.sdk"
    mkdir -p "$app"
    cp -R builds/web "$app/"
    cp packaging/ios/Info.plist "$app/"
    compile_ios() {
        "$clang" -target "$1" -isysroot "$sdk" -fobjc-arc -O2 -framework CoreGraphics -framework WebKit -framework UIKit -framework Foundation packaging/ios/main.m -o "$2"
    }
    if [[ "$platform" == iPhoneSimulator ]]; then
        cp packaging/ios/smoke.js "$app/"
        compile_ios x86_64-apple-ios15.0-simulator "$work/x86"
        compile_ios arm64-apple-ios15.0-simulator "$work/arm"
        lipo -create "$work/x86" "$work/arm" -output "$app/Politifighter"
        codesign --force --sign - --timestamp=none "$app"
        codesign --verify --strict --verbose "$app"
        label="simulator"
    else
        plutil -replace CFBundleSupportedPlatforms.0 -string iPhoneOS "$app/Info.plist"
        compile_ios arm64-apple-ios15.0 "$app/Politifighter"
        label="device-unsigned"
    fi
    plutil -lint "$app/Info.plist"
    lipo -archs "$app/Politifighter"
    ditto -c -k --keepParent "$app" "$work/$label.zip"
    unzip -tq "$work/$label.zip"
    mv "$work/$label.zip" "builds/ios/Politifighter-$label.zip"
done

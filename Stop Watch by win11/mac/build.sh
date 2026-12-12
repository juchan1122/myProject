#!/bin/bash
# DeskTimer.app 만들기 (Xcode Command Line Tools 필요: xcode-select --install)
set -e
cd "$(dirname "$0")"

APP="DeskTimer.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

echo "컴파일 중... (Apple 실리콘 + 인텔 맥 모두 지원)"
TMP="$(mktemp -d)"
swiftc -O -swift-version 5 -target arm64-apple-macos11 -o "$TMP/arm64" main.swift -framework AppKit
swiftc -O -swift-version 5 -target x86_64-apple-macos11 -o "$TMP/x86_64" main.swift -framework AppKit
lipo -create "$TMP/arm64" "$TMP/x86_64" -output "$APP/Contents/MacOS/DeskTimer"
cp Info.plist "$APP/Contents/Info.plist"

# 아이콘 (icon.png -> AppIcon.icns)
if [ -f icon.png ]; then
    ICONSET="$(mktemp -d)/AppIcon.iconset"
    mkdir -p "$ICONSET"
    for s in 16 32 128 256 512; do
        sips -z $s $s icon.png --out "$ICONSET/icon_${s}x${s}.png" >/dev/null
        sips -z $((s*2)) $((s*2)) icon.png --out "$ICONSET/icon_${s}x${s}@2x.png" >/dev/null
    done
    iconutil -c icns "$ICONSET" -o "$APP/Contents/Resources/AppIcon.icns"
fi

# 내 맥에서 실행할 수 있도록 로컬 서명
codesign --force --deep -s - "$APP" >/dev/null 2>&1 || true

echo "완료: $(pwd)/$APP"
echo "실행: open \"$(pwd)/$APP\""

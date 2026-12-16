#!/bin/zsh
set -e
cd "$(dirname "$0")"

APP="build/NowBar.app"
rm -rf build
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Frameworks" "$APP/Contents/Resources"

cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleIdentifier</key><string>uz.khabibkhanov.nowbar</string>
    <key>CFBundleName</key><string>NowBar</string>
    <key>CFBundleExecutable</key><string>NowBar</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleShortVersionString</key><string>1.0</string>
    <key>CFBundleVersion</key><string>1</string>
    <key>LSMinimumSystemVersion</key><string>14.0</string>
    <key>LSUIElement</key><true/>
</dict>
</plist>
PLIST

# mediaremote-adapter (vendor/ ichida yig'ilgan): har qanday pleyerning Now Playing ma'lumoti uchun.
cp -R vendor/MediaRemoteAdapter.framework "$APP/Contents/Frameworks/"
cp vendor/mediaremote-adapter.pl "$APP/Contents/Resources/"

swiftc -O -swift-version 5 -parse-as-library main.swift -o "$APP/Contents/MacOS/NowBar"
codesign --force --sign - "$APP/Contents/Frameworks/MediaRemoteAdapter.framework/MediaRemoteAdapter"
codesign --force --sign - "$APP"

pkill -x NowBar 2>/dev/null && sleep 1 || true
pkill -f "NowBar.app/Contents/Resources/mediaremote-adapter.pl" 2>/dev/null || true
rm -rf "$HOME/Applications/NowBar.app"
cp -R "$APP" "$HOME/Applications/"
open "$HOME/Applications/NowBar.app"
echo "OK: $HOME/Applications/NowBar.app"

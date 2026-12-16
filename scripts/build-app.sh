#!/bin/bash
# Builds Keypop.app and installs it in ~/Applications  (run: ./scripts/build-app.sh)
# The app is put together outside iCloud, because code signing refuses iCloud's extra file tags.
set -euo pipefail
cd "$(dirname "$0")/.."
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
mkdir -p .build && xattr -w 'com.apple.fileprovider.ignore#P' 1 .build 2>/dev/null || true
# universal app: runs on Apple Silicon and Intel Macs
swift build -c release --arch arm64 --arch x86_64
BIN=.build/apple/Products/Release/Keypop

STAGE=$(mktemp -d)
APP="$STAGE/Keypop.app"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN" "$APP/Contents/MacOS/Keypop"

# icon (.icns) from Resources/AppIcon.svg
TMP=$(mktemp -d)
qlmanage -t -s 1024 -o "$TMP" Resources/AppIcon.svg >/dev/null 2>&1
mkdir "$TMP/AppIcon.iconset"
for s in 16 32 128 256 512; do
  sips -z $s $s "$TMP/AppIcon.svg.png" --out "$TMP/AppIcon.iconset/icon_${s}x${s}.png" >/dev/null
  sips -z $((s*2)) $((s*2)) "$TMP/AppIcon.svg.png" --out "$TMP/AppIcon.iconset/icon_${s}x${s}@2x.png" >/dev/null
done
iconutil -c icns "$TMP/AppIcon.iconset" -o "$APP/Contents/Resources/AppIcon.icns"
rm -rf "$TMP"

cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleName</key><string>Keypop</string>
  <key>CFBundleDisplayName</key><string>Keypop</string>
  <key>CFBundleIdentifier</key><string>io.github.jungcookgf.keypop</string>
  <key>CFBundleExecutable</key><string>Keypop</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>1.2</string>
  <key>CFBundleVersion</key><string>3</string>
  <key>LSMinimumSystemVersion</key><string>13.0</string>
  <key>LSUIElement</key><true/>
  <key>NSHighResolutionCapable</key><true/>
</dict>
</plist>
PLIST

xattr -cr "$APP"
# Sign with the local certificate if this Mac has one, so macOS keeps the Accessibility
# permission after updates; otherwise ad-hoc (the permission must be re-granted after each build).
if security find-identity -p codesigning 2>/dev/null | grep -q "Keypop Local Signing"; then
  codesign --force --deep --sign "Keypop Local Signing" "$APP"
else
  codesign --force --deep --sign - "$APP"
fi

# install (quit the running copy first)
pkill -x Keypop 2>/dev/null || true
mkdir -p "$HOME/Applications"
rm -rf "$HOME/Applications/Keypop.app"
ditto "$APP" "$HOME/Applications/Keypop.app"

# a zip you can upload to GitHub Releases
mkdir -p build && xattr -w 'com.apple.fileprovider.ignore#P' 1 build 2>/dev/null || true
rm -f build/Keypop.zip
ditto -c -k --keepParent "$APP" build/Keypop.zip
rm -rf "$STAGE"
echo "Installed ~/Applications/Keypop.app (and build/Keypop.zip)"

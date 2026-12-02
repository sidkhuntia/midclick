#!/usr/bin/env bash
# Builds MidClick.app (universal) and, with --dmg, MidClick.dmg into ./dist.
# Usage: scripts/build-app.sh [version] [--dmg]
set -euo pipefail
cd "$(dirname "$0")/.."

VERSION="${1:-0.0.0-dev}"
[[ "$VERSION" == --* ]] && VERSION="0.0.0-dev"
BUILD="$(git rev-list --count HEAD 2>/dev/null || echo 1)"
APP="dist/MidClick.app"

swift build -c release --arch arm64 --arch x86_64
BIN="$(swift build -c release --arch arm64 --arch x86_64 --show-bin-path)/MidClick"

rm -rf dist && mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN" "$APP/Contents/MacOS/MidClick"
cp Resources/AppIcon.icns "$APP/Contents/Resources/"
sed -e "s/__VERSION__/${VERSION#v}/" -e "s/__BUILD__/$BUILD/" Resources/Info.plist > "$APP/Contents/Info.plist"

# Ad-hoc signature: enough to run, but not notarized. Gatekeeper needs a right-click → Open the first time.
codesign --force --deep --sign - "$APP"
echo "Built $APP ($VERSION)"

if [[ " $* " == *" --dmg "* ]]; then
  STAGE="$(mktemp -d)"
  cp -R "$APP" "$STAGE/"
  ln -s /Applications "$STAGE/Applications"
  hdiutil create -volname "MidClick" -srcfolder "$STAGE" -ov -format UDZO "dist/MidClick-${VERSION#v}.dmg" >/dev/null
  rm -rf "$STAGE"
  (cd dist && shasum -a 256 "MidClick-${VERSION#v}.dmg" > "MidClick-${VERSION#v}.dmg.sha256")
  echo "Built dist/MidClick-${VERSION#v}.dmg"
fi

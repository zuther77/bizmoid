#!/usr/bin/env bash
# Package a (preferably notarized) bizmoid.app into a DMG for GitHub Releases.
# Usage: scripts/package-dmg.sh [/path/to/bizmoid.app]
set -euo pipefail
source "$(dirname "$0")/common.sh"

APP_PATH="${1:-$DERIVED_DATA/Build/Products/Release/bizmoid.app}"
if [[ ! -d "$APP_PATH" ]]; then
  echo "error: app not found at $APP_PATH" >&2
  echo "Build a Release archive first, or pass the path to a notarized bizmoid.app." >&2
  exit 1
fi

VERSION="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$APP_PATH/Contents/Info.plist" 2>/dev/null || echo "0.0.0")"
BUILD="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "$APP_PATH/Contents/Info.plist" 2>/dev/null || echo "0")"
OUT_DIR="$ROOT/dist"
STAGE="$OUT_DIR/dmg-stage"
DMG_NAME="bizmoid-${VERSION}.${BUILD}.dmg"
DMG_PATH="$OUT_DIR/$DMG_NAME"

rm -rf "$STAGE"
mkdir -p "$STAGE" "$OUT_DIR"
cp -R "$APP_PATH" "$STAGE/bizmoid.app"
ln -s /Applications "$STAGE/Applications"

rm -f "$DMG_PATH"
hdiutil create \
  -volname "bizmoid" \
  -srcfolder "$STAGE" \
  -ov \
  -format UDZO \
  "$DMG_PATH"

rm -rf "$STAGE"
echo "DMG: $DMG_PATH"
echo "Attach this file to the GitHub Release for v${VERSION}."

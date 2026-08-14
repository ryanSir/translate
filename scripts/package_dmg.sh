#!/bin/zsh
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
APP_VERSION="$(tr -d '[:space:]' < "$ROOT_DIR/VERSION")"
BUILD_DIR="$ROOT_DIR/build"
APP_DIR="$BUILD_DIR/EurekaTranslator.app"
STAGE_DIR="$BUILD_DIR/dmg-root"
DMG_PATH="$BUILD_DIR/EurekaTranslator-$APP_VERSION.dmg"

"$ROOT_DIR/scripts/build_app.sh"
rm -rf "$STAGE_DIR" "$DMG_PATH"
mkdir -p "$STAGE_DIR"
cp -R "$APP_DIR" "$STAGE_DIR/"
ln -s /Applications "$STAGE_DIR/Applications"

hdiutil create \
    -volname "Eureka Translator" \
    -srcfolder "$STAGE_DIR" \
    -ov \
    -format UDZO \
    "$DMG_PATH"

rm -rf "$STAGE_DIR"
echo "Packaged $DMG_PATH"

#!/usr/bin/env bash
#
# Packages dist/"Lid Sleep Switch.app" into a drag-to-install DMG and writes a
# SHA-256 checksum next to it.
#
# Usage: scripts/make-dmg.sh   (run scripts/build-app.sh first)
#
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

APP_NAME="Lid Sleep Switch"
VERSION="${VERSION:-$(tr -d '[:space:]' < VERSION)}"
APP_DIR="$ROOT/dist/$APP_NAME.app"
DMG_PATH="$ROOT/dist/LidSleepSwitch-${VERSION}.dmg"

if [[ ! -d "$APP_DIR" ]]; then
    echo "Missing $APP_DIR — run scripts/build-app.sh first." >&2
    exit 1
fi

STAGING_DIR="$(mktemp -d "${TMPDIR:-/tmp}/lid-sleep-switch-dmg.XXXXXX")"
trap 'rm -rf "$STAGING_DIR"' EXIT

cp -R "$APP_DIR" "$STAGING_DIR/"
ln -s /Applications "$STAGING_DIR/Applications"

rm -f "$DMG_PATH" "$DMG_PATH.sha256"
echo "==> Creating $DMG_PATH"
/usr/bin/hdiutil create \
    -volname "$APP_NAME" \
    -srcfolder "$STAGING_DIR" \
    -ov \
    -format UDZO \
    -quiet \
    "$DMG_PATH"

/usr/bin/hdiutil verify "$DMG_PATH" >/dev/null

(
    cd "$ROOT/dist"
    /usr/bin/shasum -a 256 "$(basename "$DMG_PATH")" > "$(basename "$DMG_PATH").sha256"
)

echo "==> Created: $DMG_PATH"
cat "$DMG_PATH.sha256"

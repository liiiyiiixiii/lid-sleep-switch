#!/usr/bin/env bash
#
# Builds a universal (Apple silicon + Intel) "Lid Sleep Switch.app" into dist/.
#
# Usage:
#   scripts/build-app.sh                    # build dist/Lid Sleep Switch.app
#   scripts/build-app.sh --install DIR      # ... and copy it to DIR
#
# Environment overrides:
#   VERSION        version string (default: contents of ./VERSION)
#   BUILD_NUMBER   CFBundleVersion (default: 1)
#   ARCHS          architectures to lipo together (default: "arm64 x86_64")
#
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

APP_NAME="Lid Sleep Switch"
EXECUTABLE_NAME="LidSleepSwitch"
MIN_MACOS="13.0"
VERSION="${VERSION:-$(tr -d '[:space:]' < VERSION)}"
BUILD_NUMBER="${BUILD_NUMBER:-1}"
ARCHS="${ARCHS:-arm64 x86_64}"
DIST_DIR="$ROOT/dist"
APP_DIR="$DIST_DIR/$APP_NAME.app"
INSTALL_DIR=""

while [[ $# -gt 0 ]]; do
    case "$1" in
        --install)
            INSTALL_DIR="${2:?--install requires a target directory}"
            shift 2
            ;;
        -h | --help)
            sed -n '2,15p' "$0"
            exit 0
            ;;
        *)
            echo "Unknown argument: $1" >&2
            exit 2
            ;;
    esac
done

triple_for_arch() {
    case "$1" in
        arm64) echo "arm64-apple-macosx${MIN_MACOS}" ;;
        x86_64) echo "x86_64-apple-macosx${MIN_MACOS}" ;;
        *)
            echo "Unsupported architecture: $1" >&2
            exit 1
            ;;
    esac
}

echo "==> Building $APP_NAME $VERSION ($BUILD_NUMBER)"
echo "    architectures: $ARCHS"

binaries=()
for arch in $ARCHS; do
    triple="$(triple_for_arch "$arch")"
    echo "==> swift build -c release --triple $triple"
    swift build -c release --triple "$triple"
    bin_path="$(swift build -c release --triple "$triple" --show-bin-path)/$EXECUTABLE_NAME"
    if [[ ! -x "$bin_path" ]]; then
        echo "Expected binary not found: $bin_path" >&2
        exit 1
    fi
    binaries+=("$bin_path")
done

echo "==> Assembling $APP_DIR"
rm -rf "$APP_DIR"
mkdir -p "$APP_DIR/Contents/MacOS" "$APP_DIR/Contents/Resources"

if [[ ${#binaries[@]} -eq 1 ]]; then
    cp "${binaries[0]}" "$APP_DIR/Contents/MacOS/$EXECUTABLE_NAME"
else
    /usr/bin/lipo -create -output "$APP_DIR/Contents/MacOS/$EXECUTABLE_NAME" "${binaries[@]}"
fi
chmod +x "$APP_DIR/Contents/MacOS/$EXECUTABLE_NAME"

/usr/bin/sed \
    -e "s/__VERSION__/$VERSION/g" \
    -e "s/__BUILD_NUMBER__/$BUILD_NUMBER/g" \
    packaging/Info.plist.template > "$APP_DIR/Contents/Info.plist"

cp Assets/AppIcon.icns "$APP_DIR/Contents/Resources/AppIcon.icns"
for lproj in Sources/LidSleepSwitch/Resources/*.lproj; do
    cp -R "$lproj" "$APP_DIR/Contents/Resources/"
done

echo "==> Signing (ad-hoc)"
/usr/bin/codesign --force --sign - "$APP_DIR"
/usr/bin/codesign --verify --strict "$APP_DIR"

echo "==> Smoke test"
"$APP_DIR/Contents/MacOS/$EXECUTABLE_NAME" --version
echo "    architectures: $(/usr/bin/lipo -archs "$APP_DIR/Contents/MacOS/$EXECUTABLE_NAME")"
echo "==> Built: $APP_DIR"

if [[ -n "$INSTALL_DIR" ]]; then
    echo "==> Installing to $INSTALL_DIR"
    mkdir -p "$INSTALL_DIR"
    rm -rf "$INSTALL_DIR/$APP_NAME.app"
    cp -R "$APP_DIR" "$INSTALL_DIR/$APP_NAME.app"
    echo "==> Installed: $INSTALL_DIR/$APP_NAME.app"
fi

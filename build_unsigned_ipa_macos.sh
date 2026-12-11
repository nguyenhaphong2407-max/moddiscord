#!/bin/bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
PROJECT="$ROOT/AEBTDiscordMod.xcodeproj"
SCHEME="AEBTDiscordMod"
DERIVED="$ROOT/.build-derived"
DIST="$ROOT/dist"
APP="$DERIVED/Build/Products/Release-iphoneos/AEBTDiscordMod.app"

if ! command -v xcodebuild >/dev/null 2>&1; then
  echo "ERROR: Xcode command line tools are required. Run this on macOS with Xcode installed."
  exit 1
fi

mkdir -p "$DIST"
echo "[1/3] Building iOS app (unsigned)..."
xcodebuild -project "$PROJECT" -scheme "$SCHEME" -configuration Release -sdk iphoneos \
  -derivedDataPath "$DERIVED" CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO build

if [ ! -d "$APP" ]; then
  echo "ERROR: Build completed but app bundle was not found: $APP"
  exit 2
fi

echo "[2/3] Packaging Payload..."
STAGE="$ROOT/.ipa-stage"
rm -rf "$STAGE"
mkdir -p "$STAGE/Payload"
cp -R "$APP" "$STAGE/Payload/"

echo "[3/3] Creating unsigned IPA..."
(cd "$STAGE" && /usr/bin/zip -qr "$DIST/AEBTDiscordMod-unsigned.ipa" Payload)
echo "SUCCESS: $DIST/AEBTDiscordMod-unsigned.ipa"
echo "Import this IPA into Esign and sign with your own valid certificate/profile."

#!/usr/bin/env bash
# Produces an unsigned iOS device IPA for signing with the user's own valid provisioning.
set -euo pipefail
cd "$(dirname "$0")/.."
if ! command -v xcodebuild >/dev/null; then
  echo "Xcode on macOS is required to compile the iOS app." >&2
  exit 1
fi
mkdir -p build
xcodebuild -project Sealed.xcodeproj -scheme Sealed \
  -configuration Release -destination 'generic/platform=iOS' \
  -derivedDataPath "$PWD/build/DerivedData" \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" \
  build
APP="$PWD/build/DerivedData/Build/Products/Release-iphoneos/Sealed.app"
test -f "$APP/Sealed"
test -f "$APP/curriculum.json"
test -f "$APP/Info.plist"
rm -rf build/Payload
mkdir -p build/Payload
ditto "$APP" build/Payload/Sealed.app
rm -f build/Sealed-unsigned.ipa
(cd build && zip -qry Sealed-unsigned.ipa Payload)
unzip -tq build/Sealed-unsigned.ipa
echo "Unsigned device IPA: $PWD/build/Sealed-unsigned.ipa"

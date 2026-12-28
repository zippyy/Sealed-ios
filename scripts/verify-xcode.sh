#!/usr/bin/env bash
# Require Apple's iOS 27 SDK, so foldable display resizing is enabled.
set -euo pipefail
version="$(xcodebuild -version)"
printf '%s\n' "$version"
if ! printf '%s\n' "$version" | grep -Eq '^Xcode 27(\.|$)'; then
  echo "Sealed requires Xcode 27.x for native iPhone Duo resizing." >&2
  exit 1
fi
sdk="$(xcrun --sdk iphoneos --show-sdk-version)"
simulator_sdk="$(xcrun --sdk iphonesimulator --show-sdk-version)"
echo "iOS SDK: $sdk; simulator SDK: $simulator_sdk"
if [[ "${sdk%%.*}" != 27 || "${simulator_sdk%%.*}" != 27 ]]; then
  echo "The iOS 27 device and simulator SDKs are required." >&2
  exit 1
fi

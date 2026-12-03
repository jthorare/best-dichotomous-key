#!/bin/sh
# Fallback when Xcode / the iOS simulator is not installed: compile the same SwiftUI sources for macOS
# and render each screen with ImageRenderer. Usage: Tools/render.sh [out-dir] [id,id,...]
set -e
cd "$(dirname "$0")/.."
OUT="${1:-../../../docs/packet/mockups/ios/shots}"
BUILD="${TMPDIR:-/tmp}/fieldkey-render"
mkdir -p "$BUILD" "$OUT"
swiftc -parse-as-library -O -target arm64-apple-macos14 -module-name FieldkeyRender \
  FieldkeyMockups/Theme.swift FieldkeyMockups/Components.swift FieldkeyMockups/Drawings.swift \
  FieldkeyMockups/MockData.swift FieldkeyMockups/ScreenCatalog.swift FieldkeyMockups/Screens/*.swift \
  Tools/RenderMain.swift -o "$BUILD/render"
"$BUILD/render" "$PWD/FieldkeyMockups/Fonts" "$OUT" $2

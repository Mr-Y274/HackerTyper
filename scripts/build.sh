#!/usr/bin/env bash
# Build HackerTyper.app (macOS, Apple Silicon or Intel with Swift toolchain)
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="${1:-$ROOT/dist/HackerTyper.app}"

echo "==> Building HackerTyper.app → $OUT"

rm -rf "$OUT"
mkdir -p "$OUT/Contents/MacOS" "$OUT/Contents/Resources"

swiftc -O -parse-as-library \
  -framework Cocoa -framework WebKit \
  "$ROOT/src/main.swift" \
  -o "$OUT/Contents/MacOS/HackerTyper"

cp "$ROOT/Info.plist" "$OUT/Contents/Info.plist"
cp "$ROOT/Resources/"*.html "$OUT/Contents/Resources/"
cp "$ROOT/Resources/"*.js "$OUT/Contents/Resources/" 2>/dev/null || true
if [[ -f "$ROOT/Resources/AppIcon.icns" ]]; then
  cp "$ROOT/Resources/AppIcon.icns" "$OUT/Contents/Resources/AppIcon.icns"
fi
if [[ -d "$ROOT/Resources/matrix-frames" ]]; then
  rm -rf "$OUT/Contents/Resources/matrix-frames"
  cp -R "$ROOT/Resources/matrix-frames" "$OUT/Contents/Resources/matrix-frames"
fi

# Clear quarantine + ad-hoc sign (local unsigned build)
xattr -cr "$OUT" 2>/dev/null || true
codesign --force --deep --sign - "$OUT" >/dev/null

echo "==> Done. Open with: open \"$OUT\""
echo "    Tip: if Gatekeeper blocks it → right-click → Open, or: xattr -cr \"$OUT\""

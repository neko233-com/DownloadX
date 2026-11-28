#!/bin/bash
# Build the Apple Silicon app bundle and disk image on macOS.
set -euo pipefail
cd "$(dirname "$0")/.."
if [[ "$(uname -s)" != Darwin || "$(uname -m)" != arm64 ]]; then
  echo 'Build on an Apple Silicon Mac.' >&2; exit 1
fi
version="${1:-0.1.0-dev}"
if [[ ! "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+(-[A-Za-z0-9.-]+)?$ ]]; then
  echo 'Usage: scripts/build-macos.sh [version, e.g. 2.0.4]' >&2; exit 1
fi
root="$PWD"
stage="$(mktemp -d "${TMPDIR:-/tmp}/downloadx-macos.XXXXXX")"
trap 'rm -rf "$stage"' EXIT
app="$stage/DownloadX.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources" "$root/dist"
commit="$(git rev-parse --short HEAD 2>/dev/null || true)"
built="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
flags="-X github.com/neko233-com/DownloadX/internal/version.Version=$version -X github.com/neko233-com/DownloadX/internal/version.Commit=$commit -X github.com/neko233-com/DownloadX/internal/version.Date=$built"
for cmd in downloadx downloadx-gui downloadx-host; do
  CGO_ENABLED=0 GOOS=darwin GOARCH=arm64 go build -tags=mygo_nowebview -ldflags "$flags" -o "$app/Contents/MacOS/$cmd" "./cmd/$cmd"
done
cat > "$app/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>com.neko233.downloadx</string>
<key>CFBundleName</key><string>DownloadX</string>
<key>CFBundleDisplayName</key><string>DownloadX</string>
<key>CFBundleExecutable</key><string>downloadx-gui</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>${version%%-*}</string>
<key>CFBundleVersion</key><string>${version%%-*}</string>
<key>CFBundleIconFile</key><string>DownloadX</string>
<key>LSMinimumSystemVersion</key><string>12.0</string>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST
iconset="$stage/DownloadX.iconset"
mkdir "$iconset"
sips -s format png assets/downloadx.ico --out "$stage/icon.png" >/dev/null
for size in 16 32 128 256 512; do
  sips -z "$size" "$size" "$stage/icon.png" --out "$iconset/icon_${size}x${size}.png" >/dev/null
  double=$((size * 2))
  sips -z "$double" "$double" "$stage/icon.png" --out "$iconset/icon_${size}x${size}@2x.png" >/dev/null
done
iconutil -c icns "$iconset" -o "$app/Contents/Resources/DownloadX.icns"
rm -rf "$iconset" "$stage/icon.png"
cp -R extensions/downloadx "$app/Contents/Resources/extension"
cp scripts/register-macos-host.sh "$app/Contents/Resources/register-macos-host.sh"
ln -s /Applications "$stage/Applications"
# Remove previous artifacts so hdiutil cannot reuse a stale disk image.
rm -f "$root/dist/DownloadX-macos-arm64.dmg"
hdiutil create -quiet -volname DownloadX -srcfolder "$stage" -format UDZO "$root/dist/DownloadX-macos-arm64.dmg"
(cd "$root/dist" && shasum -a 256 DownloadX-macos-arm64.dmg > DownloadX-macos-arm64.dmg.sha256)
echo "Created dist/DownloadX-macos-arm64.dmg"

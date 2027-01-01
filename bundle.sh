#!/bin/sh
# Builds dist/Bloodlens.app and the zip for a release. The signature holds no Apple identity, so macOS asks
# before it opens a copy that somebody downloaded.
set -eu
cd "$(dirname "$0")"
app=dist/Bloodlens.app/Contents
# A new file each time, so a copy that is running keeps its own.
rm -rf dist/Bloodlens.app
mkdir -p "$app/MacOS" "$app/Resources"
blood build --release -o "$app/MacOS/Bloodlens"
# Drawn from icon.svg. macOS puts a gray frame around small versions that we scale ourselves, so it
# gets the large ones and makes the small ones from them.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/icon.iconset"
sips -s format png icon.svg --out "$tmp/full.png" > /dev/null
for n in 128 256 512; do
  sips -z $n $n "$tmp/full.png" --out "$tmp/icon.iconset/icon_${n}x$n.png" > /dev/null
  sips -z $((n * 2)) $((n * 2)) "$tmp/full.png" --out "$tmp/icon.iconset/icon_${n}x$n@2x.png" > /dev/null
done
iconutil -c icns "$tmp/icon.iconset" -o "$app/Resources/Bloodlens.icns"
cat > "$app/Info.plist" <<'P'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleName</key><string>Bloodlens</string>
<key>CFBundleIdentifier</key><string>local.bloodlens</string>
<key>CFBundleExecutable</key><string>Bloodlens</string>
<key>CFBundleIconFile</key><string>Bloodlens</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>VERSION</string>
<key>CFBundleVersion</key><string>BUILD</string>
<key>LSMinimumSystemVersion</key><string>15.0</string>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
P
version=$(sed -n 's/^ *version: "\(.*\)"$/\1/p' package.blood)
sed -i '' "s/VERSION/$version/; s/BUILD/$(date +%Y%m%d%H%M%S)/" "$app/Info.plist"
codesign --force --sign - dist/Bloodlens.app
# macOS keeps showing the icon it knew for this path until it is told to look again.
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f dist/Bloodlens.app
touch dist/Bloodlens.app
ditto -c -k --keepParent dist/Bloodlens.app dist/Bloodlens-macos-arm64.zip
echo "Built dist/Bloodlens.app and dist/Bloodlens-macos-arm64.zip"

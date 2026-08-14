#!/bin/zsh
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
APP_VERSION="$(tr -d '[:space:]' < "$ROOT_DIR/VERSION")"
BUILD_DIR="$ROOT_DIR/build"
APP_DIR="$BUILD_DIR/EurekaTranslator.app"
CONTENTS_DIR="$APP_DIR/Contents"
RESOURCES_DIR="$CONTENTS_DIR/Resources"
MACOS_DIR="$CONTENTS_DIR/MacOS"
ICONSET_DIR="$BUILD_DIR/AppIcon.iconset"
APP_ICON_SOURCE="${CUSTOM_ICON_SOURCE:-$ROOT_DIR/resources/app-icon-1024.png}"

cd "$ROOT_DIR"
swift build -c release

rm -rf "$APP_DIR" "$ICONSET_DIR"
mkdir -p "$MACOS_DIR" "$RESOURCES_DIR" "$ICONSET_DIR"
cp ".build/release/EurekaTranslator" "$MACOS_DIR/EurekaTranslator"

cat > "$CONTENTS_DIR/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key><string>zh_CN</string>
    <key>CFBundleDisplayName</key><string>Eureka 翻译</string>
    <key>CFBundleExecutable</key><string>EurekaTranslator</string>
    <key>CFBundleIconFile</key><string>AppIcon</string>
    <key>CFBundleIdentifier</key><string>com.eureka.translator</string>
    <key>CFBundleInfoDictionaryVersion</key><string>6.0</string>
    <key>CFBundleName</key><string>EurekaTranslator</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleShortVersionString</key><string>${APP_VERSION}</string>
    <key>CFBundleVersion</key><string>3</string>
    <key>LSMinimumSystemVersion</key><string>14.0</string>
    <key>NSAppTransportSecurity</key>
    <dict>
        <key>NSAllowsLocalNetworking</key><true/>
        <key>NSExceptionDomains</key>
        <dict>
            <key>rd-gateway.patsnap.info</key>
            <dict>
                <key>NSExceptionAllowsInsecureHTTPLoads</key><true/>
                <key>NSIncludesSubdomains</key><false/>
            </dict>
        </dict>
    </dict>
    <key>NSAppleEventsUsageDescription</key><string>用于读取当前选中的文字并提供翻译。</string>
    <key>NSHumanReadableCopyright</key><string>Copyright © 2026 Eureka</string>
</dict>
</plist>
PLIST

if [[ -f "$APP_ICON_SOURCE" ]]; then
    cp "$APP_ICON_SOURCE" "$BUILD_DIR/icon_1024.png"
else
    swift "$ROOT_DIR/scripts/generate_icon.swift" "$BUILD_DIR/icon_1024.png"
fi
for spec in "16:16" "16:16@2x" "32:32" "32:32@2x" "128:128" "128:128@2x" "256:256" "256:256@2x" "512:512" "512:512@2x"; do
    points="${spec%%:*}"
    suffix="${spec##*:}"
    scale=1
    [[ "$suffix" == *"@2x" ]] && scale=2
    pixels=$((points * scale))
    name="icon_${points}x${points}"
    [[ "$scale" == 2 ]] && name="${name}@2x"
    sips -z "$pixels" "$pixels" "$BUILD_DIR/icon_1024.png" --out "$ICONSET_DIR/$name.png" >/dev/null
done
iconutil -c icns "$ICONSET_DIR" -o "$RESOURCES_DIR/AppIcon.icns"
rm -rf "$ICONSET_DIR" "$BUILD_DIR/icon_1024.png"

plutil -lint "$CONTENTS_DIR/Info.plist"
codesign --force --deep --sign - "$APP_DIR"
echo "Built $APP_DIR"

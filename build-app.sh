#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

# shellcheck source=version.env
source ./version.env

APP_NAME="Tiny focus mode"
PRODUCT="FocusMode"
BUILD_DIR=".build/arm64-apple-macosx/release"
APP_DIR="dist/${APP_NAME}.app"
ICON_PATH="Resources/AppIcon.icns"

if [[ ! -f "${ICON_PATH}" ]]; then
    echo "Generating app icon..."
    swift scripts/generate-icon.swift
fi

echo "Building ${PRODUCT}..."
swift build -c release

echo "Packaging ${APP_DIR}..."
rm -rf dist
mkdir -p "${APP_DIR}/Contents/MacOS" "${APP_DIR}/Contents/Resources"

cp "${BUILD_DIR}/${PRODUCT}" "${APP_DIR}/Contents/MacOS/${PRODUCT}"
cp "${ICON_PATH}" "${APP_DIR}/Contents/Resources/AppIcon.icns"

cat > "${APP_DIR}/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleExecutable</key>
    <string>FocusMode</string>
    <key>CFBundleIdentifier</key>
    <string>${BUNDLE_ID}</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>Tiny focus mode</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>${VERSION}</string>
    <key>CFBundleVersion</key>
    <string>${BUILD_NUMBER}</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
    <key>NSUserNotificationUsageDescription</key>
    <string>Tiny focus mode notifies you at milestones and when a session completes.</string>
    <key>LSUIElement</key>
    <true/>
    <key>NSHighResolutionCapable</key>
    <true/>
</dict>
</plist>
PLIST

echo "Done: ${APP_DIR} (${VERSION} build ${BUILD_NUMBER})"
echo "Open with: open \"${APP_DIR}\""

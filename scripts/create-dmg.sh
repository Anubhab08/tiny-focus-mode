#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."

# shellcheck source=version.env
source ./version.env

APP_NAME="Tiny focus mode"
APP_PATH="dist/${APP_NAME}.app"
DMG_NAME="Tiny-focus-mode-${VERSION}.dmg"
DMG_PATH="dist/${DMG_NAME}"
STAGING="dist/dmg-staging"

if [[ ! -d "${APP_PATH}" ]]; then
    echo "Missing ${APP_PATH}. Run ./build-app.sh or ./scripts/release.sh first."
    exit 1
fi

echo "==> Creating ${DMG_PATH}..."
rm -rf "${STAGING}" "${DMG_PATH}"
mkdir -p "${STAGING}"

cp -R "${APP_PATH}" "${STAGING}/"
ln -s /Applications "${STAGING}/Applications"

hdiutil create \
    -volname "Tiny focus mode" \
    -srcfolder "${STAGING}" \
    -ov \
    -format UDZO \
    "${DMG_PATH}"

rm -rf "${STAGING}"

echo "Done: ${DMG_PATH}"
echo "Upload with: gh release create v${VERSION} \"${DMG_PATH}\" --title \"Tiny focus mode ${VERSION}\""

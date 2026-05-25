#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."

ENV_FILE=".env.release"
if [[ ! -f "${ENV_FILE}" ]]; then
    echo "Missing ${ENV_FILE}. Copy .env.release.example to .env.release and fill in credentials."
    exit 1
fi

# shellcheck disable=SC1090
source "${ENV_FILE}"
# shellcheck source=version.env
source ./version.env

for var in DEVELOPER_ID_APPLICATION APPLE_ID TEAM_ID APP_SPECIFIC_PASSWORD; do
    if [[ -z "${!var:-}" ]]; then
        echo "Set ${var} in ${ENV_FILE}"
        exit 1
    fi
done

if ! xcode-select -p 2>/dev/null | grep -q Xcode.app; then
    echo "Full Xcode is required for signing and notarization."
    echo "Install Xcode, then run: sudo xcode-select -s /Applications/Xcode.app/Contents/Developer"
    exit 1
fi

APP_PATH="dist/Tiny focus mode.app"
ZIP_PATH="dist/TinyFocusMode-notarize.zip"

echo "==> Building app..."
./build-app.sh

echo "==> Signing..."
codesign --force --deep --options runtime \
    --sign "${DEVELOPER_ID_APPLICATION}" \
    "${APP_PATH}"

echo "==> Verifying signature..."
codesign --verify --deep --strict --verbose=2 "${APP_PATH}"

echo "==> Creating notarization archive..."
rm -f "${ZIP_PATH}"
ditto -c -k --keepParent "${APP_PATH}" "${ZIP_PATH}"

echo "==> Submitting for notarization (this may take a few minutes)..."
xcrun notarytool submit "${ZIP_PATH}" \
    --apple-id "${APPLE_ID}" \
    --team-id "${TEAM_ID}" \
    --password "${APP_SPECIFIC_PASSWORD}" \
    --wait

echo "==> Stapling notarization ticket..."
xcrun stapler staple "${APP_PATH}"

echo "==> Gatekeeper check..."
spctl -a -vv "${APP_PATH}" || true

rm -f "${ZIP_PATH}"

echo ""
echo "Notarized app ready: ${APP_PATH}"
echo "Next: ./scripts/create-dmg.sh"

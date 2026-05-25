# Releasing Tiny focus mode

One-time setup, then repeat for each version.

## Prerequisites

1. [Apple Developer Program](https://developer.apple.com/programs/) membership ($99/year).
2. **Xcode** installed from the App Store.
3. Point `xcode-select` at Xcode:

   ```bash
   sudo xcode-select -s /Applications/Xcode.app/Contents/Developer
   ```

4. Create a **Developer ID Application** certificate:
   - [Certificates](https://developer.apple.com/account/resources/certificates/list) → **+** → Developer ID Application → download → double-click to install in Keychain.

5. Create an [app-specific password](https://appleid.apple.com) for notarization.

6. Edit [`version.env`](version.env):
   - Set `BUNDLE_ID` to a reverse-DNS id you own (e.g. `com.yourname.focusmode`).
   - Bump `VERSION` and `BUILD_NUMBER` for each release.

7. Copy credentials:

   ```bash
   cp .env.release.example .env.release
   # Edit .env.release with your signing identity and Apple ID
   ```

   Find your signing identity:

   ```bash
   security find-identity -v -p codesigning
   ```

## Release steps

```bash
cd FocusMode

# 1. Sign and notarize (requires .env.release)
chmod +x scripts/*.sh build-app.sh
./scripts/release.sh

# 2. Create DMG
./scripts/create-dmg.sh

# 3. Verify locally
spctl -a -vv "dist/Tiny focus mode.app"
open dist/Tiny-focus-mode-*.dmg

# 4. Tag and push to GitHub
git add -A
git commit -m "Release v1.0.0"
git tag v1.0.0
git push origin main --tags

# 5. Create GitHub Release (replace YOUR_USERNAME)
gh release create v1.0.0 "dist/Tiny-focus-mode-1.0.0.dmg" \
  --title "Tiny focus mode 1.0.0" \
  --notes "Tiny menu bar focus timer with stats and notifications."
```

## CI releases (optional)

Push a tag matching `v*` (e.g. `v1.0.0`) to trigger [`.github/workflows/release.yml`](.github/workflows/release.yml).

Required GitHub repository secrets:

| Secret | Description |
|--------|-------------|
| `DEVELOPER_ID_APPLICATION` | Full codesign identity string |
| `APPLE_ID` | Apple ID email |
| `TEAM_ID` | 10-character Team ID |
| `APP_SPECIFIC_PASSWORD` | App-specific password |
| `BUNDLE_ID` | Same as `version.env` (optional; defaults from repo) |

## Smoke test

1. Install from the DMG on a Mac (ideally not your dev machine).
2. Confirm the menu bar icon appears.
3. Click: selected duration → counts down → completion flash → idle icon.
4. Click while running: returns to idle.

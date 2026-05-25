# Tiny focus mode

A minimal macOS focus timer in your menu bar.

- **Click** the brain icon to start or cancel a focus session
- **Right-click** for stats, duration (25 / 45 / 90 min), and quit
- **Notifications** at 30, 15, and 5 minutes left, plus on completion
- **Stats** — sessions today, weekly focus time, streak

## Requirements

- macOS 14 or later
- Apple Silicon Mac (arm64)

## Install (users)

1. Download `Tiny-focus-mode-x.x.x.dmg` from [Releases](https://github.com/YOUR_USERNAME/focus-mode-macos/releases).
2. Open the DMG and drag **Tiny focus mode** into **Applications**.
3. Open **Tiny focus mode** from Applications. Allow notifications when prompted.
4. If macOS blocks the app, go to **System Settings → Privacy & Security** and click **Open Anyway**.

## Build from source

```bash
cd FocusMode
./build-app.sh
open "dist/Tiny focus mode.app"
```

## Publish a release (maintainers)

See [RELEASE.md](RELEASE.md) for signing, notarization, and GitHub Releases.

## License

MIT

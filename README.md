# Focus Mode

A minimal macOS focus timer that lives beside the notch on your MacBook.

- **Idle** — white dot; tap to start
- **Running** — white dot + minute countdown (`45` → `0`)
- **Done** — orange dot blinks for 3 seconds, then returns to idle
- Tap again while running to cancel back to idle

## Requirements

- macOS 14 or later
- Apple Silicon Mac (arm64)
- Notched MacBook display recommended (timer is positioned next to the notch)

## Install (users)

1. Download `Focus-Mode-x.x.x.dmg` from [Releases](https://github.com/YOUR_USERNAME/focus-mode-macos/releases).
2. Open the DMG and drag **Focus Mode** into **Applications**.
3. Open **Focus Mode** from Applications. It runs in the menu bar (no Dock icon).
4. If macOS blocks the app, go to **System Settings → Privacy & Security** and click **Open Anyway**.

## Build from source

```bash
cd FocusMode
./build-app.sh
open "dist/Focus Mode.app"
```

## Publish a release (maintainers)

See [RELEASE.md](RELEASE.md) for signing, notarization, and GitHub Releases.

## License

MIT

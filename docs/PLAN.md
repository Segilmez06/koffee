# Koffee Technical Plan

## Overview

Koffee (`net.sarpegilmez.koffee`) is a pure QML KDE Plasma 6 applet that exposes one-click manual keep-awake toggling with zero popup UI and native System Tray relevance switching.

## Architecture

- **Package Root:** `package/` (directly installable via `kpackagetool6 -t Plasma/Applet -i package` and zippable into `net.sarpegilmez.koffee.plasmoid`).
- **Backend Binding:** `org.kde.plasma.private.batterymonitor` (`InhibitionControl`), provided by `powerdevil`.
  - Reads `isManuallyInhibited`, `requestedInhibitions` (filtering each item's `behaviors` list for `"idle"` vs `"sleep"`), and `isManuallyInhibitedError`.
  - **Three Decoupled Modes** (persisted via `package/contents/config/main.xml` and selectable from `Plasmoid.contextualActions` with an exclusive `PlasmaCore.ActionGroup`):
    - `screen` ("Keep Screen On", default): watches `"idle"` app inhibitions; manual toggle runs `contents/scripts/inhibit-helper.py` to hold `org.freedesktop.ScreenSaver.Inhibit` + `PolicyAgent.AddInhibition(4)`.
    - `sleep` ("Inhibit Sleep"): watches `"sleep"` app inhibitions; manual toggle runs `contents/scripts/inhibit-helper.py` to hold `org.freedesktop.PowerManagement.Inhibit.Inhibit` + `PolicyAgent.AddInhibition(1)`.
    - `both` ("Inhibit Sleep and Keep Screen On"): watches both `"idle"` and `"sleep"`; manual toggle invokes `InhibitionControl.inhibit()` / `uninhibit()` natively.
- **No-Popup Representation:**
  - Sets `preferredRepresentation: fullRepresentation` so Plasma's `org.kde.plasma.systemtray` skips popup expansion (`if (applet && applet.preferredRepresentation == applet.fullRepresentation) return;`).
  - Routes `MouseArea.onClicked`, keyboard activation (`Space`/`Return`/`Enter`), System Tray overflow label clicks, and Plasma global shortcuts through `Plasmoid.activated()`.
- **System Tray Visibility (`Plasmoid.status`):**
  - `PlasmaCore.Types.ActiveStatus` when `manuallyInhibited || hasInhibition || activeAppInhibitions.length > 0`.
  - `PlasmaCore.Types.PassiveStatus` otherwise (hidden in the System Tray overflow menu under "Shown when relevant").
- **Iconography:**
  - Three 22x22 Breeze-style symbolic SVG icons (`koffee-idle.svg`, `koffee-active.svg`, `koffee-app.svg`) rendered through `Kirigami.Icon` with `isMask: true` so they follow the active Plasma theme and Wayland fractional scaling.

## Packaging & Distribution

- `scripts/package.sh`: Builds `dist/net.sarpegilmez.koffee.plasmoid` (ZIP archive with `metadata.json` and `contents/` at root).
- `scripts/install.sh`: Supports both local checkout installation and remote one-line installation (latest GitHub Release `.plasmoid` with fallback to `main` tarball).
- `scripts/uninstall.sh`: Removes the applet via `kpackagetool6`.
- `.github/workflows/ci.yml`: Validates `metadata.json`, lints shell scripts, builds and verifies the `.plasmoid` archive.
- `.github/workflows/release.yml`: Builds and publishes `net.sarpegilmez.koffee.plasmoid` and `SHA256SUMS.txt` on `v*` tags with auto-generated release notes.

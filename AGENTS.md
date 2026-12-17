# Koffee (`net.sarpegilmez.koffee`) - Agent Notes

## Overview

Minimal KDE Plasma 6 System Tray applet for one-click manual keep-awake toggling with automatic "Shown when relevant" visibility.

- **Plugin ID:** `net.sarpegilmez.koffee`
- **Repository:** `https://github.com/Segilmez06/koffee`
- **Docs & Roadmap:** [docs/HOW_IT_WORKS.md](docs/HOW_IT_WORKS.md), [docs/DEVELOPMENT.md](docs/DEVELOPMENT.md), [docs/PLAN.md](docs/PLAN.md), [docs/TODO.md](docs/TODO.md), [docs/PROGRESS.md](docs/PROGRESS.md)

## Module Map

- `package/metadata.json` - Plasma 6 applet metadata (`X-Plasma-NotificationArea: true`, `X-Plasma-API-Minimum-Version: 6.0`).
- `package/contents/config/main.xml` - Persistent applet config (`mode`: `screen` | `sleep` | `both`, default `screen`).
- `package/contents/ui/main.qml` - Complete QML applet (`PlasmoidItem`, `InhibitionControl`, 3-mode right-click `Plasmoid.contextualActions`, decoupled behavior filtering, no-popup `fullRepresentation`, `Plasmoid.status` binding).
- `package/contents/scripts/inhibit-helper.py` - Lightweight D-Bus inhibition holder for decoupled `screen` (`ScreenSaver` + `PolicyAgent` bit `4`) and `sleep` (`PowerManagement.Inhibit` + `PolicyAgent` bit `1`) manual holds.
- `package/contents/icons/` - Symbolic 22x22 SVG icons (`koffee-idle.svg`, `koffee-active.svg`, `koffee-app.svg`).
- `scripts/package.sh` - Builds `dist/net.sarpegilmez.koffee.plasmoid`.
- `scripts/install.sh` - Local or one-line remote install/upgrade via `kpackagetool6`.
- `scripts/uninstall.sh` - Removes `net.sarpegilmez.koffee` via `kpackagetool6`.
- `.github/workflows/ci.yml` - Metadata validation, `shellcheck`, and `.plasmoid` verification.
- `.github/workflows/release.yml` - Tag-triggered (`v*`) `.plasmoid` + `SHA256SUMS.txt` release.

## Verified Plasma 6 APIs (Plasma 6.8.4 / `powerdevil`)

- `import org.kde.plasma.private.batterymonitor as BatteryMonitor`
  - `InhibitionControl`:
    - Properties: `isManuallyInhibited`, `hasInhibition`, `requestedInhibitions`, `isManuallyInhibitedError`, `isSilent`
    - Methods: `inhibit(reason: string)`, `uninhibit()`, `setInhibitionAllowed(appName, reason, allowed)`
    - `RequestedInhibition` fields: `appName`, `prettyName`, `icon`, `reason`, `behaviors`, `active`, `allowed`
- System Tray no-popup behavior: setting `preferredRepresentation: fullRepresentation` causes `org.kde.plasma.systemtray` to skip popup activation (`if (applet && applet.preferredRepresentation == applet.fullRepresentation) return;`).

## Build & Validation Commands

- Package `.plasmoid`: `./scripts/package.sh`
- Lint QML: `/usr/lib/qt6/bin/qmllint -I /usr/lib/qt6/qml package/contents/ui/main.qml`
- Lint shell scripts: `shellcheck scripts/*.sh`
- Local install/upgrade: `./scripts/install.sh`
- Isolated Wayland test: run `plasmawindowed` inside an isolated `dbus-run-session` + `kwin_wayland --virtual --no-global-shortcuts --no-kactivities --no-lockscreen` sandbox (with masked `org.freedesktop.portal.Documents`).

## Progress Log

Tracked in [docs/PROGRESS.md](docs/PROGRESS.md).

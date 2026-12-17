# Koffee

A minimal, one-click keep-awake applet for KDE Plasma 6 (`net.sarpegilmez.koffee`).

Koffee removes the extra clicks required by the Power and Battery popup. It has no popup window: clicking the icon toggles manual sleep and screen-lock inhibition directly through Plasma's native `powerdevil` backend.

## Modes (Right-Click Menu)

Right-click the Koffee icon to switch between three decoupled modes (persisted across sessions):

| Mode | App Blocks Watched (Panel Relevance) | Manual Click Toggle |
| :--- | :--- | :--- |
| **Keep Screen On** *(default)* | Screen-off / idle blocks (`idle`) only | Prevents screen dimming, blanking, and locking (`org.freedesktop.ScreenSaver` + `ChangeScreenSettings`) |
| **Inhibit Sleep** | Sleep / suspend blocks (`sleep`) only | Prevents system sleep (`org.freedesktop.PowerManagement.Inhibit` + `InterruptSession`) |
| **Inhibit Sleep and Keep Screen On** | Both screen-off (`idle`) and sleep (`sleep`) blocks | Prevents both via Plasma's native `InhibitionControl` (synced with Power and Battery) |

Switching modes while manual inhibition is active transfers the active hold to the newly selected mode automatically.

## How It Works

Koffee integrates with the KDE Plasma System Tray using the **Shown when relevant** (`PassiveStatus` / `ActiveStatus`) visibility model:

| System State | Icon State | System Tray Position | Click Action |
| :--- | :--- | :--- | :--- |
| Normal (no matching blocks) | Outline cup | Hidden in overflow menu | Enables manual block for the active mode and moves icon to the panel |
| App blocking (matching active mode) | Outline cup with steam | Visible on panel | Enables manual block (stays on panel) |
| Manual block active | Filled accent cup with steam | Visible on panel | Disables manual block and returns to overflow menu |
| Both manual and app blocks active | Filled accent cup with steam | Visible on panel | Toggles manual block on or off (stays on panel while app block persists) |

- Hover over the icon to see the active mode, manual status, and any matching applications currently blocking power saving.
- Application-requested blocks remain managed by the official KDE **Power and Battery** applet.
- You can also assign a global keyboard shortcut to Koffee in Plasma's widget settings.

## Requirements

- KDE Plasma 6 (`plasmashell >= 6.0`, `kpackagetool6`)
- `powerdevil` (provides `org.kde.plasma.private.batterymonitor`)
- `python3` with `dbus-python` or `PyGObject` (`gi.repository.Gio`) for decoupled `Keep Screen On` / `Inhibit Sleep` holds

## Installation

### Option 1: One-Line Install Command

Run this command in your terminal (works in `bash` and `fish`):

```sh
curl -fsSL https://raw.githubusercontent.com/Segilmez06/koffee/main/scripts/install.sh | bash
```

> **Note:** While the repository is private, use Option 2 or Option 3. Once the repository is public and a release is published, the one-line command downloads the latest `.plasmoid` package automatically.

### Option 2: Import the `.plasmoid` File Directly

1. Download `net.sarpegilmez.koffee.plasmoid` from the [Releases](https://github.com/Segilmez06/koffee/releases) page (or build it locally with `./scripts/package.sh`).
2. Install it via KDE Plasma's GUI or from the terminal:
   - **GUI:** Right-click the desktop or panel -> **Enter Edit Mode** -> **Add or Manage Widgets** -> **Get New...** -> **Install Widget From Local File...** -> select `net.sarpegilmez.koffee.plasmoid`.
   - **CLI:**
     ```sh
     kpackagetool6 -t Plasma/Applet -i net.sarpegilmez.koffee.plasmoid
     ```

### Option 3: Install From Source

```sh
git clone https://github.com/Segilmez06/koffee.git
cd koffee
./scripts/install.sh
```

## Enabling in the System Tray

After installation:

1. Right-click the **System Tray** arrow -> **Configure System Tray...**
2. Open the **Entries** tab and locate **Koffee**.
3. Set its visibility to **Shown when relevant** (default).

If Koffee does not appear in the entries list right away, restart Plasma Shell or log out and back in:

```sh
systemctl --user restart plasma-plasmashell.service
```

## Building the `.plasmoid` Archive

To package `net.sarpegilmez.koffee.plasmoid` into `dist/`:

```sh
./scripts/package.sh
```

## Uninstalling

```sh
./scripts/uninstall.sh
```

Or directly via `kpackagetool6`:

```sh
kpackagetool6 -t Plasma/Applet -r net.sarpegilmez.koffee
```

## License

Licensed under the [GPL-3.0-or-later](LICENSE) license.

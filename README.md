# Koffee

A minimal, one-click keep-awake applet for KDE Plasma 6 (`net.sarpegilmez.koffee`).

Koffee removes the extra clicks required by the Power and Battery popup. It has no popup window: clicking the icon toggles manual sleep and screen-lock inhibition directly through Plasma's native `powerdevil` backend.

## How It Works

Koffee integrates with the KDE Plasma System Tray using the **Shown when relevant** (`PassiveStatus` / `ActiveStatus`) visibility model:

| System State | Icon State | System Tray Position | Click Action |
| :--- | :--- | :--- | :--- |
| Normal (no blocks) | Outline cup | Hidden in overflow menu | Enables manual keep-awake and moves icon to the panel |
| App blocking sleep | Outline cup with steam | Visible on panel | Enables manual keep-awake (stays on panel) |
| Manual keep-awake active | Filled accent cup with steam | Visible on panel | Disables manual keep-awake and returns to overflow menu |
| Both manual and app blocks active | Filled accent cup with steam | Visible on panel | Toggles manual keep-awake on or off (stays on panel while app block persists) |

- Hover over the icon to see the current status and any applications currently blocking sleep.
- Application-requested sleep blocks remain managed by the official KDE **Power and Battery** applet.
- Because Koffee uses `org.kde.plasma.private.batterymonitor` (`InhibitionControl`), its manual keep-awake state stays in sync with Plasma's built-in Power and Battery toggle.
- You can also assign a global keyboard shortcut to Koffee in Plasma's widget settings.

## Requirements

- KDE Plasma 6 (`plasmashell >= 6.0`, `kpackagetool6`)
- `powerdevil` (provides `org.kde.plasma.private.batterymonitor`)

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

# How Koffee Works

Koffee integrates with the KDE Plasma 6 System Tray using the **Shown when relevant** (`PassiveStatus` / `ActiveStatus`) visibility model and Plasma's native `powerdevil` backend.

## Modes (Right-Click Menu)

Right-click the Koffee icon to switch between three decoupled modes. The selection is stored in Plasma applet configuration (`contents/config/main.xml`).

| Mode | App Blocks Watched (Panel Relevance) | Manual Click Toggle |
| :--- | :--- | :--- |
| **Keep Screen On** *(default)* | Screen-off / idle blocks (`idle`) only | Prevents screen dimming, blanking, and locking (`org.freedesktop.ScreenSaver` + `PolicyAgent` `ChangeScreenSettings`) |
| **Inhibit Sleep** | Sleep / suspend blocks (`sleep`) only | Prevents system sleep (`org.freedesktop.PowerManagement.Inhibit` + `PolicyAgent` `InterruptSession`) |
| **Inhibit Sleep and Keep Screen On** | Both screen-off (`idle`) and sleep (`sleep`) blocks | Prevents both via Plasma's native `InhibitionControl` (synced with Power and Battery) |

Switching modes while manual inhibition is active automatically transfers the active hold to the newly selected mode.

## Visibility & Click Behavior

| System State | Icon State | System Tray Position | Click Action |
| :--- | :--- | :--- | :--- |
| Normal (no matching blocks) | Outline cup | Hidden in overflow menu | Enables manual block for the active mode and moves icon to the panel |
| App blocking (matching active mode) | Outline cup with steam | Visible on panel | Enables manual block (stays on panel) |
| Manual block active | Filled accent cup with steam | Visible on panel | Disables manual block and returns to overflow menu |
| Both manual and app blocks active | Filled accent cup with steam | Visible on panel | Toggles manual block on or off (stays on panel while app block persists) |

- Hover over the icon to view the active mode, manual state, and any matching applications currently blocking power saving.
- Application-requested blocks remain managed by the official KDE **Power and Battery** applet.
- You can assign a global keyboard shortcut to Koffee in Plasma's widget settings (`Plasmoid.activated`).

## System Tray Setup

After a fresh install:

1. Right-click the **System Tray** arrow -> **Configure System Tray...**
2. Open the **Entries** tab and locate **Koffee**.
3. Keep its visibility set to **Shown when relevant** (default).

If Koffee does not appear in the entries list immediately, restart `plasmashell`:

```sh
systemctl --user restart plasma-plasmashell.service
```

## Requirements

- KDE Plasma 6 (`plasmashell >= 6.0`, `kpackagetool6`)
- `powerdevil` (provides `org.kde.plasma.private.batterymonitor`)
- `python3` with `dbus-python` or `PyGObject` (`gi.repository.Gio`) for decoupled **Keep Screen On** and **Inhibit Sleep** holds

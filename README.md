# Koffee

A minimal, one-click keep-awake applet for KDE Plasma 6 (`net.sarpegilmez.koffee`).

No popup window: click the tray icon to toggle keep-awake, and let it stay hidden in the System Tray overflow menu whenever nothing is blocking sleep or screen-off.

![Koffee tray states](docs/assets/states.png)

## Install

### One-line install / update

```sh
curl -fsSL https://raw.githubusercontent.com/Segilmez06/koffee/main/scripts/install.sh | bash
```

On updates, the script restarts `plasmashell` automatically.

### Direct `.plasmoid` download

Download [`net.sarpegilmez.koffee.plasmoid`](https://github.com/Segilmez06/koffee/releases/latest/download/net.sarpegilmez.koffee.plasmoid) from the [latest release](https://github.com/Segilmez06/koffee/releases/latest), then install it via:

- **KDE Plasma GUI:** Right-click panel -> **Enter Edit Mode** -> **Add or Manage Widgets** -> **Get New...** -> **Install Widget From Local File...**
- **Terminal:**
  ```sh
  kpackagetool6 -t Plasma/Applet -i net.sarpegilmez.koffee.plasmoid
  ```

## Usage

- **Left-click:** Toggles manual keep-awake (no popup).
- **Auto-visibility:** Stays hidden in the System Tray overflow menu when idle; moves to the panel automatically when manual keep-awake or a matching app inhibition is active.
- **Right-click:** Switch between three decoupled modes (persisted across sessions):
  - **Keep Screen On** *(default)*
  - **Inhibit Sleep**
  - **Inhibit Sleep and Keep Screen On**

<p align="center">
  <img src="docs/assets/context-menu.png" alt="Koffee right-click mode selector" width="460">
</p>

App-requested inhibitions stay managed by KDE's built-in **Power and Battery** applet.

## Uninstall

```sh
curl -fsSL https://raw.githubusercontent.com/Segilmez06/koffee/main/scripts/uninstall.sh | bash
```

## Documentation

- [How It Works & Modes](docs/HOW_IT_WORKS.md) - State matrix, decoupled `idle` vs `sleep` behavior, requirements, and System Tray setup
- [Development, Building & Uninstalling](docs/DEVELOPMENT.md) - Install from source, package `.plasmoid`, lint, and uninstall

## License

[GPL-3.0-or-later](LICENSE)

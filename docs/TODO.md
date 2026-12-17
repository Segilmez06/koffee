# Koffee Roadmap & TODO

## Completed (v0.1.0)

- [x] Core Plasma 6 QML applet (`net.sarpegilmez.koffee`) using `InhibitionControl`
- [x] Zero-popup one-click interaction (`preferredRepresentation: fullRepresentation` + `Plasmoid.activated`)
- [x] Automatic System Tray relevance (`PassiveStatus` when idle, `ActiveStatus` on matching manual or app inhibition)
- [x] Decoupled 3-mode right-click selector (`Keep Screen On`, `Inhibit Sleep`, `Inhibit Sleep and Keep Screen On`) with persistent KConfig
- [x] Breeze-style symbolic SVG icons (`ColorScheme-Text`) for idle, manual active, and app-blocked states
- [x] Packaging (`scripts/package.sh`), one-line installer with automatic `plasmashell` restart on update (`scripts/install.sh`), and uninstaller (`scripts/uninstall.sh`)
- [x] GitHub Actions CI validation and automatic `.plasmoid` release workflow
- [x] Concise README with screenshots and structured `docs/` documentation

## Future Ideas

- [ ] Optional KDE Store (Pling) submission

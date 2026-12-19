# Koffee Progress Log

- **2026-12-17:** Initial implementation of Koffee v0.1.0 (`net.sarpegilmez.koffee`) with `InhibitionControl` backend, symbolic SVG icons, packaging/install scripts, CI/CD workflows, documentation, QML/package verification, and private GitHub repo setup.
- **2026-12-17:** Decoupled screen-off (`idle`) and sleep (`sleep`) inhibitions with a 3-mode exclusive right-click context menu (`Keep Screen On`, `Inhibit Sleep`, `Inhibit Sleep and Keep Screen On`), persistent KConfig (`contents/config/main.xml`), behavior-filtered app detection, and `contents/scripts/inhibit-helper.py` for decoupled manual holds.
- **2026-12-17:** Added automatic `plasmashell` restart on update in `scripts/install.sh`, added KDE `ColorScheme-Text` styling to SVG icons, rendered Breeze Dark screenshots in `docs/assets/`, streamlined `README.md` with install-first layout, moved advanced documentation to `docs/HOW_IT_WORKS.md` and `docs/DEVELOPMENT.md`, and published `v0.1.0` via GitHub Actions.
- **2026-12-17:** Moved the progress log out of `AGENTS.md` into `docs/PROGRESS.md`.
- **2026-12-19:** Simplified hover tooltip to show concise state and deduplicated blocking app list, and added `scripts/test-block-screen.py` for testing screen-off (`idle`) inhibition.
- **2026-12-19:** Added `formatAppName()` in `main.qml` to turn raw executable paths (e.g. `/opt/brave-bin/brave`) into readable app names (`Brave`) when `KService` cannot resolve `prettyName`.

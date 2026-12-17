# Development, Building & Uninstalling

## Install From Source

```sh
git clone https://github.com/Segilmez06/koffee.git
cd koffee
./scripts/install.sh
```

Running `./scripts/install.sh` on an existing installation upgrades the applet and restarts `plasmashell` automatically.

## Build the `.plasmoid` Package

```sh
./scripts/package.sh
```

This creates `dist/net.sarpegilmez.koffee.plasmoid`.

## Validation & Linting

- Lint QML:
  ```sh
  /usr/lib/qt6/bin/qmllint -I /usr/lib/qt6/qml package/contents/ui/main.qml
  ```
- Lint shell scripts:
  ```sh
  shellcheck scripts/*.sh
  ```

## Releasing

Tagging and pushing a semantic version tag (`v*`) triggers [`.github/workflows/release.yml`](../.github/workflows/release.yml), which validates, builds `net.sarpegilmez.koffee.plasmoid` + `SHA256SUMS.txt`, and publishes a GitHub Release automatically:

```sh
git tag -a v0.1.0 -m "Release v0.1.0"
git push origin v0.1.0
```

## Uninstall

```sh
./scripts/uninstall.sh
```

Or directly with `kpackagetool6`:

```sh
kpackagetool6 -t Plasma/Applet -r net.sarpegilmez.koffee
```

#!/usr/bin/env bash
set -euo pipefail

PLASMOID_ID="net.sarpegilmez.koffee"
REPO="Segilmez06/koffee"
RELEASE_URL="https://github.com/${REPO}/releases/latest/download/${PLASMOID_ID}.plasmoid"
TARBALL_URL="https://github.com/${REPO}/archive/refs/heads/main.tar.gz"

RED='\033[0;31m'
GREEN='\033[0;32m'
CYAN='\033[0;36m'
RESET='\033[0m'

info()  { printf '%b[koffee]%b %s\n' "$CYAN" "$RESET" "$1"; }
ok()    { printf '%b[koffee]%b %s\n' "$GREEN" "$RESET" "$1"; }
error() { printf '%b[koffee]%b %s\n' "$RED" "$RESET" "$1" >&2; }

if ! command -v kpackagetool6 >/dev/null 2>&1; then
    error "kpackagetool6 was not found. Install KDE Plasma 6 (kpackage) and try again."
    exit 1
fi

IS_UPDATE=false

install_target() {
    local source_path="$1"
    if kpackagetool6 -t Plasma/Applet -s "$PLASMOID_ID" >/dev/null 2>&1; then
        IS_UPDATE=true
        info "Upgrading existing installation of $PLASMOID_ID..."
        kpackagetool6 -t Plasma/Applet -u "$source_path"
    else
        info "Installing $PLASMOID_ID..."
        kpackagetool6 -t Plasma/Applet -i "$source_path"
    fi
}

restart_plasmashell() {
    info "Restarting plasmashell to load updated applet..."
    if command -v systemctl >/dev/null 2>&1 && systemctl --user is-active --quiet plasma-plasmashell.service; then
        systemctl --user restart plasma-plasmashell.service
        ok "plasmashell restarted via systemd."
    elif command -v kquitapp6 >/dev/null 2>&1 && command -v kstart >/dev/null 2>&1; then
        kquitapp6 plasmashell >/dev/null 2>&1 || true
        kstart plasmashell >/dev/null 2>&1 &
        ok "plasmashell restarted."
    elif command -v plasmashell >/dev/null 2>&1 && pgrep -x plasmashell >/dev/null 2>&1; then
        nohup plasmashell --replace >/dev/null 2>&1 &
        ok "plasmashell restarted."
    else
        info "Could not detect a running plasmashell instance; restart it manually if needed."
    fi
}

# Check if running from a local repository checkout
SCRIPT_DIR=""
if [[ -n "${BASH_SOURCE[0]:-}" && -f "${BASH_SOURCE[0]}" ]]; then
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fi

if [[ -n "$SCRIPT_DIR" && -f "$SCRIPT_DIR/../package/metadata.json" ]]; then
    info "Installing from local checkout..."
    install_target "$SCRIPT_DIR/../package"
else
    if ! command -v curl >/dev/null 2>&1; then
        error "curl is required for remote installation."
        exit 1
    fi

    TMP_DIR="$(mktemp -d)"
    trap 'rm -rf "$TMP_DIR"' EXIT

    PLASMOID_FILE="$TMP_DIR/${PLASMOID_ID}.plasmoid"
    info "Downloading latest release package..."
    if curl -fsSL "$RELEASE_URL" -o "$PLASMOID_FILE" 2>/dev/null; then
        install_target "$PLASMOID_FILE"
    else
        info "No published release asset found; fetching main branch..."
        TARBALL="$TMP_DIR/koffee.tar.gz"
        curl -fsSL "$TARBALL_URL" -o "$TARBALL"
        tar -xzf "$TARBALL" -C "$TMP_DIR"
        EXTRACTED_PKG="$(find "$TMP_DIR" -maxdepth 2 -type d -name package | head -n 1)"
        if [[ -z "$EXTRACTED_PKG" || ! -f "$EXTRACTED_PKG/metadata.json" ]]; then
            error "Could not locate package/metadata.json in downloaded archive."
            exit 1
        fi
        install_target "$EXTRACTED_PKG"
    fi
fi

if [[ "$IS_UPDATE" == true ]]; then
    ok "Koffee ($PLASMOID_ID) updated successfully."
    restart_plasmashell
else
    ok "Koffee ($PLASMOID_ID) installed successfully."
    info "Enable it in System Tray Settings -> Entries -> Koffee (set to 'Shown when relevant')."
    info "If it does not appear immediately, restart plasmashell or log out and back in."
fi

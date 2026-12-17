#!/usr/bin/env bash
set -euo pipefail

PLASMOID_ID="net.sarpegilmez.koffee"

RED='\033[0;31m'
GREEN='\033[0;32m'
CYAN='\033[0;36m'
RESET='\033[0m'

info()  { printf '%b[koffee]%b %s\n' "$CYAN" "$RESET" "$1"; }
ok()    { printf '%b[koffee]%b %s\n' "$GREEN" "$RESET" "$1"; }
error() { printf '%b[koffee]%b %s\n' "$RED" "$RESET" "$1" >&2; }

if ! command -v kpackagetool6 >/dev/null 2>&1; then
    error "kpackagetool6 was not found."
    exit 1
fi

stop_helper() {
    local runtime_dir="${XDG_RUNTIME_DIR:-/tmp/koffee-$(id -u)}"
    local pid_file="${runtime_dir}/${PLASMOID_ID}.pid"
    if [[ -f "$pid_file" ]]; then
        local pid
        pid="$(tr -d '[:space:]' < "$pid_file" 2>/dev/null || true)"
        if [[ -n "$pid" ]] && kill -0 "$pid" 2>/dev/null; then
            info "Stopping active Koffee inhibition helper (PID $pid)..."
            kill -TERM "$pid" 2>/dev/null || true
        fi
        rm -f "$pid_file"
    fi
}

restart_plasmashell() {
    info "Restarting plasmashell..."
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

stop_helper

if kpackagetool6 -t Plasma/Applet -s "$PLASMOID_ID" >/dev/null 2>&1; then
    info "Removing $PLASMOID_ID..."
    kpackagetool6 -t Plasma/Applet -r "$PLASMOID_ID"
    ok "Koffee ($PLASMOID_ID) uninstalled successfully."
    restart_plasmashell
else
    info "$PLASMOID_ID is not installed."
fi

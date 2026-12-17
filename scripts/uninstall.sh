#!/usr/bin/env bash
set -euo pipefail

PLASMOID_ID="net.sarpegilmez.koffee"

if ! command -v kpackagetool6 >/dev/null 2>&1; then
    echo "Error: kpackagetool6 was not found." >&2
    exit 1
fi

if kpackagetool6 -t Plasma/Applet -s "$PLASMOID_ID" >/dev/null 2>&1; then
    kpackagetool6 -t Plasma/Applet -r "$PLASMOID_ID"
    echo "Removed $PLASMOID_ID."
else
    echo "$PLASMOID_ID is not installed."
fi

#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PKG_DIR="$REPO_ROOT/package"
DIST_DIR="$REPO_ROOT/dist"
PLASMOID_ID="net.sarpegilmez.koffee"
OUT_FILE="$DIST_DIR/${PLASMOID_ID}.plasmoid"

if [[ ! -f "$PKG_DIR/metadata.json" ]]; then
    echo "Error: $PKG_DIR/metadata.json not found." >&2
    exit 1
fi

mkdir -p "$DIST_DIR"
rm -f "$OUT_FILE"

if command -v zip >/dev/null 2>&1; then
    (cd "$PKG_DIR" && zip -rq "$OUT_FILE" . -x "*/__pycache__/*" "*.pyc")
else
    python3 - "$PKG_DIR" "$OUT_FILE" <<'PYEOF'
import os
import sys
import zipfile

pkg_dir, out_file = sys.argv[1], sys.argv[2]
with zipfile.ZipFile(out_file, "w", compression=zipfile.ZIP_DEFLATED) as zf:
    for root, dirs, files in os.walk(pkg_dir):
        dirs[:] = [d for d in sorted(dirs) if d != "__pycache__"]
        for fname in sorted(files):
            if fname.endswith(".pyc"):
                continue
            full_path = os.path.join(root, fname)
            rel_path = os.path.relpath(full_path, pkg_dir)
            zf.write(full_path, rel_path)
PYEOF
fi

echo "Packaged: $OUT_FILE"

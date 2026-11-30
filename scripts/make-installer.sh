#!/bin/bash
# ============================================================
#  scripts/make-installer.sh — build the single-file Linux installer
#
#  Regenerates install-temu-premiere.sh from the current src/ tree
#  and the version in package.json. Run this before every release
#  / tag push so each shipped version has its own 1-file installer:
#
#      ./scripts/make-installer.sh
#      git add install-temu-premiere.sh
#      git commit -m "chore: regenerate installer for vX.Y.Z"
#      git tag vX.Y.Z && git push --tags
#
#  The generated installer is fully self-contained (offline): it
#  embeds every src/ file, installs to ~/.local/share/temu-premiere,
#  creates ~/.local/bin/temu-premiere and an app-menu entry, then
#  launches the default browser. No Node, no GPU, no build step.
# ============================================================
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC="$ROOT/src"
PKG="$ROOT/package.json"
OUT="$ROOT/install-temu-premiere.sh"

if ! command -v base64 >/dev/null 2>&1; then
  echo "error: base64 is required (coreutils)" >&2
  exit 1
fi

# Read version from package.json without needing node.
VERSION=$(grep '"version"' "$PKG" | head -1 | sed -E 's/.*"version"[[:space:]]*:[[:space:]]*"([^"]+)".*/\1/')
if [ -z "$VERSION" ]; then
  echo "error: could not read version from $PKG" >&2
  exit 1
fi

APP_NAME="temu-premiere"

echo "==> Generating install-temu-premiere.sh (v${VERSION})"

# Deterministic file list (sorted) under src/
mapfile -t RELS < <(cd "$SRC" && find . -type f | sort)

{
  # ---------------- installer header ----------------
  cat <<INSTALLER_HEADER
#!/bin/bash
# ============================================================
#  Temu Premiere — Self-Installing Linux Installer
#  Version: ${VERSION}
#
#  IMPORTANT: If you downloaded this via the GitHub website it may
#  open in a text editor instead of running. To fix that:
#    Option A: chmod +x install-temu-premiere.sh && ./install-temu-premiere.sh
#    Option B: bash install-temu-premiere.sh        (no exec bit needed)
#
#  Then it installs to ~/.local/share/temu-premiere and launches the app.
#  Nothing else needed — works on 2GB RAM / Intel Celeron.
# ============================================================
set -euo pipefail

APP_NAME="${APP_NAME}"
APP_VERSION="${VERSION}"
APP_DIR="\$HOME/.local/share/\$APP_NAME"
BIN_DIR="\$HOME/.local/bin"
DESKTOP_DIR="\$HOME/.local/share/applications"

echo "==> Temu Premiere Installer v\${APP_VERSION}"
echo "==> Installing to \$APP_DIR"

mkdir -p "\$APP_DIR/css" "\$APP_DIR/js" "\$APP_DIR/assets" "\$BIN_DIR" "\$DESKTOP_DIR"

INSTALLER_HEADER

  # ---------------- embed each source file ----------------
  for rel in "${RELS[@]}"; do
    rel="${rel#./}"
    mime=$(file --mime-type -b "$SRC/$rel")
    case "$mime" in
      text/*|application/json|application/javascript|application/x-javascript)
        delim="EMBED_$(printf '%s' "$rel" | tr './' '__' | tr '[:lower:]' '[:upper:]')"
        echo "cat > \"\$APP_DIR/${rel}\" << '${delim}'"
        cat "$SRC/$rel"
        echo "${delim}"
        ;;
      *)
        # Binary (e.g. PNG icons): base64-embed and decode at install time.
        delim="EMBED_BIN_$(printf '%s' "$rel" | tr './' '__' | tr '[:lower:]' '[:upper:]')"
        echo "base64 -d << '${delim}' > \"\$APP_DIR/${rel}\""
        base64 -w 76 "$SRC/$rel"
        echo "${delim}"
        ;;
    esac
    echo ""
  done

  # ---------------- installer footer ----------------
  cat <<INSTALLER_FOOTER

# --- launcher (opens index.html in the default browser) ---
cat > "\$BIN_DIR/temu-premiere" << "LAUNCHER_EOF"
#!/bin/bash
# Launch Temu Premiere v${VERSION} in the default browser
APP_HTML="\$HOME/.local/share/${APP_NAME}/index.html"
if command -v xdg-open >/dev/null 2>&1; then
    xdg-open "\$APP_HTML"
elif command -v firefox >/dev/null 2>&1; then
    firefox "\$APP_HTML"
elif command -v google-chrome >/dev/null 2>&1; then
    google-chrome "\$APP_HTML"
elif command -v chromium-browser >/dev/null 2>&1; then
    chromium-browser "\$APP_HTML"
else
    echo "No web browser found. Open \$APP_HTML manually."
    exit 1
fi
LAUNCHER_EOF
chmod +x "\$BIN_DIR/temu-premiere"

# --- app-menu desktop entry ---
cat > "\$DESKTOP_DIR/temu-premiere.desktop" << "DESKTOP_EOF"
[Desktop Entry]
Name=Temu Premiere
Comment=Lightweight video editor for low-end hardware (2GB RAM, Celeron) v${VERSION}
Exec=\$HOME/.local/bin/temu-premiere
Icon=\$HOME/.local/share/${APP_NAME}/assets/icon-512.png
Terminal=false
Type=Application
Categories=AudioVideo;Video;
MimeType=video/mp4;video/webm;video/quicktime;
DESKTOP_EOF

if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database "\$DESKTOP_DIR" 2>/dev/null || true
fi

echo ""
echo "==> Installation complete!"
echo "==> Run:  temu-premiere"
echo "==> Or find \"Temu Premiere\" in your app menu"
echo ""

# Launch automatically
"\$BIN_DIR/temu-premiere" &
INSTALLER_FOOTER

} > "$OUT"

chmod +x "$OUT"
echo "==> Wrote $OUT"
echo "==> Next: git add install-temu-premiere.sh && git commit && git tag v${VERSION} && git push --tags"

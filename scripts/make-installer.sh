#!/bin/bash
# ============================================================
#  scripts/make-installer.sh — build the single-file Linux installer
#
#  Regenerates install-temu-premiere.sh from the version in
#  package.json. The generated installer downloads the AppImage
#  from the GitHub release and installs it properly (app menu
#  entry, bin symlink, launcher).
#
#      ./scripts/make-installer.sh
#      git add install-temu-premiere.sh
#      git commit -m "chore: regenerate installer for vX.Y.Z"
#      git tag vX.Y.Z && git push --tags
# ============================================================
set -eo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PKG="$ROOT/package.json"
OUT="$ROOT/install-temu-premiere.sh"
TPL="$ROOT/install-temu-premiere.sh.template"

APP_NAME="temu-premiere"
REPO="jmkoller21-blip/temu-abobe-premire"

# Read version from package.json without needing node.
VERSION=$(grep '"version"' "$PKG" | head -1 | sed -E 's/.*"version"[[:space:]]*:[[:space:]]*"([^"]+)".*/\1/')
if [ -z "$VERSION" ]; then
  echo "error: could not read version from $PKG" >&2
  exit 1
fi

APP_IMAGE_NAME="Temu.Premiere-${VERSION}.AppImage"
DOWNLOAD_URL="https://github.com/${REPO}/releases/download/v${VERSION}/${APP_IMAGE_NAME}"

echo "==> Generating install-temu-premiere.sh (v${VERSION})"

# Write template with placeholders (quoted heredoc = no expansion)
cat > "$TPL" << 'TEMPLATE_EOF'
#!/bin/bash
# ============================================================
#  Temu Premiere — Self-Installing Linux Installer
#  Version: ___VERSION___
#
#  One download, one run, fully installed:
#    chmod +x install-temu-premiere.sh
#    ./install-temu-premiere.sh
#
#  Or without chmod:
#    bash install-temu-premiere.sh
#
#  Installs the AppImage to ~/.local/share/temu-premiere/,
#  creates ~/.local/bin/temu-premiere launcher, and adds an
#  app-menu entry. Nothing else needed.
# ============================================================
set -euo pipefail

APP_NAME="___APP_NAME___"
APP_VERSION="___VERSION___"
APP_DIR="$HOME/.local/share/$APP_NAME"
BIN_DIR="$HOME/.local/bin"
DESKTOP_DIR="$HOME/.local/share/applications"
APP_IMAGE="$APP_DIR/Temu.Premiere-___VERSION___.AppImage"
DOWNLOAD_URL="___DOWNLOAD_URL___"

echo "==> Temu Premiere Installer v$APP_VERSION"
echo "==> Installing to $APP_DIR"

mkdir -p "$APP_DIR" "$BIN_DIR" "$DESKTOP_DIR"

# --- download the AppImage from the release ---
echo "==> Downloading Temu Premiere AppImage..."
if command -v curl >/dev/null 2>&1; then
  curl -L --fail --silent --show-error "$DOWNLOAD_URL" -o "$APP_IMAGE"
elif command -v wget >/dev/null 2>&1; then
  wget -q "$DOWNLOAD_URL" -O "$APP_IMAGE"
else
  echo "error: curl or wget is required to download the AppImage" >&2
  exit 1
fi

chmod +x "$APP_IMAGE"

# --- launcher script ---
cat > "$BIN_DIR/temu-premiere" << 'LAUNCHER_EOF'
#!/bin/bash
# Launch Temu Premiere AppImage
APP_IMAGE_DIR="$HOME/.local/share/temu-premiere"
APP_IMAGE=$(ls -1 "$APP_IMAGE_DIR"/Temu.Premiere-*.AppImage 2>/dev/null | sort -V | tail -1)
if [ -z "$APP_IMAGE" ] || [ ! -f "$APP_IMAGE" ]; then
    echo "Temu Premiere AppImage not found in $APP_IMAGE_DIR"
    exit 1
fi
exec "$APP_IMAGE" "$@"
LAUNCHER_EOF
chmod +x "$BIN_DIR/temu-premiere"

# --- app-menu desktop entry ---
cat > "$DESKTOP_DIR/temu-premiere.desktop" << 'DESKTOP_EOF'
[Desktop Entry]
Name=Temu Premiere
Comment=Lightweight video editor for low-end hardware (2GB RAM, Celeron)
Exec=$HOME/.local/bin/temu-premiere
Icon=$HOME/.local/share/temu-premiere/assets/icon-512.png
Terminal=false
Type=Application
Categories=AudioVideo;Video;
MimeType=video/mp4;video/webm;video/quicktime;
DESKTOP_EOF

if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database "$DESKTOP_DIR" 2>/dev/null || true
fi

echo ""
echo "==> Installation complete!"
echo "==> Run:  temu-premiere"
echo "==> Or find \"Temu Premiere\" in your app menu"
echo ""

# Launch automatically
"$BIN_DIR/temu-premiere" &
TEMPLATE_EOF

# Substitute placeholders with actual values
sed \
  -e "s/___VERSION___/$VERSION/g" \
  -e "s/___APP_NAME___/$APP_NAME/g" \
  -e "s|___DOWNLOAD_URL___|$DOWNLOAD_URL|g" \
  "$TPL" > "$OUT"

chmod +x "$OUT"
rm -f "$TPL"

echo "==> Wrote $OUT"
echo "==> Next: git add install-temu-premiere.sh && git commit && git tag v${VERSION} && git push --tags"

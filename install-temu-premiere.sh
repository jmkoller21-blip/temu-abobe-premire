#!/bin/bash
# ============================================================
#  Temu Premiere — Self-Installing Linux Installer
#  Version: 1.1.18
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

APP_NAME="temu-premiere"
APP_VERSION="1.1.18"
APP_DIR="$HOME/.local/share/$APP_NAME"
BIN_DIR="$HOME/.local/bin"
DESKTOP_DIR="$HOME/.local/share/applications"
APP_IMAGE="$APP_DIR/Temu.Premiere-1.1.18.AppImage"
DOWNLOAD_URL="https://github.com/jmkoller21-blip/temu-abobe-premire/releases/download/v1.1.18/Temu.Premiere-1.1.18.AppImage"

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
# Ensure a DBus session bus is available (fixes "org.freedesktop.DBus.Error.NoReply")
if [ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]; then
  if command -v dbus-launch >/dev/null 2>&1; then
    eval "$(dbus-launch --sh-syntax 2>/dev/null || true)"
    export DBUS_SESSION_BUS_ADDRESS
  fi
fi
APP_IMAGE_DIR="$HOME/.local/share/temu-premiere"
APP_IMAGE=$(ls -1 "$APP_IMAGE_DIR"/Temu.Premiere-*.AppImage 2>/dev/null | sort -V | tail -1)
if [ -z "$APP_IMAGE" ] || [ ! -f "$APP_IMAGE" ]; then
    echo "Temu Premiere AppImage not found in $APP_IMAGE_DIR"
    exit 1
fi
# --no-sandbox is needed for AppImages running in containers / low-end hardware
exec "$APP_IMAGE" --no-sandbox "$@"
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

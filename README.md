# Temu Premiere

Professional-style video editor rebuilt for low-end hardware — **2 GB RAM, Intel Celeron**.
Built with the [Replica skill pack](https://github.com/Jakeschincariol/replica-skill).

## Premiere-style interface
- **Source Monitor** — load clips, set In/Out points (I / O), play shuttle
- **Program Monitor** — playback preview with transport controls
- **Multi-track Timeline** — multiple video/audio tracks, Selection tool (V), Razor tool (C), drag to move, split at playhead (S)
- **Essential Graphics** — text overlays, position, scale, rotation, opacity
- **Lumetri Color** — exposure, contrast, highlights/shadows, saturation, temperature
- **Effects panel** — video/audio effects and transitions
- **Export** — H.264 / VP9, 720p / 1080p / 4K, In-to-Out or full sequence

## One-file Linux installer (download & run)

Get the single self-contained installer from the repo root:

```bash
wget https://github.com/jmkoller21-blip/temu-abobe-premire/raw/master/install-temu-premiere.sh
chmod +x install-temu-premiere.sh
./install-temu-premiere.sh
```

It installs to `~/.local/share/temu-premiere`, creates `~/.local/bin/temu-premiere`, adds an app-menu entry, and launches your default browser. Nothing else to install.

## Run from source (any browser)

```bash
python3 -m http.server 8080 --directory src
# open http://localhost:8080/index.html
```

No build step, no Node, no GPU required.

## Desktop installers (via GitHub Actions)

The release workflow builds:
- Linux: `.AppImage` + `.deb`
- Windows: NSIS `.exe`

Available on the [Releases](https://github.com/jmkoller21-blip/temu-abobe-premire/releases) page.

## Project layout
```
src/          # editor web app (HTML/CSS/JS, no build step)
install-temu-premiere.sh   # one-file self-contained Linux installer
electron/     # Electron wrapper (desktop app)
.github/      # release build workflow
replica/      # Replica skill recon map + feature matrix
```

MIT License.

# Temu Premiere

Professional-style video editor rebuilt for low-end hardware — **2 GB RAM, Intel Celeron**.
Built with the [Replica skill pack](https://github.com/Jakeschincariol/replica-skill).

## Premiere-style interface
- **Source Monitor** — load clips, set In/Out points (I/O), shuttle, step frame-by-frame
- **Program Monitor** — real video compositing playback with transport controls
- **Multi-track Timeline** — multiple V/A tracks, Selection tool (V), Razor tool (C), **drag clip edges to trim**, drag to move, split at playhead (S), snap
- **Essential Graphics** — text overlays with position, scale, rotation, opacity
- **Lumetri Color** — exposure, contrast, highlights/shadows, saturation, temperature/tint
- **Effects panel** — video/audio effects and transitions
- **Export** — H.264 / VP9, 720p / 1080p / 4K, In-to-Out or full sequence, real frame compositing

## One-file Linux installer (download & run — does everything by itself)

```bash
wget https://github.com/jmkoller21-blip/temu-abobe-premire/raw/master/install-temu-premiere.sh
chmod +x install-temu-premiere.sh
./install-temu-premiere.sh
```

Embeds the full editor, installs to `~/.local/share/temu-premiere`, creates `~/.local/bin/temu-premiere`, adds an app-menu entry, and launches your default browser. Nothing else to install.

## Run from source (any browser)

```bash
python3 -m http.server 8080 --directory src
# open http://localhost:8080/index.html
```

No build step, no Node, no GPU required.

## Desktop installers (via GitHub Actions)

The release workflow builds Linux AppImage/.deb + Windows NSIS .exe on tag push.
Available on the [Releases](https://github.com/jmkoller21-blip/temu-abobe-premire/releases) page.

## Project layout
```
src/                      # editor web app (HTML/CSS/JS, no build step)
install-temu-premiere.sh  # one-file self-contained Linux installer
electron/                 # Electron wrapper (desktop app)
.github/                  # release build workflow
replica/                  # Replica skill recon map + feature matrix
```

MIT License.

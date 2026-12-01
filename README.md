# Temu Premiere

Professional-style video editor rebuilt for low-end hardware — **2 GB RAM, Intel Celeron**.
Built with the [Replica skill pack](https://github.com/Jakeschincariol/replica-skill).

## Premiere-style interface
- **Source Monitor** — load clips, set In/Out points (I/O), shuttle, step frame-by-frame
- **Program Monitor** — real video compositing playback with transport controls
- **Multi-track Timeline** — multiple V/A tracks, Selection tool (V), Razor tool (C), drag clip edges to trim, drag to move, split at playhead (S), snap
- **Essential Graphics** — text overlays with position, scale, rotation, opacity
- **Lumetri Color** — exposure, contrast, saturation, temperature/tint, plus **three-way color wheels** (shadows/midtones/highlights) to fix dull, flat camera footage
- **Effects panel** — video/audio effects including **Chroma Key (green-screen background removal)**
- **Clip audio controls** — per-clip volume in the inspector
- **Keyframes** — add keyframes for animatable properties (foundation in v1.1.0)
- **Detachable panels** — click &#x2197; on any panel header to float/detach it to a separate screen
- **Beginner-friendly** — welcome dialog with quick-start guide, tooltips, clear labels
- **Export** — H.264 / VP9, 720p / 1080p / 4K, In-to-Out or full sequence, real frame compositing

## Run from source (any browser)

```bash
python3 -m http.server 8080 --directory src
# open http://localhost:8080/index.html
```

No build step, no Node, no GPU required.

## One-click install (recommended)

Every release ships a `.deb` package for true one-click installation:

1. Download `temu-premiere_X.Y.Z_amd64.deb` from the [Releases](https://github.com/jmkoller21-blip/temu-abobe-premire/releases) page
2. **Double-click** it — it opens your package manager (Software Center, GDebi, etc.)
3. Click **Install**
4. Open **"Temu Premiere"** from your app menu — done!

No terminal needed. That's it.

## One-file Linux installer (lightweight fallback)

Every release also ships a single self-contained `.sh` installer that embeds the full `src/` app. It works on 2GB RAM / Intel Celeron with no Node, no GPU, and no build step:

```bash
wget https://github.com/jmkoller21-blip/temu-abobe-premire/raw/master/install-temu-premiere.sh
chmod +x install-temu-premiere.sh
./install-temu-premiere.sh
```

Or run without chmod: `bash install-temu-premiere.sh`

It installs to `~/.local/share/temu-premiere`, creates `~/.local/bin/temu-premiere`
and an app-menu entry, then launches the default browser.

Note: because of Linux security, browser-downloaded `.sh` files lose their execute bit — you must `chmod +x` or run with `bash` after downloading.

### Releasing a new version

1. Bump `version` in `package.json` (e.g. `1.0.0` → `1.0.1`).
2. Regenerate the installer so it embeds that version's `src/` files:
   ```bash
   ./scripts/make-installer.sh
   ```
3. Commit, tag, and push:
   ```bash
   git add install-temu-premiere.sh package.json
   git commit -m "chore: regenerate installer for vX.Y.Z"
   git tag vX.Y.Z && git push --tags
   ```

The GitHub Actions release workflow (`.github/workflows/release.yml`)
still builds `.AppImage` + `.deb` (Linux) and NSIS `.exe` (Windows) on
tags and uploads them to the [Releases](https://github.com/jmkoller21-blip/temu-abobe-premire/releases) page.

## Project layout
```
src/          # editor web app (HTML/CSS/JS, no build step)
scripts/      # make-installer.sh — builds the 1-file Linux installer
install-temu-premiere.sh   # one-file self-contained Linux installer (generated)
electron/     # Electron wrapper (desktop app)
.github/      # release build workflow
replica/      # Replica skill recon map + feature matrix
```

MIT License.

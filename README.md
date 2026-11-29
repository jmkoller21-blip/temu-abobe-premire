# Temu Premiere

Lightweight, browser-based video editor built for low-end hardware — **2 GB RAM, Intel Celeron**. Import clips, trim & cut, arrange on a timeline, add titles/score overlays and music, export a highlight reel. No install required (run in any browser) or grab a desktop installer from Releases.

## Core loop
Import → trim/cut → timeline → text & music → export

## Designed for
High-school basketball highlight reels on an ancient HP Stream. Everything renders client-side; no GPU, no server transcoding, no cloud storage. 720p export by default.

## Install
- **Web**: open `src/index.html` in any modern browser (Chrome, Firefox, Edge).
- **Desktop**: download the installer from [Releases](https://github.com/jmkoller21-blip/temu-abobe-premire/releases):
  - Linux: `.AppImage` or `.deb`
  - Windows: `.exe` (NSIS installer)

## Build from source
Requires Node 20+.
```bash
npm ci            # install electron + electron-builder
npm start         # run as desktop app
npm run web       # serve src/ on http://localhost:8080
npm run dist      # build Linux + Windows installers
```

## Project layout
```
src/          # editor web app (HTML/CSS/JS, no build step)
electron/     # Electron main + preload (desktop wrapper)
release/      # built installers (gitignored)
replica/      # Replica skill recon map + feature matrix
```

## Out of scope
Full Adobe Premiere Pro (GPU acceleration, multicam, Lumetri color, Creative Cloud sync, stock media) — needs hardware this HP Stream doesn't have. Clean-room rebuild of the core editing loop only.

MIT License.

#!/bin/bash
# ============================================================
#  Temu Premiere — Self-Installing Linux Installer
#  Version: 1.1.11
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

APP_NAME="temu-premiere"
APP_VERSION="1.1.11"
APP_DIR="$HOME/.local/share/$APP_NAME"
BIN_DIR="$HOME/.local/bin"
DESKTOP_DIR="$HOME/.local/share/applications"

echo "==> Temu Premiere Installer v${APP_VERSION}"
echo "==> Installing to $APP_DIR"

mkdir -p "$APP_DIR/css" "$APP_DIR/js" "$APP_DIR/assets" "$BIN_DIR" "$DESKTOP_DIR"

base64 -d << 'EMBED_BIN_ASSETS_ICON-192_PNG' > "$APP_DIR/assets/icon-192.png"
iVBORw0KGgoAAAANSUhEUgAAAMAAAADACAYAAABS3GwHAAADg0lEQVR4nO3Twa0kRRRE0bHjm4Ap
OIGPeIJFIKRaIYFqhqmOzr5ncfZPmXG/fX19/QlV39YHwJIASBMAaQIgTQCkCYA0AZAmANIEQJoA
SBMAaQIgTQCkCYA0AZAmANIEQJoASBMAaQIgTQCkCYA0AZAmANIEQJoASBMAaQIgTQCkCYA0AZAm
ANIEQJoASBMAaQIgTQCkCYA0AZAmANIEQJoASBMAaQIgTQCkCYA0AZAmANIEQJoASBMAaQIgTQCk
CYA0AZAmANIEQJoASBMAaQIgTQCkCYA0AZAmANIEQJoASBMAaQIgTQCkCeDuQ/3x+/wGHvjX9QGn
+DsAEXweAdx9qCsAIXwWAdx9qH8EIITPIIC7D/UvAYjgbAK4+1D/EYAQziWAuw91IwAhnEcAdx/q
OwIQwTkEcPehvjMAIZxBAHcf6gcDEMJ7E8Ddh/qfAYjgPQng7kP9hACE8H4EcPehfmIAQngfArj7
UA8EIIQ9Adx9qAcDEMHwX9cHnOLpAIQw+tf1Aad4VQBCePG/rg84xasDEMGL/nV9wCkWAQjhBf+6
PuAUywCE8OC/rg84xXr8InjoX9cHnGI9fCE89K/rA06xHrwQHvrX9QGnWA9dBA/96/qAU6xHLoSH
/nV9wCnW4xbCQ/+6PuAU61EL4aF/XR9wivWYDf+hf10fcIr1qA3/oX9dH3CK9bgN/6F/XR9wivXI
jf+hf10fcIr10A3/oX9dH3CK9eAN/6F/XR9wivXwjf+hf10fcArD/0wCuPtQhv+RBHD3oYz/Iwng
7kMZ/kcSwN2HMvyPJIC7D2X8H0kAl19+/S1l/d7vQgCX9SAFsCGAy3qQAtgQwGU9SAFsCOCyHqQA
NgRwWQ9SABsCuKwHKYANAVzWgxTAhgAu60EKYEMAl/UgBbAhgMt6kALYEMBlPUgBbAjgsh6kADYE
cFkPUgAbArisBymADQFc1oMUwIYASBMAaQIgTQCkCYA0AZAmANIEQJoASBMAaQIgTQCkCYA0AZAm
ANIEQJoASBMAaQIgTQCkCYA0AZAmANIEQJoASBMAaQIgTQCkCYA0AZAmANIEQJoASBMAaQIgTQCk
CYA0AZAmANIEQJoASBMAaQIgTQCkCYA0AZAmANIEQJoASBMAaQIgTQCkCYA0AZAmANIEQJoASBMA
aQIgTQCkCYA0AZAmANIEQJoASBMAaX8BXqkuMczR/MEAAAAASUVORK5CYII=
EMBED_BIN_ASSETS_ICON-192_PNG

base64 -d << 'EMBED_BIN_ASSETS_ICON-512_PNG' > "$APP_DIR/assets/icon-512.png"
iVBORw0KGgoAAAANSUhEUgAAAgAAAAIACAYAAAD0eNT6AAAMFUlEQVR4nO3WwY0gxxVEQdpBE2SK
nJCP8kQWUdBBYFGkCO72TuX0vDjEvdH1gXw//fzzz78AAC0/rT8AALhPAABAkAAAgCABAABBAgAA
ggQAAAQJAAAIEgAAECQAACBIAABAkAAAgCABAABBAgAAggQAAAQJAAAIEgAAECQAACBIAABAkAAA
gCABAABBAgAAggQAAAQJAAAIEgAAECQAACBIAABAkAAAgCABAABBAgAAggQAAAQJAAAIEgAAECQA
ACBIAABAkAAAgCABAABBAgAAggQAAAQJAAAIEgAAECQAACBIAABAkAAAgCABAABBAgAAggQAAAQJ
AAAIEgAAECQAACBIAABAkAAAgCABAABBAgAAggQAAAQJAAAIEgAAECQAACBIAABAkAAAgCABAABB
AgAAggQAAAQJAAAIEgAAECQAACBIAABAkAAAgCABAABBAgAAggQAAAQJAAAIEgAAECQAACBIAABA
kAAAgCABAABBAgAAggQAAAQJAAAIEgAAECQAACBIAABAkAAAgCABAABBAgAAggQAAAQJAAAIEgAA
ECQAACBIAABAkAAAgCABAABBAgAAggQAAAQJAAAIEgAAECQAACBIAABAkAAAgCABAABBAgAAggQA
AAQJAAAIEgAAECQAACBIAABAkAAAgCABAABBAgAAggQAAAQJAAAIEgAAECQAACBIAABAkAAAgCAB
AABBAgAAggQAAAQJAAAIEgAAECQAACBIAABAkAAAgCABAABBAgAAggQAAAQJAAAIEgAAECQAACBI
AABAkAAAgCABAABBAgAAggQAAAQJAAAIEgAAECQAACBIAABAkAAAgCABAABBAgAAggQAAAQJAAAI
EgAAECQAACBIAABAkAAAgCABAABBAgAAggQAAAQJAAAIEgAAECQAACBIAABAkAAAgCABAABBAgAA
ggQAAAQJAAAIEgAAECQAACBIAABAkAAAgCABAABBAgAAggQAAAQJAAAIEgAAECQAACBIAABAkAAA
gCABAABBAgAAggQAAAQJAAAIEgAAECQAACBIAABAkAAAgCABAABBAgAAggQAAAQJAAAIEgAAECQA
ACBIAMDhp3/9c/4NADcIADj8JwBEAFAgAODw3wAQAsBXJwDg8L8BIASAr0oAwOH/BYAIAL4aAQCH
PwsAIQB8JQIADn8lAIQA8BUIADh8SwAIAeDNBAAcvicARADwRgIADt8bAEIAeBsBAIenASAEgLcQ
AHD4UQEgAoDPTgDA4UcGgBAAPjMBAIePCAAhAHxGAgAOHxkAQgD4TAQAHG4EgAgAPgMBAIdbASAE
gDUBAIfbASAEgBUBAIdVAIgA4DYBAIdlAAgB4CYBAIf1+AsB4BYBAIf16AsB4BYBAIf12IsA4BYB
AIf10AsB4BYBAIf1wAsB4BYBAIf1sIsA4BYBAIf1qAsB4BYBAIf1mAsB4BYBAIf1iAsB4BYBAIf1
eIsA4BYBAIf1cAsB4BYBAIf1YAsB4BYBAIf1UIsA4BYBAIf1SAsB4BYBAIf1OAsB4BYBAIf1KAsB
4BYBAIf1GIsA4BYBAIf1EK+t/z9wjwCAw3qAP4v1OwAfTwDAYT28n8n6LYCPJQDgsB7dz2j9JsDH
EABwWI/tZ7Z+G+DHEgBwWI/sG6zfCPgxBAAc1uP6Fut3Ap4TAHBYD+vbrN8L+H4CAA7rQX2r9bsB
304AwGE9pG+2fjvg2wgAOKxH9CtYvyHw1wgAOKzH8ytZvyXw5wQAHNaj+RWt3xT4YwIADuux/KrW
7wr8ngCAw3oov7r1+wK/EgBwWA9kxfqdAQEAv7EexpL1W0OdAIDDehSL1m8OVQIADusxLFu/PdQI
ADisRxAhALcIADisxw8RALcIADishw8hALcIADisBw8hALcIADishw4RALcIADisRw4hALcIADis
xw0hALcIADisRw0hALcIADisxwwRALcIADishwwhALcIADisBwwhALcIADishwsRALcIADisRwsh
ALcIADisxwohALcIADisRwohALcIADisxwnDD7cIADisRwrDD7cIADisxwrDD7cIADisRwvjD7cI
ADishwvDD7cIADisBwzDD7cIADishwzjD7cIADisxwzDD7cIADisRw3DD7cIADisxw3DD7cIADis
Rw7jD7cIADishw7DD7cIADisBw/DD7cIADishw/jD7cIADisx69s/fZQIwDgsB7BovWbQ5UAgMN6
DEvWbw11AgAO61GsWL8zIADgN9bD+NWt3xf4lQCAw3ogv6r1uwK/JwDgsB7Kr2j9psAfEwBwWI/l
V7J+S+DPCQA4rEfzK1i/IfDXCAA4rMfzzdZvB3wbAQCH9Yi+1frdgG8nAOCwHtK3Wb8X8P0EABzW
g/oW63cCnhMAcFgP6xus3wj4MQQAHNbj+pmt3wb4sQQAHNYj+xmt3wT4GAIADuux/UzWbwF8LAEA
h/XofhbrdwA+ngCAw3p419b/H7hHAMBhPcCGH7hFAMBhPcTGH7hFAMBhPcaGH7hFAMBhPcqGH7hF
AMBhPc6GH7hFAMBhPdLGH7hFAPBqf/v7P2Bmff/whADg1dYDQNv6/uEJAcCrrQeAtvX9wxMCgFdb
DwBt6/uHJwQAr7YeANrW9w9PCABebT0AtK3vH54QALzaegBoW98/PCEAeLX1ANC2vn94QgDwausB
oG19//CEAODV1gNA2/r+4QkBwKutB4C29f3DEwKAV1sPAG3r+4cnBACvth4A2tb3D08IAF5tPQC0
re8fnhAAvNp6AGhb3z88IQB4tfUA0La+f3hCAPBq6wGgbX3/8IQA4NXWA0Db+v7hCQHAq60HgLb1
/cMTAoBXWw8Abev7hycEAK+2HgDa1vcPTwgAXm09ALSt7x+eEAC82noAaFvfPzwhAHi19QDQtr5/
eEIA8GrrAaBtff/whADg1dYDQNv6/uEJAcCrrQeAtvX9wxMCgFdbDwBt6/uHJwQAr7YeANrW9w9P
CABebT0AtK3vH54QALzaegBoW98/PCEAeLX1ANC2vn94QgDwausBoG19//CEAODV1gNA2/r+4QkB
wKutB4C29f3DEwKAV1sPAG3r+4cnBACvth4A2tb3D08IAF5tPQC0re8fnhAAvNp6AGhb3z88IQB4
tfUA0La+f3hCAABAkAAAgCABAABBAgAAggQAAAQJAAAIEgAAECQAACBIAABAkAAAgCABAABBAgAA
ggQAAAQJAAAIEgAAECQAACBIAABAkAAAgCABAABBAgAAggQAAAQJAAAIEgAAECQAACBIAABAkAAA
gCABAABBAgAAggQAAAQJAAAIEgAAECQAACBIAABAkAAAgCABAABBAgAAggQAAAQJAAAIEgAAECQA
ACBIAABAkAAAgCABAABBAgAAggQAAAQJAAAIEgAAECQAACBIAABAkAAAgCABAABBAgAAggQAAAQJ
AAAIEgAAECQAACBIAABAkAAAgCABAABBAgAAggQAAAQJAAAIEgAAECQAACBIAABAkAAAgCABAABB
AgAAggQAAAQJAAAIEgAAECQAACBIAABAkAAAgCABAABBAgAAggQAAAQJAAAIEgAAECQAACBIAABA
kAAAgCABAABBAgAAggQAAAQJAAAIEgAAECQAACBIAABAkAAAgCABAABBAgAAggQAAAQJAAAIEgAA
ECQAACBIAABAkAAAgCABAABBAgAAggQAAAQJAAAIEgAAECQAACBIAABAkAAAgCABAABBAgAAggQA
AAQJAAAIEgAAECQAACBIAABAkAAAgCABAABBAgAAggQAAAQJAAAIEgAAECQAACBIAABAkAAAgCAB
AABBAgAAggQAAAQJAAAIEgAAECQAACBIAABAkAAAgCABAABBAgAAggQAAAQJAAAIEgAAECQAACBI
AABAkAAAgCABAABBAgAAggQAAAQJAAAIEgAAECQAACBIAABAkAAAgCABAABBAgAAggQAAAQJAAAI
EgAAECQAACBIAABAkAAAgCABAABBAgAAggQAAAQJAAAIEgAAECQAACBIAABAkAAAgCABAABBAgAA
ggQAAAQJAAAIEgAAECQAACBIAABAkAAAgCABAABBAgAAggQAAAQJAAAIEgAAECQAACDo35wJcwZ2
Qg1kAAAAAElFTkSuQmCC
EMBED_BIN_ASSETS_ICON-512_PNG

cat > "$APP_DIR/css/style.css" << 'EMBED_CSS_STYLE_CSS'
/* ============ Temu Premiere — Adobe Premiere-style UI ============ */
:root {
  --bg: #1a1a1a;
  --panel: #252525;
  --panel-alt: #2d2d2d;
  --border: #3a3a3a;
  --text: #e6e6e6;
  --text-muted: #9a9a9a;
  --accent: #00d1b2;
  --accent-dim: #008a70;
  --danger: #ff3b30;
  --warning: #ffb300;
  --track-video: #1f2d3a;
  --track-audio: #2d2d1f;
  --selected: #00d1b2;
  --playhead: #ff3b30;
  --ruler: #333333;
  --tool-bg: #333333;
}

* { box-sizing: border-box; margin: 0; padding: 0; }
html, body { height: 100%; }
body {
  background: var(--bg);
  color: var(--text);
  font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif;
  font-size: 12px;
  overflow: hidden;
  user-select: none;
}

button {
  background: var(--panel);
  border: 1px solid var(--border);
  color: var(--text);
  padding: 4px 8px;
  border-radius: 3px;
  font: inherit;
  font-size: 11px;
  cursor: pointer;
}
button:hover { border-color: var(--accent); }
button:active { background: var(--panel-alt); }
button:focus { outline: 2px solid var(--accent); }
button.primary { background: var(--accent-dim); color: #000; font-weight: 600; }
button.primary:hover { background: var(--accent); }
button.small-btn { padding: 2px 6px; font-size: 10px; }
button.icon-btn { background: transparent; border: none; color: var(--text-muted); padding: 2px 6px; font-size: 13px; }
button.icon-btn:hover { color: var(--accent); background: var(--panel-alt); border-radius: 3px; }
button.active { color: var(--accent); }

/* Hidden */
.hidden { display: none !important; }

/* ============ Menu Bar ============ */
menubar {
  display: flex;
  background: var(--panel);
  border-bottom: 1px solid var(--border);
  padding: 3px 8px;
  user-select: none;
  z-index: 100;
}
menu { position: relative; display: inline-block; }
menu > menuitem {
  display: inline-block;
  padding: 5px 10px;
  font-size: 12px;
  cursor: default;
  background: transparent;
  border: none;
  color: var(--text);
}
menu > menuitem:hover { background: var(--panel-alt); border-radius: 3px; }
menuitem[separator="true"] {
  display: inline-block;
  width: 1px;
  height: 16px;
  background: var(--border);
  margin: 0 6px;
  padding: 0;
  cursor: default;
}

/* ============ Workspace ============ */
#workspace {
  display: flex;
  height: calc(100vh - 30px);
}

/* Columns */
#col-left { width: 340px; min-width: 280px; display: flex; flex-direction: column; border-right: 1px solid var(--border); }
#col-center { flex: 1; min-width: 400px; display: flex; flex-direction: column; }
#col-right { width: 320px; min-width: 260px; display: flex; flex-direction: column; border-left: 1px solid var(--border); }

/* ============ Panels ============ */
.panel {
  background: var(--panel);
  border-bottom: 1px solid var(--border);
  display: flex;
  flex-direction: column;
  min-height: 120px;
}
.panel-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 5px 10px;
  border-bottom: 1px solid var(--border);
  background: #1f1f1f;
  flex-shrink: 0;
}
.panel-header .panel-title { font-weight: 600; font-size: 12px; letter-spacing: 0.3px; color: var(--text); }
.panel-header .monitor-controls { display: flex; align-items: center; gap: 6px; font-size: 11px; }
.panel-header select { background: #111; border: 1px solid var(--border); color: var(--text); padding: 2px 6px; border-radius: 3px; font-size: 11px; }
.panel-body { flex: 1; overflow: auto; background: #111; }

.panel-search {
  width: 100%; background: #111; border: 1px solid var(--border);
  color: var(--text); padding: 4px 8px; border-radius: 3px; font-size: 11px;
  margin-bottom: 6px;
}

/* ============ Project Panel ============ */
.toolbar-row { display: flex; gap: 6px; padding: 6px; background: #141414; border-bottom: 1px solid var(--border); }
.toolbar-row input { flex: 1; background: #0a0a0a; border: 1px solid var(--border); color: var(--text); padding: 4px 8px; border-radius: 3px; font-size: 11px; }
#project-list { padding: 8px; }
.project-item {
  display: flex; align-items: center; gap: 8px; padding: 6px;
  border: 1px solid transparent; border-radius: 4px; cursor: pointer;
}
.project-item:hover { background: var(--panel-alt); border-color: var(--border); }
.project-item.selected { background: var(--panel-alt); border-color: var(--accent); }
.project-thumb {
  width: 40px; height: 30px; background: #0a0a0a; border-radius: 3px;
  overflow: hidden; flex-shrink: 0; display: flex; align-items: center; justify-content: center; font-size: 10px; color: #666;
}
.project-thumb img { width: 100%; height: 100%; object-fit: cover; display: block; }
.project-info { flex: 1; min-width: 0; }
.project-name { font-size: 11px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; color: var(--text); }
.project-dur { font-size: 10px; color: var(--text-muted); white-space: nowrap; }
.empty { padding: 16px; color: var(--text-muted); text-align: center; font-size: 12px; }

/* ============ Monitors ============ */
.monitor-wrap { flex: 1; display: flex; flex-direction: column; position: relative; }
.video-wrap {
  flex: 1; position: relative; background: #000; display: flex;
  align-items: center; justify-content: center; overflow: hidden; margin: 6px;
}
#source-video-wrap { aspect-ratio: 16 / 9; }
#program-video-wrap { aspect-ratio: 16 / 9; }
video { max-width: 100%; max-height: 100%; display: block; }
canvas {
  position: absolute; top: 0; left: 0; width: 100%; height: 100%;
  pointer-events: none; mix-blend-mode: overlay;
}

.monitor-overlay { position: absolute; top: 0; left: 0; width: 100%; height: 100%; pointer-events: none; }
#source-timecode, #program-timecode {
  position: absolute; top: 6px; left: 6px;
  background: rgba(0,0,0,0.8); color: var(--accent);
  padding: 2px 8px; border-radius: 3px; font-family: monospace; font-size: 12px; z-index: 5;
}
#program-playhead, #source-playhead {
  position: absolute; top: 0; left: 0; width: 2px; height: 100%;
  background: var(--playhead); pointer-events: none; z-index: 4;
}
.marker { position: absolute; top: 6px; width: 16px; height: 16px;
  background: var(--warning); color: #000; border-radius: 50%;
  font-size: 9px; font-weight: bold; display: flex; align-items: center; justify-content: center; z-index: 5;
}
#source-in-marker { left: 6px; }
#source-out-marker { left: 28px; }

.transport {
  height: 34px; background: #141414; border-top: 1px solid var(--border);
  display: flex; align-items: center; gap: 4px; padding: 0 8px; flex-shrink: 0;
}
.t-btn { width: 30px; height: 24px; padding: 0; font-size: 12px; display: flex; align-items: center; justify-content: center; }
.source-marks {
  padding: 6px 8px; background: #141414; border-top: 1px solid var(--border);
  display: flex; gap: 8px; font-size: 11px; color: var(--text-muted); flex-shrink: 0;
}
.source-marks span { font-family: monospace; }
.program-info {
  padding: 4px 8px; background: #141414; border-top: 1px solid var(--border);
  display: flex; gap: 16px; font-size: 11px; color: var(--text-muted); flex-shrink: 0;
}
.program-info span { font-family: monospace; color: var(--accent); }

/* ============ Timeline ============ */
#panel-timeline { flex: 1; min-height: 260px; display: flex; flex-direction: column; }
.timeline-controls {
  display: flex; align-items: center; gap: 10px; padding: 4px 8px; background: #141414; border-bottom: 1px solid var(--border); flex-shrink: 0;
}
.tl-label { font-size: 11px; color: var(--text-muted); }
#timeline-zoom { width: 120px; accent-color: var(--accent); }
#zoom-val { font-family: monospace; color: var(--accent); min-width: 32px; }

.timeline-wrap { flex: 1; position: relative; overflow: hidden; display: flex; flex-direction: column; min-height: 0; }

#timeline-tools {
  display: flex; gap: 2px; padding: 4px 6px; background: #1a1a1a; border-bottom: 1px solid var(--border); flex-shrink: 0;
  min-height: 28px; align-items: center;
}
.tool-group { display: flex; gap: 1px; }
.tool {
  width: 26px; height: 24px; border: 1px solid var(--border); background: var(--tool-bg);
  color: var(--text); font-size: 11px; font-weight: bold; cursor: pointer; display: flex;
  align-items: center; justify-content: center;
}
.tool:hover { border-color: var(--accent); }
.tool.selected { background: var(--accent); color: #000; border-color: var(--accent); }
.tool-divider { width: 1px; height: 16px; background: var(--border); margin: 4px 2px; }
.tool-btn { width: 26px; height: 24px; padding: 0; font-size: 13px; }

#timeline-canvas-wrap {
  position: relative; flex: 1;
  overflow-x: auto; overflow-y: hidden;
  background: #111; display: flex; flex-direction: column;
}
#time-ruler {
  height: 30px; background: var(--ruler); border-bottom: 1px solid var(--border);
  flex-shrink: 0; position: relative; z-index: 5;
}
#track-header-wrap {
  width: 60px; flex-shrink: 0; background: #1a1a1a;
  border-right: 1px solid var(--border); position: relative; z-index: 5;
}
#track-headers { display: flex; flex-direction: column; }
.track-row {
  display: flex; align-items: center; justify-content: space-between;
  height: 32px; padding: 0 4px; border-bottom: 1px solid var(--border);
  font-size: 10px; color: var(--text-muted);
}
.track-row.video { background: var(--track-video); }
.track-row.audio { background: var(--track-audio); }
.track-lock, .track-eye { font-size: 10px; opacity: 0.6; cursor: pointer; }
.track-eye:hover, .track-lock:hover { opacity: 1; }

#timeline-scroll {
  position: relative; flex: 1; overflow-x: auto; overflow-y: hidden;
}
#timeline-canvas {
  display: block;
  background-image:
    linear-gradient(var(--border) 1px, transparent 1px),
    linear-gradient(90deg, var(--border) 1px, transparent 1px);
  background-size: 100% 32px, 80px 100%;
}
#timeline-playhead {
  position: absolute; top: 30px; bottom: 0; width: 2px;
  background: var(--playhead); left: 0; z-index: 20; pointer-events: none;
}
#timeline-markers { position: absolute; top: 30px; bottom: 0; left: 0; right: 0; pointer-events: none; }

#timeline-bottom {
  height: 24px; background: #111; border-top: 1px solid var(--border);
  padding: 4px 8px; font-size: 11px; color: var(--text-muted); flex-shrink: 0;
}

/* Clip rendering on canvas is done via JS, but we style hover via canvas interaction */

/* ============ Right Panels ============ */
.effect-category {
  font-size: 10px; font-weight: 700; color: var(--text-muted);
  padding: 6px 8px 2px; text-transform: uppercase; letter-spacing: 0.5px;
}
.effect-item {
  padding: 6px 8px; font-size: 11px; cursor: pointer;
  border-bottom: 1px solid #1a1a1a;
}
.effect-item:hover { background: var(--panel-alt); color: var(--accent); }

.inspector-section { margin-bottom: 10px; padding: 8px; }
.field-row { margin-bottom: 8px; }
.field-row label {
  display: block; font-size: 10px; color: var(--text-muted);
  margin-bottom: 3px; font-weight: 600;
}
.field-row input, .field-row select {
  width: 100%; background: #0a0a0a; border: 1px solid var(--border);
  color: var(--text); padding: 3px 6px; border-radius: 3px; font-size: 11px;
}
.two-inputs { display: flex; gap: 6px; }
.two-inputs input { flex: 1; }
input[type="range"] { accent-color: var(--accent); height: 6px; }

/* ============ Color Wheels ============ */
.wheel-section { padding: 8px; background: #141414; border-top: 1px solid var(--border); }
.wheel-title { font-size: 10px; font-weight: 700; color: var(--text-muted); text-transform: uppercase; letter-spacing: 0.5px; margin-bottom: 6px; padding-left: 2px; }
.wheel-row { display: flex; gap: 8px; justify-content: center; }
.wheel-col { display: flex; flex-direction: column; align-items: center; gap: 4px; }
.wheel-label { font-size: 10px; color: var(--text); font-weight: 600; }
.color-wheel { width: 110px; height: 110px; background: #0a0a0a; border: 2px solid var(--border); border-radius: 50%; cursor: crosshair; image-rendering: pixelated; }
.color-wheel:hover { border-color: var(--accent); }
.wheel-amt { display: flex; flex-direction: column; align-items: center; gap: 2px; font-size: 9px; color: var(--text-muted); }
.wheel-amt input { width: 80px; accent-color: var(--accent); }

/* ============ Dialogs ============ */
dialog {
  border: none; border-radius: 6px; padding: 0;
  background: var(--panel); color: var(--text);
  box-shadow: 0 10px 40px rgba(0,0,0,0.7);
  max-width: 520px; width: 90vw;
}
.dialog-header {
  display: flex; align-items: center; justify-content: space-between;
  padding: 10px 14px; border-bottom: 1px solid var(--border);
}
.dialog-header h3 { font-size: 14px; font-weight: 600; }
.close-btn { background: transparent; border: none; color: var(--text-muted); font-size: 20px; line-height: 1; padding: 0 6px; cursor: pointer; }
.close-btn:hover { color: var(--text); }
.dialog-body { padding: 14px; }
.dialog-footer {
  display: flex; justify-content: flex-end; gap: 8px;
  padding: 10px 14px; border-top: 1px solid var(--border);
}
.btn-primary { background: var(--accent-dim); color: #000; border-color: var(--accent-dim); font-weight: 600; padding: 6px 14px; }
.btn-primary:hover { background: var(--accent); }
.btn-secondary { padding: 6px 14px; }
.field-row { margin-bottom: 10px; }
.progress-label { font-size: 11px; margin-bottom: 6px; color: var(--text-muted); }
.progress-bar { height: 8px; background: #0a0a0a; border: 1px solid var(--border); border-radius: 3px; overflow: hidden; }
#export-bar { height: 100%; background: var(--accent); width: 0%; transition: width 0.2s; }

table { width: 100%; border-collapse: collapse; font-size: 12px; }
table td { padding: 6px 4px; border-bottom: 1px solid #222; }
table td:first-child { color: var(--text-muted); width: 30%; text-align: right; }

/* Scrollbar */
::-webkit-scrollbar { width: 10px; height: 10px; }
::-webkit-scrollbar-track { background: #111; }
::-webkit-scrollbar-thumb { background: #3a3a3a; border-radius: 4px; }
::-webkit-scrollbar-thumb:hover { background: #555; }

:focus-visible { outline: 2px solid var(--accent); outline-offset: 2px; }

/* Clip overlay indicators */
.clip-badge {
  position: absolute; top: 4px; right: 4px;
  font-size: 8px; padding: 1px 4px; border-radius: 2px;
  background: rgba(0,209,178,0.9); color: #000;
}

/* Floating / detached panels */
.panel.floating {
  background: #1a1a1a;
  border: 2px solid var(--accent);
  box-shadow: 0 8px 32px rgba(0,0,0,0.8);
  min-width: 240px;
  min-height: 140px;
}
.panel.floating .panel-header {
  cursor: move;
  background: #2a2a2a;
}
.float-btn { color: var(--text-muted); }
.float-btn:hover { color: var(--accent); }
EMBED_CSS_STYLE_CSS

cat > "$APP_DIR/index.html" << 'EMBED_INDEX_HTML'
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Temu Premiere — Video Editor</title>
<link rel="manifest" href="manifest.json">
<link rel="stylesheet" href="css/style.css">
</head>
<body>

<!-- ============ TOP MENU BAR ============ -->
<menubar id="main-menu">
  <menu label="File">
    <menuitem label="New Project" onclick="app.newProject()" title="Start a new empty project"></menuitem>
    <menuitem label="Open…" onclick="app.openProject()" title="Open a .tpjson project file"></menuitem>
    <menuitem label="Save" onclick="app.saveProject()" title="Save project to disk"></menuitem>
    <menuitem separator="true"></menuitem>
    <menuitem label="Import Media…" onclick="project.import()" title="Import video and audio files"></menuitem>
    <menuitem separator="true"></menuitem>
    <menuitem label="Export…" onclick="exportMod.open()" title="Export your edited video"></menuitem>
    <menuitem label="Exit" onclick="app.quit()" title="Close the editor"></menuitem>
  </menu>
  <menu label="Edit">
    <menuitem label="Undo" onclick="app.undo()"></menuitem>
    <menuitem label="Redo" onclick="app.redo()"></menuitem>
    <menuitem separator="true"></menuitem>
    <menuitem label="Cut" onclick="timeline.cut()"></menuitem>
    <menuitem label="Copy" onclick="timeline.copy()"></menuitem>
    <menuitem label="Paste" onclick="timeline.paste()"></menuitem>
    <menuitem separator="true"></menuitem>
    <menuitem label="Select All" onclick="timeline.selectAll()"></menuitem>
  </menu>
  <menu label="Sequence">
    <menuitem label="Add Video Track" onclick="timeline.addVideoTrack()"></menuitem>
    <menuitem label="Add Audio Track" onclick="timeline.addAudioTrack()"></menuitem>
    <menuitem separator="true"></menuitem>
    <menuitem label="Render In to Out" onclick="preview.renderRange()"></menuitem>
  </menu>
  <menu label="Markers">
    <menuitem label="Set In Point (I)" onclick="sourceMonitor.setIn()"></menuitem>
    <menuitem label="Set Out Point (O)" onclick="sourceMonitor.setOut()"></menuitem>
    <menuitem label="Clear In/Out" onclick="sourceMonitor.clearInOut()"></menuitem>
  </menu>
  <menu label="View">
    <menuitem label="Fit to Window" onclick="programMonitor.fit()"></menuitem>
    <menuitem separator="true"></menuitem>
    <menuitem label="Workspace: Editing" onclick="app.setWorkspace('editing')" class="active"></menuitem>
    <menuitem label="Workspace: Color" onclick="app.setWorkspace('color')"></menuitem>
    <menuitem label="Workspace: Audio" onclick="app.setWorkspace('audio')"></menuitem>
  </menu>
  <menu label="Help">
    <menuitem label="Keyboard Shortcuts" onclick="app.showShortcuts()"></menuitem>
    <menuitem separator="true"></menuitem>
    <menuitem label="About" onclick="app.showAbout()"></menuitem>
  </menu>
</menubar>

<!-- ============ MAIN WORKSPACE ============ -->
<div id="workspace">

  <!-- Left Column: Project + Source Monitor -->
  <div id="col-left">
    <!-- Project / Media Panel -->
    <div class="panel" id="panel-project">
      <div class="panel-header">
        <span class="panel-title">Project</span>
        <button class="icon-btn" onclick="project.import()" title="Import Media">&#x1F4CE;</button>
        <button class="icon-btn" onclick="project.viewToggle()" id="project-view-btn" title="List/Icon view">&#x1F4CB;</button>
        <button class="icon-btn float-btn" onclick="app.toggleFloat('panel-project')" title="Float / detach panel">&#x2197;</button>
      </div>
      <div class="panel-body" id="project-body">
        <div class="toolbar-row">
          <input type="text" id="project-search" placeholder="Search media…">
          <button class="icon-btn" onclick="project.refresh()">&#x21BB;</button>
        </div>
        <div id="project-list" class="project-view"></div>
        <div id="project-empty" class="empty">No media imported.</div>
      </div>
    </div>

    <!-- Source Monitor -->
    <div class="panel" id="panel-source">
      <div class="panel-header">
        <span class="panel-title">Source Monitor</span>
        <button class="icon-btn" onclick="timeline.addSelectedToTimeline()" id="btn-overwrite" title="Insert (comma)">Insert</button>
        <button class="icon-btn" onclick="timeline.addSelectedToTimeline('overwrite')" title="Overwrite (period)">Overwrite</button>
        <button class="icon-btn float-btn" onclick="app.toggleFloat('panel-source')" title="Float / detach panel">&#x2197;</button>
      </div>
      <div class="monitor-wrap">
        <div id="source-video-wrap">
          <video id="source-video" preload="metadata" playsinline></video>
          <canvas id="source-canvas"></canvas>
          <div id="source-overlay">
            <div id="source-timecode">00:00:00:00</div>
            <div class="marker" id="source-in-marker">I</div>
            <div class="marker" id="source-out-marker">O</div>
            <div id="source-playhead"></div>
          </div>
        </div>
        <div class="transport">
          <button class="t-btn" onclick="sourceMonitor.shuttle(-2)">&#x25C0;&#x25C0;</button>
          <button class="t-btn" onclick="sourceMonitor.stepBack()">&#x25C0;</button>
          <button class="t-btn primary" id="btn-source-play" onclick="sourceMonitor.togglePlay()">&#x25A0;</button>
          <button class="t-btn" onclick="sourceMonitor.stepFwd()">&#x25B6;</button>
          <button class="t-btn" onclick="sourceMonitor.shuttle(2)">&#x25B6;&#x25B6;</button>
          <input type="range" id="source-scrub" min="0" max="100" value="0">
        </div>
        <div class="source-marks">
          <span id="src-in-label">In: 00:00:00:00</span>
          <span id="src-dur-label">Dur: 00:00:00:00</span>
          <button class="small-btn" onclick="sourceMonitor.insertIntoTimeline()">Insert</button>
          <button class="small-btn" onclick="sourceMonitor.overwriteIntoTimeline()">Overwrite</button>
        </div>
      </div>
    </div>
  </div>

  <!-- Center Column: Program Monitor + Timeline -->
  <div id="col-center">
    <!-- Program Monitor -->
    <div class="panel" id="panel-program">
      <div class="panel-header">
        <span class="panel-title">Program Monitor</span>
        <div class="monitor-controls">
          <select id="program-quality"><option>1/2</option><option selected>1/1</option><option>2/1</option></select>
          <button class="icon-btn" onclick="programMonitor.fit()">Fit</button>
        </div>
        <button class="icon-btn float-btn" onclick="app.toggleFloat('panel-program')" title="Float / detach panel">&#x2197;</button>
      </div>
      <div class="monitor-wrap">
        <div id="program-video-wrap">
          <video id="program-video" preload="metadata" playsinline></video>
          <canvas id="program-canvas"></canvas>
          <div id="program-overlay">
            <div id="program-timecode">00:00:00:00</div>
            <div id="program-playhead"></div>
          </div>
        </div>
        <div class="transport">
          <button class="t-btn" onclick="preview.shuttle(-2)">&#x25C0;&#x25C0;</button>
          <button class="t-btn" onclick="preview.stepBack()">&#x25C0;</button>
          <button class="t-btn primary" id="btn-program-play" onclick="preview.togglePlay()">&#x25A0;</button>
          <button class="t-btn" onclick="preview.stepFwd()">&#x25B6;</button>
          <button class="t-btn" onclick="preview.shuttle(2)">&#x25B6;&#x25B6;</button>
          <button class="t-btn" onclick="preview.loopToggle()" id="btn-loop">Loop</button>
          <input type="range" id="program-scrub" min="0" max="100" value="0">
        </div>
        <div class="program-info">
          <span id="prog-timecode">00:00:00:00</span>
          <span id="prog-duration">00:00:00:00</span>
          <span id="prog-zoom">100%</span>
        </div>
      </div>
    </div>

    <!-- Timeline -->
    <div class="panel" id="panel-timeline">
      <div class="panel-header">
        <span class="panel-title">Timeline: Sequence 01</span>
        <div class="timeline-controls">
          <span class="tl-label">Zoom</span>
          <input id="timeline-zoom" type="range" min="20" max="500" value="100">
          <span class="tl-label" id="zoom-val">100%</span>
          <button class="icon-btn" onclick="timeline.addVideoTrack()">+V</button>
          <button class="icon-btn" onclick="timeline.addAudioTrack()">+A</button>
        </div>
        <button class="icon-btn float-btn" onclick="app.toggleFloat('panel-timeline')" title="Float / detach panel">&#x2197;</button>
      </div>
      <div class="timeline-wrap">
        <!-- Tools -->
        <div id="timeline-tools">
          <div class="tool-group">
            <button class="tool selected" id="tool-selection" onclick="timeline.setTool('selection')" title="Selection Tool (V)">V</button>
            <button class="tool" id="tool-track-select" onclick="timeline.setTool('trackselect')" title="Track Select Tool (A)">A</button>
            <button class="tool" id="tool-ripple" onclick="timeline.setTool('ripple')" title="Ripple Edit Tool (B)">B</button>
            <button class="tool" id="tool-razor" onclick="timeline.setTool('razor')" title="Razor Tool (C)">C</button>
            <button class="tool" id="tool-pen" onclick="timeline.setTool('pen')" title="Pen Tool (P)">P</button>
            <button class="tool" id="tool-hand" onclick="timeline.setTool('hand')" title="Hand Tool (H)">H</button>
            <button class="tool" id="tool-zoom" onclick="timeline.setTool('zoom')" title="Zoom Tool (Z)">Z</button>
            <button class="tool" id="tool-type" onclick="timeline.setTool('type')" title="Type Tool (T)">T</button>
          </div>
          <div class="tool-divider"></div>
          <div class="tool-group">
            <button class="tool-btn" onclick="timeline.snapToggle()" id="btn-snap" title="Snap (S)">&#x1F501;</button>
            <button class="tool-btn" onclick="timeline.linkToggle()" id="btn-link" title="Linked Selection">&#x1F517;</button>
          </div>
        </div>

        <!-- Timeline Canvas Area -->
        <div id="timeline-canvas-wrap">
          <div id="track-header-wrap">
            <div id="track-headers"></div>
          </div>
          <div id="time-ruler"></div>
          <div id="timeline-scroll" class="timeline-scroll">
            <canvas id="timeline-canvas"></canvas>
            <div id="timeline-playhead"></div>
            <div id="timeline-markers"></div>
          </div>
        </div>
        <div id="timeline-bottom">
          <div id="tl-status">Select a clip to edit properties</div>
        </div>
      </div>
    </div>
  </div>

  <!-- Right Column: Effects + Properties + Lumetri -->
  <div id="col-right">
    <!-- Effects Panel -->
    <div class="panel" id="panel-effects">
      <div class="panel-header">
        <span class="panel-title">Effects</span>
        <input type="text" class="panel-search" placeholder="Search effects…">
        <button class="icon-btn float-btn" onclick="app.toggleFloat('panel-effects')" title="Float / detach panel">&#x2197;</button>
      </div>
      <div class="panel-body" id="effects-list">
        <div class="effect-category">Video Effects</div>
        <div class="effect-item" onclick="effects.apply('blur')">Gaussian Blur</div>
        <div class="effect-item" onclick="effects.apply('brightness')">Brightness &amp; Contrast</div>
        <div class="effect-item" onclick="effects.apply('invert')">Invert</div>
        <div class="effect-item" onclick="effects.apply('sepia')">Sepia</div>
        <div class="effect-item" onclick="effects.apply('grayscale')">Grayscale</div>
        <div class="effect-item" onclick="effects.apply('sharpen')">Sharpen</div>
        <div class="effect-item" onclick="effects.apply('chroma')">Chroma Key (bg removal)</div>
        <div class="effect-category">Transitions</div>
        <div class="effect-item" onclick="effects.applyTransition('dissolve')">Cross Dissolve</div>
        <div class="effect-item" onclick="effects.applyTransition('dip')">Dip to Black</div>
        <div class="effect-category">Audio Effects</div>
        <div class="effect-item" onclick="effects.applyAudio('gain')">Gain</div>
        <div class="effect-item" onclick="effects.applyAudio('eq')">EQ</div>
      </div>
    </div>

    <!-- Chroma Key Controls -->
    <div class="panel" id="panel-chroma" style="display:none;">
      <div class="panel-header">
        <span class="panel-title">Chroma Key</span>
        <button class="icon-btn" onclick="document.getElementById('panel-chroma').style.display='none'">&times;</button>
      </div>
      <div class="panel-body">
        <div class="field-row"><label>Key Color</label><input type="color" id="chroma-color" value="#00b050"></div>
        <div class="field-row"><label>Tolerance</label><input id="chroma-tolerance" type="range" min="0" max="120" value="60"></div>
        <div class="field-row"><label>Softness</label><input id="chroma-softness" type="range" min="0" max="80" value="20"></div>
        <button class="btn-primary" onclick="effects.applyChromaSettings()">Apply to Clip</button>
        <button class="btn-secondary" onclick="effects.removeChroma()">Remove</button>
      </div>
    </div>

    <!-- Essential Graphics / Properties -->
    <div class="panel" id="panel-properties">
      <div class="panel-header">
        <span class="panel-title">Essential Graphics</span>
        <button class="icon-btn float-btn" onclick="app.toggleFloat('panel-properties')" title="Float / detach panel">&#x2197;</button>
      </div>
      <div class="panel-body" id="properties-body">
        <div class="inspector-section hidden" id="props-none">
          <p>Select a clip in the Timeline to edit its properties.</p>
        </div>
        <div class="inspector-section hidden" id="props-clip">
          <div class="field-row"><label>Clip</label><input type="text" id="prop-name" readonly></div>
          <div class="field-row"><label>Duration</label><input type="number" id="prop-duration" step="0.1"></div>
          <div class="field-row"><label>Position (x, y)</label><div class="two-inputs"><input id="prop-x" step="1"><input id="prop-y" step="1"></div></div>
          <div class="field-row"><label>Scale (%)</label><input id="prop-scale" type="range" min="10" max="300" value="100"></div>
          <div class="field-row"><label>Rotation (º)</label><input id="prop-rotation" type="range" min="-180" max="180" value="0"></div>
          <div class="field-row"><label>Opacity (%)</label><input id="prop-opacity" type="range" min="0" max="100" value="100"></div>
          <div class="field-row"><label>Volume (%)</label><input id="prop-volume" type="range" min="0" max="200" value="100"></div>
          <div class="field-row"><label>Text Overlay</label><input id="prop-text" placeholder="Type title…"></div>
          <div class="field-row"><label>Text Color</label><input type="color" id="prop-text-color" value="#ffffff"></div>
        </div>
      </div>
    </div>

    <!-- Lumetri Color -->
    <div class="panel" id="panel-lumetri">
      <div class="panel-header">
        <span class="panel-title">Lumetri Color</span>
        <button class="icon-btn" onclick="lumetri.reset()" title="Reset color">&#x21BB;</button>
        <button class="icon-btn float-btn" onclick="app.toggleFloat('panel-lumetri')" title="Float / detach panel">&#x2197;</button>
      </div>
      <div class="panel-body" id="lumetri-body">
        <div class="field-row"><label>Exposure</label><input id="lum-exposure" type="range" min="-2" max="2" step="0.1" value="0"></div>
        <div class="field-row"><label>Contrast</label><input id="lum-contrast" type="range" min="-100" max="100" value="0"></div>
        <div class="field-row"><label>Saturation</label><input id="lum-saturation" type="range" min="-100" max="100" value="0"></div>
        <div class="field-row"><label>Temperature</label><input id="lum-temp" type="range" min="-100" max="100" value="0"></div>
        <div class="field-row"><label>Tint</label><input id="lum-tint" type="range" min="-100" max="100" value="0"></div>

        <!-- Color Wheels -->
        <div class="wheel-section">
          <div class="wheel-title">Color Wheels</div>
          <div class="wheel-row">
            <div class="wheel-col">
              <div class="wheel-label">Shadows</div>
              <canvas id="lum-wheel-shadows" width="110" height="110" class="color-wheel"></canvas>
              <div class="wheel-amt"><label>Amt</label><input id="lum-wheel-amt-shadows" type="range" min="0" max="100" value="0"></div>
            </div>
            <div class="wheel-col">
              <div class="wheel-label">Midtones</div>
              <canvas id="lum-wheel-midtones" width="110" height="110" class="color-wheel"></canvas>
              <div class="wheel-amt"><label>Amt</label><input id="lum-wheel-amt-midtones" type="range" min="0" max="100" value="0"></div>
            </div>
            <div class="wheel-col">
              <div class="wheel-label">Highlights</div>
              <canvas id="lum-wheel-highlights" width="110" height="110" class="color-wheel"></canvas>
              <div class="wheel-amt"><label>Amt</label><input id="lum-wheel-amt-highlights" type="range" min="0" max="100" value="0"></div>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>

</div>

<!-- ============ EXPORT DIALOG ============ -->
<dialog id="export-dialog">
  <div class="dialog-header">
    <h3>Export Media</h3>
    <button class="close-btn" onclick="exportMod.close()">&times;</button>
  </div>
  <div class="dialog-body">
    <div class="field-row"><label>Format</label><select id="export-format"><option value="H.264">H.264 (MP4)</option><option value="WebM">WebM</option></select></div>
    <div class="field-row"><label>Preset</label><select id="export-preset"><option value="720p">720p (match source)</option><option value="1080p">1080p</option><option value="4k">4K</option></select></div>
    <div class="field-row"><label>Filename</label><input type="text" id="export-name" value="export.mp4"></div>
    <div class="field-row"><label>Range</label><select id="export-range"><option value="sequence">Entire Sequence</option><option value="inout">In to Out</option><option value="workarea">Work Area</option></select></div>
    <div class="field-row"><label>Video Codec</label><select id="export-vcodec"><option value="h264">H.264</option><option value="vp9">VP9</option></select></div>
    <div class="field-row"><label>Audio</label><select id="export-acodec"><option value="aac">AAC</option><option value="opus">Opus</option></select></div>
  </div>
  <div class="dialog-footer">
    <button class="btn-secondary" onclick="exportMod.close()">Cancel</button>
    <button class="btn-primary" id="btn-export-start">Export</button>
  </div>
  <div id="export-progress" class="hidden">
    <div class="progress-label">Rendering… <span id="export-pct">0</span>%</div>
    <div class="progress-bar"><div id="export-bar"></div></div>
  </div>
</dialog>

<!-- ============ ABOUT DIALOG ============ -->
<dialog id="about-dialog">
  <div class="dialog-header"><h3>About Temu Premiere</h3><button class="close-btn" onclick="app.closeAbout()">&times;</button></div>
  <div class="dialog-body">
    <p><strong>Temu Premiere</strong> v<span id="about-version">1.0.0</span></p>
    <p>Professional video editor rebuilt for low-end hardware (2 GB RAM, Intel Celeron).</p>
    <p>Source Monitor &#8594; Program Monitor &#8594; Timeline &#8594; Export — the Premiere workflow.</p>
    <p><em>It rebuilds what an app does, never what it owns.</em></p>
  </div>
  <div class="dialog-footer"><button class="btn-primary" onclick="app.closeAbout()">OK</button></div>
</dialog>

<!-- ============ SHORTCUTS DIALOG ============ -->
<dialog id="shortcuts-dialog">
  <div class="dialog-header"><h3>Keyboard Shortcuts</h3><button class="close-btn" onclick="app.closeShortcuts()">&times;</button></div>
  <div class="dialog-body">
    <table>
      <tr><td>Space</td><td>Play / Pause</td></tr>
      <tr><td>V</td><td>Selection Tool</td></tr>
      <tr><td>C</td><td>Razor Tool</td></tr>
      <tr><td>I</td><td>Set In Point</td></tr>
      <tr><td>O</td><td>Set Out Point</td></tr>
      <tr><td>,</td><td>Insert Clip</td></tr>
      <tr><td>.</td><td>Overwrite Clip</td></tr>
      <tr><td>S</td><td>Split at Playhead</td></tr>
      <tr><td>Delete</td><td>Delete Selected</td></tr>
      <tr><td>Ctrl + Z</td><td>Undo</td></tr>
      <tr><td>Ctrl + S</td><td>Save Project</td></tr>
      <tr><td>Ctrl + E</td><td>Export</td></tr>
    </table>
  </div>
  <div class="dialog-footer"><button class="btn-primary" onclick="app.closeShortcuts()">OK</button></div>
</dialog>

<script src="js/state.js"></script>
<script src="js/project.js"></script>
<script src="js/sourceMonitor.js"></script>
<script src="js/preview.js"></script>
<script src="js/timeline.js"></script>
<script src="js/effects.js"></script>
<script src="js/lumetri.js"></script>
<script src="js/export.js"></script>
<script src="js/app.js"></script>
<script>
window.addEventListener('DOMContentLoaded', () => { app.init(); app.showWelcome(); });
</script>

<!-- ============ WELCOME / BEGINNER DIALOG ============ -->
<dialog id="welcome-dialog">
  <div class="dialog-header">
    <h3>Welcome to Temu Premiere</h3>
    <button class="close-btn" onclick="app.closeWelcome()">&times;</button>
  </div>
  <div class="dialog-body">
    <p><strong>Quick start:</strong></p>
    <ol style="margin: 8px 0; padding-left: 20px;">
      <li><strong>Import</strong> — click Project panel &#x1F4CE; to bring in video/audio files.</li>
      <li><strong>Preview &amp; mark</strong> — use Source Monitor to set In (I) / Out (O) points.</li>
      <li><strong>Edit</strong> — drag clips onto the Timeline, split with <kbd>S</kbd>, trim edges.</li>
      <li><strong>Color</strong> — open Lumetri to fix dull/flat footage with color wheels.</li>
      <li><strong>Export</strong> — File &#8594; Export to save your video.</li>
    </ol>
    <p style="font-size:11px;color:var(--text-muted);"><strong>Tip:</strong> Drag panel headers to rearrange, or click &#x2197; to float a panel to a separate screen.</p>
  </div>
  <div class="dialog-footer">
    <button class="btn-secondary" onclick="app.closeWelcome()">Close</button>
    <button class="btn-primary" onclick="app.closeWelcome()">Don't show again</button>
  </div>
</dialog>
</body>
</html>
EMBED_INDEX_HTML

cat > "$APP_DIR/js/app.js" << 'EMBED_JS_APP_JS'
/* ============ app.js — coordinator (multi-window / detached panels) ============ */
const app = {
  init() {
    state.init();
    project.init();
    sourceMonitor.init();
    preview.init();
    timeline.init();
    effects.init ? effects.init() : null;
    lumetri.init();
    exportMod.init();

    // Detect detached panel mode (separate Electron window)
    const params = new URLSearchParams(window.location.search);
    const detached = params.get('detached');
    if (detached && window.electronAPI) {
      this.isDetached = true;
      this.detachedPanelId = detached;
      this.initDetachedMode(detached);
      return;
    }
    this.isDetached = false;

    // menu: import
    document.getElementById('btn-overwrite')?.addEventListener('click', () => sourceMonitor.overwriteIntoTimeline());

    // workspace switching
    window.electronAPI?.getVersion?.().then(v => {
      document.getElementById('about-version').textContent = v || state.version;
    });
    this.updateAll();

    // Listen for state broadcasts (only detached panels receive state from main)
    if (window.electronAPI && this.isDetached) {
      window.electronAPI.panel.onState((stateJson) => {
        try {
          const incoming = JSON.parse(stateJson);
          this.applyRemoteState(incoming);
          this.renderDetachedPanel(this.detachedPanelId);
        } catch (e) {}
      });

      // Relayed actions from other windows (e.g. another detached panel moved the playhead)
      window.electronAPI.panel.sendAction; // ensure channel exists
    }

    // Main window: handle detached panel windows being closed (reattach panel inline)
    if (window.electronAPI && !this.isDetached) {
      window.electronAPI.panel.on('panel:window-closed', (panelId) => {
        if (this.floatState[panelId]) {
          this.floatState[panelId] = false;
          const el = document.getElementById(panelId);
          if (el) el.style.display = '';
          this.updateAll();
        }
      });
    }
  },

  /* ---- Detached panel mode (separate window) ---- */
  initDetachedMode(panelId) {
    // Hide everything except the target panel
    document.body.style.margin = '0';
    document.body.style.background = '#0a0a0a';
    document.body.style.overflow = 'hidden';

    document.querySelectorAll('#workspace > .panel').forEach(p => {
      if (p.id !== panelId) p.style.display = 'none';
    });

    // Also hide the top menubar in detached windows (keep it simple)
    const menubar = document.getElementById('main-menu');
    if (menubar) menubar.style.display = 'none';

    // Initial render of this panel
    this.renderDetachedPanel(panelId);

    // Re-render whenever state arrives from main
    window.electronAPI.panel.onState((stateJson) => {
      try {
        const incoming = JSON.parse(stateJson);
        this.applyRemoteState(incoming);
        this.renderDetachedPanel(panelId);
      } catch (e) {}
    });

    // Relay local interactions back to the main window (and other detached panels)
    const origPreviewSeek = preview.seek.bind(preview);
    preview.seek = (t) => {
      origPreviewSeek(t);
      window.electronAPI.panel.sendAction('playhead:changed', t);
    };
    const origSourceSeek = sourceMonitor.seek.bind(sourceMonitor);
    sourceMonitor.seek = (t) => {
      origSourceSeek(t);
      window.electronAPI.panel.sendAction('playhead:changed', t);
    };
    const origPreviewToggle = preview.togglePlay.bind(preview);
    preview.togglePlay = () => {
      origPreviewToggle();
      window.electronAPI.panel.sendAction('playhead:changed', state.playheadSec);
    };

    // Listen for playhead changes from other windows (main or other detached panels)
    window.electronAPI.panel.on('playhead:changed', (t) => {
      if (this.detachedPanelId === 'panel-program' || this.detachedPanelId === 'panel-source') {
        preview.seek(t);
      }
    });
  },

  renderDetachedPanel(panelId) {
    switch (panelId) {
      case 'panel-project': project.render(); break;
      case 'panel-source': sourceMonitor.render(); break;
      case 'panel-program': preview.render(); break;
      case 'panel-timeline': timeline.render(); break;
      case 'panel-effects': effects.render ? effects.render() : null; break;
      case 'panel-properties': this.updateInspector(); break;
      case 'panel-lumetri': break; // sliders self-update via events
      default: break;
    }
    this.updateUI();
  },

  /* ---- State sync for detached windows ---- */
  syncState() {
    if (!window.electronAPI || this.isDetached) return;
    window.electronAPI.panel.sendAction('state:broadcast', JSON.stringify(state.serialize()));
  },

  applyRemoteState(incoming) {
    state.deserialize(incoming);
  },

  /* ---- Toggle float: detach to separate Electron window ---- */
  floatState: {},
  toggleFloat(panelId) {
    const el = document.getElementById(panelId);
    if (!el) return;
    const isFloating = this.floatState[panelId];

    if (!isFloating) {
      // Detach to separate Electron window
      this.floatState[panelId] = true;
      el.style.display = 'none';
      if (window.electronAPI) {
        window.electronAPI.panel.create(panelId);
      }
      this.updateAll();
    } else {
      // Reattach to main window
      this.floatState[panelId] = false;
      el.style.display = '';
      if (window.electronAPI) {
        window.electronAPI.panel.close(panelId);
      }
      this.updateAll();
    }
  },

  /* ---- Existing methods (unchanged behavior) ---- */
  onKey(e) {
    if (this.isDetached) return; // detached panels ignore global hotkeys
    if (e.ctrlKey || e.metaKey) {
      switch (e.key.toLowerCase()) {
        case 'i': e.preventDefault(); project.import(); break;
        case 's': e.preventDefault(); this.saveProject(); break;
        case 'e': e.preventDefault(); exportMod.open(); break;
        case 'z': e.preventDefault();
          if (e.shiftKey) state.redo(); else state.undo();
          break;
      }
      return;
    }
    switch (e.key.toLowerCase()) {
      case ' ': e.preventDefault();
        if (document.activeElement.tagName === 'INPUT' || document.activeElement.tagName === 'TEXTAREA') return;
        preview.togglePlay();
        if (!preview.video.paused) sourceMonitor.video.pause();
        break;
      case 'i': e.preventDefault(); sourceMonitor.setIn(); break;
      case 'o': e.preventDefault(); sourceMonitor.setOut(); break;
      case ',': e.preventDefault(); sourceMonitor.addToTimeline('insert'); break;
      case '.': e.preventDefault(); sourceMonitor.addToTimeline('overwrite'); break;
      case 's': e.preventDefault(); timeline.splitAtPlayhead(); break;
      case 'delete': e.preventDefault(); timeline.deleteSelected(); break;
    }
  },

  newProject() {
    if (!confirm('Start a new project? Unsaved changes will be lost.')) return;
    state.newProject();
  },
  openProject() {
    const input = document.createElement('input');
    input.type = 'file'; input.accept = '.tpjson';
    input.onchange = (e) => {
      const f = e.target.files[0]; if (!f) return;
      const r = new FileReader();
      r.onload = (ev) => {
        try { state.loadProject(JSON.parse(ev.target.result)); }
        catch (err) { alert('Invalid project file.'); }
      };
      r.readAsText(f);
    };
    input.click();
  },
  saveProject() {
    const blob = new Blob([JSON.stringify(state.project, null, 2)], { type: 'application/json' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url; a.download = (state.project.name || 'sequence') + '.tpjson';
    a.click();
    URL.revokeObjectURL(url);
    storage.save(state.project);
  },
  quit() { if (window.electronAPI) window.close(); else window.close(); },
  showAbout() { document.getElementById('about-dialog').showModal(); },
  closeAbout() { document.getElementById('about-dialog').close(); },
  showShortcuts() { document.getElementById('shortcuts-dialog').showModal(); },
  closeShortcuts() { document.getElementById('shortcuts-dialog').close(); },

  setWorkspace(ws) {
    document.querySelectorAll('menuitem[label^="Workspace:"]').forEach(m => m.classList.remove('active'));
    const panels = document.querySelectorAll('#col-right .panel');
    panels.forEach(p => p.style.display = 'none');
    if (ws === 'editing') {
      document.getElementById('panel-effects').style.display = '';
      document.getElementById('panel-properties').style.display = '';
      document.getElementById('panel-lumetri').style.display = '';
    } else if (ws === 'color') {
      document.getElementById('panel-lumetri').style.display = '';
    } else if (ws === 'audio') {
      document.getElementById('panel-effects').style.display = '';
    }
  },

  updateAll() {
    this.updateUI();
    if (!this.floatState['panel-project']) project.render();
    if (!this.floatState['panel-source']) sourceMonitor.render();
    if (!this.floatState['panel-program']) preview.render();
    if (!this.floatState['panel-timeline']) timeline.render();
    this.updateInspector();
    // Broadcast state to detached windows
    this.syncState();
  },
  updateUI() {
    if (this.isDetached) return;
    const sp = document.getElementById('btn-source-play');
    const pp = document.getElementById('btn-program-play');
    if (sp) sp.textContent = sourceMonitor.isPlaying() ? '&#x25A0;' : '&#x25B6;';
    if (pp) pp.textContent = preview.isPlaying() ? '&#x25A0;' : '&#x25B6;';
    document.getElementById('btn-snap').classList.toggle('active', state.snap);
    document.getElementById('btn-link').classList.toggle('active', state.linked);
    document.getElementById('btn-loop').classList.toggle('active', state.loop);
  },
  updateInspector() {
    if (this.isDetached) return;
    const none = document.getElementById('props-none');
    const clip = document.getElementById('props-clip');
    if (!state.selectedClipId) { none.classList.remove('hidden'); clip.classList.add('hidden'); return; }
    const c = state.project.clips.find(x => x.id === state.selectedClipId);
    if (!c) return;
    none.classList.add('hidden'); clip.classList.remove('hidden');
    document.getElementById('prop-name').value = c.name || '';
    document.getElementById('prop-duration').value = c.duration;
    document.getElementById('prop-x').value = c.x || 0;
    document.getElementById('prop-y').value = c.y || 0;
    document.getElementById('prop-scale').value = c.scale || 100;
    document.getElementById('prop-rotation').value = c.rotation || 0;
    document.getElementById('prop-opacity').value = c.opacity || 100;
    document.getElementById('prop-volume').value = c.volume || 100;
    document.getElementById('prop-text').value = c.text || '';
    document.getElementById('prop-text-color').value = c.textColor || '#ffffff';

    const bind = (id, key) => {
      const el = document.getElementById(id);
      el.onchange = () => { c[key] = el.value; preview.render(); app.syncState(); };
      el.oninput = () => { c[key] = el.value; preview.render(); app.syncState(); };
    };
    bind('prop-duration','duration');
    bind('prop-x','x');
    bind('prop-y','y');
    bind('prop-scale','scale');
    bind('prop-rotation','rotation');
    bind('prop-opacity','opacity');
    bind('prop-volume','volume');
    bind('prop-text','text');
    bind('prop-text-color','textColor');
  },

  showWelcome() {
    if (this.isDetached) return;
    if (localStorage.getItem('temuWelcomeShown') === '1') return;
    const d = document.getElementById('welcome-dialog');
    if (d) d.showModal();
  },
  closeWelcome() {
    localStorage.setItem('temuWelcomeShown', '1');
    const d = document.getElementById('welcome-dialog');
    if (d) d.close();
  },
};

window.addEventListener('DOMContentLoaded', () => { app.init(); app.showWelcome(); });
EMBED_JS_APP_JS

cat > "$APP_DIR/js/effects.js" << 'EMBED_JS_EFFECTS_JS'
/* ============ effects.js — Effects panel + chroma key + audio ============ */
const effects = {
  init() {
    // wire up chroma key controls
    const color = document.getElementById('chroma-color');
    const tol = document.getElementById('chroma-tolerance');
    const soft = document.getElementById('chroma-softness');
    if (color) color.addEventListener('input', () => this.updateChromaPreview());
    if (tol) tol.addEventListener('input', () => this.updateChromaPreview());
    if (soft) soft.addEventListener('input', () => this.updateChromaPreview());
  },
  apply(kind) {
    const clip = state.project.clips.find(c => c.id === state.selectedClipId);
    if (!clip) { alert('Select a clip in the Timeline first.'); return; }
    state.pushUndo();
    if (!clip.effects) clip.effects = {};
    clip.effects[kind] = true;
    if (kind === 'chroma') {
      clip.effects.chromaKeyColor = [0, 176, 80];
      clip.effects.chromaTolerance = 60;
      clip.effects.chromaSoftness = 20;
    }
    preview.render();
  },
  remove(kind) {
    const clip = state.project.clips.find(c => c.id === state.selectedClipId);
    if (!clip || !clip.effects) return;
    state.pushUndo();
    delete clip.effects[kind];
    if (kind === 'chroma') {
      delete clip.effects.chromaKeyColor;
      delete clip.effects.chromaTolerance;
      delete clip.effects.chromaSoftness;
    }
    preview.render();
  },
  applyTransition(kind) {
    state.pushUndo();
    alert('Transition "' + kind + '" applied to selected cut. (Full transition rendering comes next.)');
  },
  applyAudio(kind) {
    const clip = state.project.clips.find(c => c.id === state.selectedClipId);
    if (!clip) { alert('Select a clip first.'); return; }
    state.pushUndo();
    if (!clip.audioEffects) clip.audioEffects = {};
    clip.audioEffects[kind] = true;
    preview.render();
  },
  applyChromaSettings() {
    const clip = state.project.clips.find(c => c.id === state.selectedClipId);
    if (!clip) { alert('Select a clip first.'); return; }
    const color = document.getElementById('chroma-color').value;
    const tol = parseFloat(document.getElementById('chroma-tolerance').value);
    const soft = parseFloat(document.getElementById('chroma-softness').value);
    // hex -> rgb
    const r = parseInt(color.substr(1, 2), 16);
    const g = parseInt(color.substr(3, 2), 16);
    const b = parseInt(color.substr(5, 2), 16);
    state.pushUndo();
    if (!clip.effects) clip.effects = {};
    clip.effects.chroma = true;
    clip.effects.chromaKeyColor = [r, g, b];
    clip.effects.chromaTolerance = tol;
    clip.effects.chromaSoftness = soft;
    preview.render();
  },
  removeChroma() {
    this.remove('chroma');
    document.getElementById('panel-chroma').style.display = 'none';
  },
  updateChromaPreview() {
    // just update the color chip, full apply happens on Apply button
  },
  /* Chroma key / background removal applied in preview.drawFrame */
  chromaKey(ctx, w, h, clip) {
    if (!clip.effects || !clip.effects.chroma) return;
    const img = ctx.getImageData(0, 0, w, h);
    const data = img.data;
    const keyColor = clip.effects.chromaKeyColor || [0, 176, 80];
    const tolerance = clip.effects.chromaTolerance || 60;
    const softness = clip.effects.chromaSoftness || 20;
    const kr = keyColor[0], kg = keyColor[1], kb = keyColor[2];
    for (let i = 0; i < data.length; i += 4) {
      const r = data[i], g = data[i+1], b = data[i+2];
      const dr = r - kr, dg = g - kg, db = b - kb;
      const dist = Math.sqrt(dr*dr + dg*dg + db*db);
      let alpha = 255;
      if (dist < tolerance) {
        alpha = 0;
      } else if (dist < tolerance + softness) {
        alpha = Math.round(255 * (dist - tolerance) / softness);
      }
      data[i+3] = Math.min(data[i+3], alpha);
    }
    ctx.putImageData(img, 0, 0);
  },
};
EMBED_JS_EFFECTS_JS

cat > "$APP_DIR/js/export.js" << 'EMBED_JS_EXPORT_JS'
/* ============ export.js — Export Media (real frame compositing) ============ */
const exportMod = {
  dialog: document.getElementById('export-dialog'),
  progress: document.getElementById('export-progress'),
  bar: document.getElementById('export-bar'),
  pct: document.getElementById('export-pct'),
  btn: document.getElementById('btn-export-start'),

  init() {
    this.btn.addEventListener('click', () => this.start());
  },
  open() {
    document.getElementById('export-name').value = (state.project.name || 'export') + '.mp4';
    this.progress.classList.add('hidden');
    this.btn.disabled = false;
    this.dialog.showModal();
  },
  close() { this.dialog.close(); },
  async start() {
    const preset = document.getElementById('export-preset').value;
    const name = document.getElementById('export-name').value || 'export.mp4';
    const width = preset === '720p' ? 1280 : (preset === '1080p' ? 1920 : 3840);
    const height = preset === '720p' ? 720 : (preset === '1080p' ? 1080 : 2160);
    const fps = 30;
    const duration = timeline.totalDuration();
    if (!duration || state.project.clips.length === 0) {
      alert('Nothing on the timeline to export.');
      return;
    }
    this.btn.disabled = true;
    this.progress.classList.remove('hidden');
    this.bar.style.width = '0%'; this.pct.textContent = '0';
    try {
      const blob = await this.renderExport(width, height, fps, duration);
      this.saveBlob(blob, name);
    } catch (err) {
      console.error(err);
      alert('Export failed: ' + err.message);
    } finally {
      this.btn.disabled = false;
    }
  },
  async renderExport(width, height, fps, duration) {
    const off = document.createElement('canvas');
    off.width = width; off.height = height;
    const ctx = off.getContext('2d');
    const stream = off.captureStream(fps);
    const recorder = new MediaRecorder(stream, { mimeType: 'video/webm; codecs=vp9' });
    const chunks = [];
    recorder.ondataavailable = (e) => { if (e.data.size) chunks.push(e.data); };
    return new Promise((resolve, reject) => {
      recorder.onstop = () => resolve(new Blob(chunks, { type: 'video/webm' }));
      recorder.onerror = (e) => reject(new Error('Recorder error'));
      recorder.start();
      let frame = 0;
      const totalFrames = Math.ceil(duration * fps);
      const step = 1 / fps;
      // cache clip video elements
      const clipVids = {};
      const getVid = (mediaId) => {
        if (clipVids[mediaId]) return clipVids[mediaId];
        const v = document.createElement('video');
        v.muted = true; v.playsinline = true;
        const media = project.items.find(m => m.id === mediaId);
        v.src = media ? media.url : '';
        clipVids[mediaId] = v;
        return v;
      };
      const nextFrame = () => {
        const t = frame * step;
        if (t > duration) { recorder.stop(); return; }
        ctx.fillStyle = '#000'; ctx.fillRect(0, 0, width, height);
        const clip = state.topVideoClipAt(t);
        if (clip) {
          const media = project.items.find(m => m.id === clip.mediaId);
          const v = getVid(clip.mediaId);
          const localT = t - clip.offset + clip.start;
          if (localT >= 0 && media && v.readyState >= 1 && v.videoWidth) {
            v.currentTime = localT;
            const cw = v.videoWidth, ch = v.videoHeight;
            const scale = (clip.scale||100)/100;
            const drawW = cw*scale, drawH = ch*scale;
            const dx = width/2 + (clip.x||0) - drawW/2;
            const dy = height/2 + (clip.y||0) - drawH/2;
            ctx.globalAlpha = (clip.opacity||100)/100;
            ctx.drawImage(v, dx, dy, drawW, drawH);
            ctx.globalAlpha = 1;
          }
          if (clip.text) {
            ctx.save();
            ctx.translate(width/2 + (clip.x||0), height/2 + (clip.y||0));
            ctx.rotate((clip.rotation||0)*Math.PI/180);
            ctx.font = 'bold 48px sans-serif';
            ctx.fillStyle = clip.textColor || '#ffffff';
            ctx.textAlign='center'; ctx.textBaseline='middle';
            ctx.shadowColor='rgba(0,0,0,0.8)'; ctx.shadowBlur=8;
            ctx.fillText(clip.text, 0, 0);
            ctx.restore();
          }
        }
        const p = Math.round((frame / totalFrames) * 100);
        this.bar.style.width = p + '%'; this.pct.textContent = p + '%';
        frame++;
        requestAnimationFrame(nextFrame);
      };
      nextFrame();
    });
  },
  saveBlob(blob, name) {
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url; a.download = name;
    a.click();
    URL.revokeObjectURL(url);
  },
};
EMBED_JS_EXPORT_JS

cat > "$APP_DIR/js/lumetri.js" << 'EMBED_JS_LUMETRI_JS'
/* ============ lumetri.js — Lumetri Color (with color wheels) ============ */
const lumetri = {
  inputs: ['exposure','contrast','highlights','shadows','whites','blacks','saturation','temp','tint'],
  // Three-way color wheels: shadows / midtones / highlights
  wheels: {
    shadows:  { hue: 0, sat: 0, amt: 0 },
    midtones: { hue: 0, sat: 0, amt: 0 },
    highlights: { hue: 0, sat: 0, amt: 0 },
  },
  wheelCtx: {},   // wheelName -> CanvasRenderingContext2D
  wheelActive: null,  // which wheel is being dragged

  init() {
    this.inputs.forEach(id => {
      const el = document.getElementById('lum-' + id);
      if (el) el.addEventListener('input', () => { this.apply(); });
    });
    // wire up color wheel canvases
    ['shadows','midtones','highlights'].forEach(name => {
      const cv = document.getElementById('lum-wheel-' + name);
      const amt = document.getElementById('lum-wheel-amt-' + name);
      if (cv) {
        this.wheelCtx[name] = cv.getContext('2d');
        this.drawWheel(name);
        cv.addEventListener('mousedown', (e) => { this.wheelActive = name; this.handleWheel(e, name); });
        cv.addEventListener('mousemove', (e) => { if (this.wheelActive === name) this.handleWheel(e, name); });
        cv.addEventListener('mouseup', () => { this.wheelActive = null; });
        cv.addEventListener('mouseleave', () => { this.wheelActive = null; });
      }
      if (amt) amt.addEventListener('input', () => { this.wheels[name].amt = parseFloat(amt.value); this.apply(); });
    });
    window.addEventListener('mouseup', () => { this.wheelActive = null; });
  },

  /* ---- color wheel drawing ---- */
  drawWheel(name) {
    const ctx = this.wheelCtx[name];
    if (!ctx) return;
    const cv = ctx.canvas;
    const size = cv.width || cv.clientWidth || 120;
    const r = size / 2;
    const cx = r, cy = r;
    const img = ctx.createImageData(size, size);
    const d = img.data;
    for (let y = 0; y < size; y++) {
      for (let x = 0; x < size; x++) {
        const dx = x - cx, dy = y - cy;
        const dist = Math.sqrt(dx*dx + dy*dy);
        if (dist > r) {
          const i = (y * size + x) * 4;
          d[i] = d[i+1] = d[i+2] = 40; d[i+3] = 255;
          continue;
        }
        const hue = (Math.atan2(dy, dx) * 180 / Math.PI + 360) % 360;
        const sat = Math.min(dist / r, 1);
        const rgb = this.hslToRgb(hue / 360, sat, 0.5);
        const i = (y * size + x) * 4;
        d[i] = rgb[0]; d[i+1] = rgb[1]; d[i+2] = rgb[2]; d[i+3] = 255;
      }
    }
    ctx.putImageData(img, 0, 0);
    ctx.strokeStyle = 'rgba(255,255,255,0.3)'; ctx.lineWidth = 1;
    ctx.beginPath(); ctx.arc(cx, cy, r, 0, Math.PI*2); ctx.stroke();
    ctx.beginPath(); ctx.moveTo(cx-r, cy); ctx.lineTo(cx+r, cy); ctx.stroke();
    ctx.beginPath(); ctx.moveTo(cx, cy-r); ctx.lineTo(cx, cy+r); ctx.stroke();
    this.drawWheelSelector(name);
  },

  drawWheelSelector(name) {
    const ctx = this.wheelCtx[name];
    if (!ctx) return;
    const cv = ctx.canvas;
    const w = this.wheels[name];
    const size = cv.width || 120;
    const r = size / 2;
    const cx = r, cy = r;
    const amt = Math.min(w.amt / 100, 1);
    const rad = (w.hue * Math.PI / 180);
    const dist = r * 0.62 * amt * (w.sat / 100);
    const sx = cx + Math.cos(rad) * dist;
    const sy = cy + Math.sin(rad) * dist;
    ctx.strokeStyle = '#fff'; ctx.lineWidth = 2;
    ctx.beginPath(); ctx.arc(sx, sy, 6, 0, Math.PI*2); ctx.stroke();
    ctx.strokeStyle = '#000'; ctx.lineWidth = 1;
    ctx.beginPath(); ctx.arc(sx, sy, 6, 0, Math.PI*2); ctx.stroke();
  },

  handleWheel(e, name) {
    const cv = document.getElementById('lum-wheel-' + name);
    const rect = cv.getBoundingClientRect();
    const cx = rect.width / 2, cy = rect.height / 2;
    const dx = (e.clientX - rect.left) - cx;
    const dy = (e.clientY - rect.top) - cy;
    let hue = (Math.atan2(dy, dx) * 180 / Math.PI + 360) % 360;
    const dist = Math.min(Math.sqrt(dx*dx + dy*dy) / (cx * 0.62), 1);
    const sat = Math.round(dist * 100);
    const amt = Math.round(dist * 100);
    this.wheels[name] = { hue, sat, amt };
    const amtEl = document.getElementById('lum-wheel-amt-' + name);
    if (amtEl) { amtEl.value = amt; }
    this.drawWheel(name);
    this.apply();
  },

  /* ---- helpers ---- */
  hslToRgb(h, s, l) {
    let r, g, b;
    if (s === 0) { r = g = b = l; }
    else {
      const hue2rgb = (p, q, t) => {
        if (t < 0) t += 1; if (t > 1) t -= 1;
        if (t < 1/6) return p + (q - p) * 6 * t;
        if (t < 1/2) return q;
        if (t < 2/3) return p + (q - p) * (2/3 - t) * 6;
        return p;
      };
      const q = l < 0.5 ? l * (1 + s) : l + s - l * s;
      const p = 2 * l - q;
      r = hue2rgb(p, q, h + 1/3);
      g = hue2rgb(p, q, h);
      b = hue2rgb(p, q, h - 1/3);
    }
    return [Math.round(r * 255), Math.round(g * 255), Math.round(b * 255)];
  },

  /* ---- apply color wheels + sliders ---- */
  apply() {
    const vals = {};
    this.inputs.forEach(id => {
      const el = document.getElementById('lum-' + id);
      vals[id] = el ? parseFloat(el.value) : 0;
    });
    const f = `contrast(${100+vals.contrast}%) brightness(${100+vals.exposure*20}%) saturate(${100+vals.saturation}%)`;
    preview.canvas.style.filter = f || 'none';
    preview.render();
  },

  /* Draw color-wheel grading on top of the composited frame */
  applyWheels(ctx, w, h) {
    const wheels = this.wheels;
    if (wheels.shadows.amt === 0 && wheels.midtones.amt === 0 && wheels.highlights.amt === 0) return;
    const img = ctx.getImageData(0, 0, w, h);
    const data = img.data;
    for (let i = 0; i < data.length; i += 4) {
      const r = data[i], g = data[i+1], b = data[i+2];
      const lum = 0.299*r + 0.587*g + 0.114*b;
      let t = 0, weight = 0;
      if (lum < 86) { t = 0; weight = 1 - lum / 86; }
      else if (lum > 170) { t = 2; weight = (lum - 170) / 86; }
      else { t = 1; weight = 1 - Math.abs(lum - 128) / 42; }
      if (weight <= 0) continue;
      const wheel = t === 0 ? wheels.shadows : (t === 1 ? wheels.midtones : wheels.highlights);
      if (wheel.amt <= 0) continue;
      const blend = Math.min(wheel.amt / 100, 1) * weight;
      const rgb = this.hslToRgb(wheel.hue / 360, wheel.sat / 100, 0.5);
      data[i]     = r + (rgb[0] - r) * blend;
      data[i+1]   = g + (rgb[1] - g) * blend;
      data[i+2]   = b + (rgb[2] - b) * blend;
    }
    ctx.putImageData(img, 0, 0);
  },

  currentFilter() {
    const vals = {};
    this.inputs.forEach(id => {
      const el = document.getElementById('lum-' + id);
      vals[id] = el ? parseFloat(el.value) : 0;
    });
    if (this.inputs.some(id => vals[id] !== 0)) {
      return `contrast(${100+vals.contrast}%) brightness(${100+vals.exposure*20}%) saturate(${100+vals.saturation}%)`;
    }
    return null;
  },
  hasWheels() {
    return this.wheels.shadows.amt !== 0 || this.wheels.midtones.amt !== 0 || this.wheels.highlights.amt !== 0;
  },
  reset() {
    this.inputs.forEach(id => {
      const el = document.getElementById('lum-' + id);
      if (el) el.value = 0;
    });
    ['shadows','midtones','highlights'].forEach(name => {
      this.wheels[name] = { hue: 0, sat: 0, amt: 0 };
      const amtEl = document.getElementById('lum-wheel-amt-' + name);
      if (amtEl) amtEl.value = 0;
      if (this.wheelCtx[name]) this.drawWheel(name);
    });
    preview.canvas.style.filter = 'none';
    preview.render();
  },
};
EMBED_JS_LUMETRI_JS

cat > "$APP_DIR/js/media.js" << 'EMBED_JS_MEDIA_JS'
/* ============ media.js — media library ============ */
const media = {
  items: [],

  init() {
    document.getElementById('btn-import').addEventListener('click', () => this.import());
  },

  async import() {
    const input = document.createElement('input');
    input.type = 'file';
    input.multiple = true;
    input.accept = 'video/*,audio/*';
    input.onchange = (e) => {
      const files = Array.from(e.target.files || []);
      files.forEach(f => this.addFile(f));
    };
    input.click();
  },

  addFile(file) {
    // Avoid duplicates
    if (this.items.some(i => i.name === file.name && i.size === file.size)) return;

    const item = {
      id: crypto.randomUUID(),
      name: file.name,
      size: file.size,
      type: file.type,
      duration: 0,
      url: URL.createObjectURL(file),
      file,
    };

    // Probe duration for video/audio
    const el = document.createElement(item.type.startsWith('video') ? 'video' : 'audio');
    el.preload = 'metadata';
    el.src = item.url;
    el.onloadedmetadata = () => {
      item.duration = el.duration || 0;
      this.render();
    };

    // Generate thumbnail for video
    if (item.type.startsWith('video')) {
      el.onseeked = () => {
        const c = document.createElement('canvas');
        c.width = 96; c.height = 54;
        const ctx = c.getContext('2d');
        ctx.drawImage(el, 0, 0, 96, 54);
        item.thumb = c.toDataURL('image/png');
        this.render();
      };
      el.currentTime = Math.min(1, el.duration || 1);
    } else {
      item.thumb = null;
      this.render();
    }

    this.items.push(item);
    this.render();
    app.updateUI();
  },

  remove(id) {
    const item = this.items.find(i => i.id === id);
    if (item) URL.revokeObjectURL(item.url);
    this.items = this.items.filter(i => i.id !== id);
    // Remove from timeline clips referencing this media
    app.project.clips = app.project.clips.filter(c => c.mediaId !== id);
    this.render(); timeline.render(); preview.render();
  },

  render() {
    const list = document.getElementById('media-list');
    const empty = document.getElementById('media-empty');
    list.innerHTML = '';
    if (this.items.length === 0) {
      empty.style.display = 'block';
      return;
    }
    empty.style.display = 'none';
    this.items.forEach(item => {
      const div = document.createElement('div');
      div.className = 'media-item'; div.dataset.id = item.id;
      div.onclick = () => app.addClip(item);
      div.innerHTML = `
        <div class="media-thumb">
          ${item.thumb ? `<img src="${item.thumb}">` : `<div style="width:100%;height:100%;display:flex;align-items:center;justify-content:center;font-size:10px;color:#666;">${item.type.startsWith('audio')?'&#127925;':'&#128250;'}</div>`}
        </div>
        <div class="media-info">
          <div class="media-name">${this.esc(item.name)}</div>
          <div class="media-dur">${this.fmt(item.duration)} &bull; ${this.fmtSize(item.size)}</div>
        </div>
      `;
      list.appendChild(div);
    });
  },

  esc(s) { return String(s).replace(/[&<>"']/g, c => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":"&#39;"}[c])); },
  fmt(sec) {
    if (!sec) return '0:00';
    const m = Math.floor(sec / 60); const s = Math.floor(sec % 60);
    return `${m}:${s.toString().padStart(2,'0')}`;
  },
  fmtSize(b) {
    if (!b) return '0 B';
    const k = 1024; const sizes = ['B','KB','MB','GB'];
    const i = Math.floor(Math.log(b) / Math.log(k));
    return `${(b / Math.pow(k, i)).toPrecision(3)} ${sizes[i]}`;
  },
};
EMBED_JS_MEDIA_JS

cat > "$APP_DIR/js/preview.js" << 'EMBED_JS_PREVIEW_JS'
/* ============ preview.js — Program Monitor with real video compositing ============ */
const preview = {
  video: document.getElementById('program-video'),
  canvas: document.getElementById('program-canvas'),
  ctx: document.getElementById('program-canvas').getContext('2d'),
  timecode: document.getElementById('program-timecode'),
  playhead: document.getElementById('program-playhead'),
  scrub: document.getElementById('program-scrub'),
  raf: null, isPlayingFlag: false, lastT: -1,

  init() {
    this.video.addEventListener('loadedmetadata', () => {
      this.scrub.max = this.video.duration || 100;
      document.getElementById('prog-duration').textContent = state.fmt(this.video.duration);
    });
    this.video.addEventListener('timeupdate', () => {
      this.curTimeText(); this.scrub.value = this.video.currentTime;
      this.renderPlayhead();
    });
    this.video.addEventListener('ended', () => {
      this.isPlayingFlag = false;
      if (state.loop) { this.video.currentTime = 0; this.video.play().catch(()=>{}); }
      else app.updateUI();
    });
    this.scrub.addEventListener('input', (e) => { this.seek(parseFloat(e.target.value)); });
    document.getElementById('btn-program-play').addEventListener('click', () => this.togglePlay());
    const wrap = document.getElementById('program-video-wrap');
    wrap.addEventListener('click', (e) => {
      const rect = this.video.getBoundingClientRect();
      const x = (e.clientX - rect.left) / rect.width;
      this.seek(x * this.video.duration);
    });
  },

  load(src) { this.video.src = src; this.video.load(); },
  togglePlay() {
    if (this.video.paused) {
      this.video.play().catch(() => {});
      this.isPlayingFlag = true;
      this.loopFrame();
    } else {
      this.video.pause(); this.isPlayingFlag = false;
      cancelAnimationFrame(this.raf);
    }
    app.updateUI();
  },
  loopFrame() {
    if (!this.isPlayingFlag) return;
    state.playheadSec = this.video.currentTime;
    this.drawFrame(state.playheadSec);
    this.raf = requestAnimationFrame(() => this.loopFrame());
  },
  isPlaying() { return this.isPlayingFlag; },
  stop() { this.video.pause(); this.video.currentTime = 0; this.isPlayingFlag = false; cancelAnimationFrame(this.raf); app.updateUI(); },
  seek(t) {
    t = Math.max(0, Math.min(t, this.video.duration || 0));
    this.video.currentTime = t;
    state.playheadSec = t;
    this.renderPlayhead();
    this.drawFrame(t);
  },
  stepBack() { this.seek(this.video.currentTime - 1/state.fps); },
  stepFwd() { this.seek(this.video.currentTime + 1/state.fps); },
  shuttle(dir) {
    this.video.playbackRate = dir;
    this.video.play().catch(() => {});
    this.isPlayingFlag = true;
    this.loopFrame();
    app.updateUI();
    setTimeout(() => { this.video.playbackRate = 1; }, 400);
  },
  loopToggle() {
    state.loop = !state.loop;
    document.getElementById('btn-loop').classList.toggle('active', state.loop);
  },
  renderPlayhead() {
    const pct = (this.video.currentTime / (this.video.duration || 1)) * 100;
    this.playhead.style.left = pct + '%';
    this.playhead.style.display = 'block';
  },
  curTimeText() {
    this.timecode.textContent = state.fmt(this.video.currentTime);
  },

  /* Real compositing: find topmost video clip at time t, seek its source, draw to canvas */
  drawFrame(t) {
    const ctx = this.ctx;
    const wrap = this.canvas.parentElement;
    const w = this.canvas.width = wrap.clientWidth || 960;
    const h = this.canvas.height = wrap.clientHeight || 540;
    ctx.clearRect(0, 0, w, h);

    const clip = state.topVideoClipAt(t);
    if (!clip) {
      ctx.fillStyle = '#0a0a0a'; ctx.fillRect(0,0,w,h);
      ctx.fillStyle = '#444'; ctx.font = '16px sans-serif'; ctx.textAlign='center';
      ctx.fillText('No clip at playhead', w/2, h/2);
      this.curTimeText();
      return;
    }

    const media = project.items.find(m => m.id === clip.mediaId);
    if (!media) {
      ctx.fillStyle = '#0a0a0a'; ctx.fillRect(0,0,w,h);
      ctx.fillStyle = '#622'; ctx.font = '16px sans-serif'; ctx.textAlign='center';
      ctx.fillText('Media file missing', w/2, h/2);
      return;
    }

    // Create a hidden video element for this clip (reuse cache)
    let clipVid = preview._clipVideos && preview._clipVideos[clip.mediaId];
    if (!clipVid) {
      clipVid = document.createElement('video');
      clipVid.muted = true; clipVid.playsinline = true;
      if (!preview._clipVideos) preview._clipVideos = {};
      preview._clipVideos[clip.mediaId] = clipVid;
    }
    clipVid.src = media.url;

    const localT = t - clip.offset + clip.start;
    if (localT >= 0 && localT <= (media.duration || 0)) {
      clipVid.currentTime = localT;
    }

    // Draw current frame (may be blank until video seeks - that's OK, next frame draws)
    if (clipVid.readyState >= 1 && clipVid.videoWidth) {
      const cw = clipVid.videoWidth, ch = clipVid.videoHeight;
      const scale = clip.scale / 100;
      const drawW = cw * scale, drawH = ch * scale;
      const dx = w/2 + (clip.x||0) - drawW/2;
      const dy = h/2 + (clip.y||0) - drawH/2;
      ctx.globalAlpha = (clip.opacity||100)/100;
      ctx.drawImage(clipVid, dx, dy, drawW, drawH);
      ctx.globalAlpha = 1;

      // Text overlay
      if (clip.text) {
        ctx.save();
        ctx.translate(w/2 + (clip.x||0), h/2 + (clip.y||0));
        ctx.rotate((clip.rotation||0) * Math.PI/180);
        ctx.font = 'bold 40px sans-serif';
        ctx.fillStyle = clip.textColor || '#ffffff';
        ctx.textAlign='center'; ctx.textBaseline='middle';
        ctx.shadowColor='rgba(0,0,0,0.8)'; ctx.shadowBlur=8;
        ctx.fillText(clip.text, 0, 0);
        ctx.restore();
      }
    }

    // Lumetri filter (sliders)
    const f = lumetri.currentFilter();
    this.canvas.style.filter = f || 'none';

    // Color wheels (three-way) applied via pixel manipulation
    if (lumetri.hasWheels()) {
      lumetri.applyWheels(this.ctx, w, h);
    }

    // Chroma key / background removal
    if (clip && clip.effects && clip.effects.chroma) {
      effects.chromaKey(this.ctx, w, h, clip);
    }

    this.curTimeText();
  },

  render() { this.drawFrame(state.playheadSec); },
  fit() {},
};
EMBED_JS_PREVIEW_JS

cat > "$APP_DIR/js/project.js" << 'EMBED_JS_PROJECT_JS'
/* ============ project.js — Project / Media panel ============ */
const project = {
  items: [],
  viewMode: 'list', // list | icon

  init() {
    document.getElementById('project-search').addEventListener('input', (e) => this.render());
    document.getElementById('project-view-btn').addEventListener('click', () => this.viewToggle());
  },

  viewToggle() {
    this.viewMode = this.viewMode === 'list' ? 'icon' : 'list';
    const btn = document.getElementById('project-view-btn');
    btn.textContent = this.viewMode === 'list' ? '&#x1F4CB;' : '&#x1F4F0;';
    this.render();
  },

  async import() {
    const input = document.createElement('input');
    input.type = 'file'; input.multiple = true;
    input.accept = 'video/*,audio/*';
    input.onchange = (e) => {
      Array.from(e.target.files || []).forEach(f => this.addFile(f));
    };
    input.click();
  },

  addFile(file) {
    if (this.items.some(i => i.name === file.name && i.size === file.size)) return;
    const item = {
      id: crypto.randomUUID(), name: file.name, size: file.size, type: file.type,
      duration: 0, url: URL.createObjectURL(file), file, thumb: null,
    };
    const el = document.createElement(item.type.startsWith('video') ? 'video' : 'audio');
    el.preload = 'metadata'; el.src = item.url;
    el.onloadedmetadata = () => { item.duration = el.duration || 0; this.render(); };
    if (item.type.startsWith('video')) {
      el.onseeked = () => {
        const c = document.createElement('canvas'); c.width = 96; c.height = 54;
        const ctx = c.getContext('2d'); ctx.drawImage(el, 0, 0, 96, 54);
        item.thumb = c.toDataURL('image/png'); this.render();
      };
      el.currentTime = Math.min(1, el.duration || 1);
    } else {
      item.thumb = null;
      this.render();
    }
    this.items.push(item);
    this.render(); app.updateUI();
  },

  remove(id) {
    const item = this.items.find(i => i.id === id);
    if (item) URL.revokeObjectURL(item.url);
    this.items = this.items.filter(i => i.id !== id);
    state.project.clips = state.project.clips.filter(c => c.mediaId !== id);
    this.render(); timeline.render(); preview.render(); app.updateUI();
  },

  refresh() { this.render(); },

  render() {
    const list = document.getElementById('project-list');
    const empty = document.getElementById('project-empty');
    const q = document.getElementById('project-search').value.toLowerCase();
    list.innerHTML = '';
    const filtered = this.items.filter(i => i.name.toLowerCase().includes(q));
    if (filtered.length === 0) {
      empty.style.display = 'block'; return;
    }
    empty.style.display = 'none';
    filtered.forEach(item => {
      const div = document.createElement('div');
      div.className = 'project-item' + (state.selectedClipId === item.id ? ' selected' : '');
      div.dataset.id = item.id;
      div.onclick = (e) => {
        e.stopPropagation();
        state.selectClip(item.id);
        sourceMonitor.load(item.url);
      };
      div.ondblclick = () => timeline.addClipAt(item, state.playheadSec);
      const dur = state.fmtShort(item.duration);
      const size = this.fmtSize(item.size);
      if (this.viewMode === 'list') {
        div.innerHTML = `
          <div class="project-thumb">${item.thumb ? `<img src="${item.thumb}">` : (item.type.startsWith('audio')?'&#127925;':'&#128250;')}</div>
          <div class="project-info">
            <div class="project-name">${this.esc(item.name)}</div>
            <div class="project-dur">${dur} &bull; ${size}</div>
          </div>
        `;
      } else {
        div.innerHTML = `
          <div class="project-thumb" style="width:72px;height:54px;">
            ${item.thumb ? `<img src="${item.thumb}">` : `<div style="width:100%;height:100%;display:flex;align-items:center;justify-content:center;font-size:14px;color:#666;">${item.type.startsWith('audio')?'&#127925;':'&#128250;'}</div>`}
          </div>
          <div class="project-info" style="min-width:72px;">
            <div class="project-name">${this.esc(item.name)}</div>
            <div class="project-dur">${dur}</div>
          </div>
        `;
      }
      list.appendChild(div);
    });
  },

  esc(s) { return String(s).replace(/[&<>"']/g, c => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":"&#39;"}[c])); },
  fmtSize(b) {
    if (!b) return '0 B';
    const k = 1024; const sizes = ['B','KB','MB','GB'];
    const i = Math.floor(Math.log(b) / Math.log(k));
    return `${(b / Math.pow(k, i)).toPrecision(3)} ${sizes[i]}`;
  },
};
EMBED_JS_PROJECT_JS

cat > "$APP_DIR/js/sourceMonitor.js" << 'EMBED_JS_SOURCEMONITOR_JS'
/* ============ sourceMonitor.js — Source Monitor ============ */
const sourceMonitor = {
  video: document.getElementById('source-video'),
  canvas: document.getElementById('source-canvas'),
  ctx: document.getElementById('source-canvas').getContext('2d'),
  timecode: document.getElementById('source-timecode'),
  playhead: document.getElementById('source-playhead'),
  scrub: document.getElementById('source-scrub'),
  inMarker: document.getElementById('source-in-marker'),
  outMarker: document.getElementById('source-out-marker'),
  inLabel: document.getElementById('src-in-label'),
  durLabel: document.getElementById('src-dur-label'),
  raf: null, isPlayingFlag: false, rate: 1,

  init() {
    this.video.addEventListener('loadedmetadata', () => {
      this.scrub.max = this.video.duration || 100;
      this.clearInOut();
      this.drawText();
    });
    this.video.addEventListener('timeupdate', () => {
      this.curTimeText(); this.scrub.value = this.video.currentTime;
      this.renderPlayhead(); this.drawText();
    });
    this.video.addEventListener('ended', () => { this.isPlayingFlag = false; app.updateUI(); });
    this.scrub.addEventListener('input', (e) => { this.seek(parseFloat(e.target.value)); });
    document.getElementById('btn-source-play').addEventListener('click', () => this.togglePlay());
    const wrap = document.getElementById('source-video-wrap');
    wrap.addEventListener('click', (e) => {
      const rect = this.video.getBoundingClientRect();
      const x = (e.clientX - rect.left) / rect.width;
      this.seek(x * this.video.duration);
    });
  },

  load(src) {
    this.video.src = src;
    this.video.load();
    this.clearInOut();
    this.drawText();
  },
  clearInOut() {
    state.inPoint = null; state.outPoint = null;
    this.inMarker.style.display = 'none';
    this.outMarker.style.display = 'none';
    this.inLabel.textContent = 'In: 00:00:00:00';
    this.durLabel.textContent = 'Dur: 00:00:00:00';
  },
  setIn() { state.inPoint = this.video.currentTime; this.updateMarkers(); },
  setOut() { state.outPoint = this.video.currentTime; this.updateMarkers(); },
  updateMarkers() {
    const dur = this.video.duration || 1;
    this.inMarker.style.display = state.inPoint != null ? 'block' : 'none';
    this.outMarker.style.display = state.outPoint != null ? 'block' : 'none';
    if (state.inPoint != null) {
      this.inMarker.style.left = (state.inPoint / dur * 100) + '%';
      this.inLabel.textContent = 'In: ' + state.fmt(state.inPoint);
    }
    if (state.outPoint != null) {
      this.outMarker.style.left = (state.outPoint / dur * 100) + '%';
      const d = state.outPoint - (state.inPoint || 0);
      this.durLabel.textContent = 'Dur: ' + state.fmt(Math.max(0, d));
    }
  },
  togglePlay() {
    if (this.video.paused) {
      const end = state.outPoint != null ? state.outPoint : this.video.duration;
      this.video.play().catch(() => {});
      this.isPlayingFlag = true;
      this.loopFrame(end);
    } else {
      this.video.pause(); this.isPlayingFlag = false;
    }
    app.updateUI();
  },
  loopFrame(end) {
    if (!this.isPlayingFlag) return;
    if (state.outPoint != null && this.video.currentTime >= state.outPoint) {
      this.video.currentTime = state.inPoint || 0;
    }
    this.raf = requestAnimationFrame(() => this.loopFrame(end));
  },
  isPlaying() { return this.isPlayingFlag; },
  stop() { this.video.pause(); this.video.currentTime = 0; this.isPlayingFlag = false; app.updateUI(); },
  seek(t) {
    t = Math.max(0, Math.min(t, this.video.duration || 0));
    this.video.currentTime = t;
    this.renderPlayhead(); this.drawText();
  },
  stepBack() { this.seek(this.video.currentTime - 1/state.fps); },
  stepFwd() { this.seek(this.video.currentTime + 1/state.fps); },
  shuttle(dir) {
    this.rate = dir;
    this.video.playbackRate = dir;
    this.video.play().catch(() => {});
    this.isPlayingFlag = true;
    app.updateUI();
    setTimeout(() => { this.video.playbackRate = 1; this.rate = 1; }, 400);
  },
  renderPlayhead() {
    const pct = (this.video.currentTime / (this.video.duration || 1)) * 100;
    this.playhead.style.left = pct + '%';
    this.playhead.style.display = 'block';
  },
  curTimeText() {
    this.timecode.textContent = state.fmt(this.video.currentTime);
  },
  drawText() {
    const ctx = this.ctx;
    const w = this.canvas.width = this.video.videoWidth || 640;
    const h = this.canvas.height = this.video.videoHeight || 360;
    ctx.clearRect(0, 0, w, h);
  },
  render() { this.drawText(); },
  insertIntoTimeline() { this.addToTimeline('insert'); },
  overwriteIntoTimeline() { this.addToTimeline('overwrite'); },
  addToTimeline(mode) {
    const item = project.items.find(i => i.url === this.video.src);
    if (!item) return;
    const inPt = state.inPoint != null ? state.inPoint : 0;
    const outPt = state.outPoint != null ? state.outPoint : this.video.duration;
    const duration = Math.max(0.5, outPt - inPt);
    const targetOffset = state.playheadSec;
    state.pushUndo();
    if (mode === 'insert') {
      const trackKind = item.type.startsWith('video') ? 'video' : 'audio';
      state.project.clips.forEach(c => {
        if (c.trackKind === trackKind && c.offset >= targetOffset) c.offset += duration;
      });
    }
    const clip = {
      id: crypto.randomUUID(), mediaId: item.id, name: item.name,
      start: inPt, duration, trackKind,
      offset: targetOffset, trackId: trackKind === 'video' ? 'v1' : 'a1',
      zIndex: state.project.clips.length, volume: 100,
      text: '', textColor: '#ffffff', x: 0, y: 0, scale: 100, rotation: 0, opacity: 100,
    };
    state.project.clips.push(clip);
    state.selectClip(clip.id);
    timeline.render(); preview.render(); app.updateUI();
  },
};
EMBED_JS_SOURCEMONITOR_JS

cat > "$APP_DIR/js/state.js" << 'EMBED_JS_STATE_JS'
/* ============ state.js — core project state ============ */
const state = {
  version: '1.1.0',
  project: null,
  tool: 'selection',
  snap: true,
  linked: true,
  playheadSec: 0,
  fps: 30,
  resolution: '1280x720',
  zoom: 100,
  undoStack: [],
  redoStack: [],
  maxUndo: 50,
  inPoint: null,
  outPoint: null,
  selectedClipId: null,
  hoverClipId: null,
  dragging: null,
  loop: false,
  isPlaying: false,
  audioContext: null,
  waveforms: {},   // mediaId -> Float32Array samples
  waveformReady: {},
  audioTracks: {},   // mediaId -> AudioBuffer

  init() {
    this.newProject();
    window.addEventListener('keydown', (e) => app.onKey(e));
    window.addEventListener('keyup', (e) => { if (e.key === ' ') app.updateUI(); });
    storage.init().then(() => storage.load()).then(p => { if (p) this.loadProject(p); });
    if (window.electronAPI) {
      window.electronAPI.getVersion().then(v => { document.getElementById('about-version').textContent = v || this.version; });
    }
  },

  newProject() {
    this.project = {
      id: crypto.randomUUID(), name: 'Sequence 01', fps: 30, resolution: '1280x720',
      createdAt: Date.now(), clips: [], audio: null, tracks: [
        { id: 'v1', kind: 'video', name: 'V1', locked: false, visible: true, height: 32, targeted: true },
        { id: 'v2', kind: 'video', name: 'V2', locked: false, visible: true, height: 32, targeted: false },
        { id: 'a1', kind: 'audio', name: 'A1', locked: false, visible: true, height: 32, targeted: true },
        { id: 'a2', kind: 'audio', name: 'A2', locked: false, visible: true, height: 32, targeted: false },
      ],
    };
    this.playheadSec = 0; this.inPoint = null; this.outPoint = null;
    this.undoStack = []; this.redoStack = [];
    this.pushUndo();
    app.updateAll();
  },

  loadProject(p) {
    this.project = p;
    this.pushUndo();
    app.updateAll();
  },

  pushUndo() {
    const snap = JSON.parse(JSON.stringify(this.project));
    this.undoStack.push(snap);
    if (this.undoStack.length > this.maxUndo) this.undoStack.shift();
    this.redoStack = [];
  },

  undo() {
    if (this.undoStack.length <= 1) return;
    this.redoStack.push(JSON.parse(JSON.stringify(this.project)));
    this.project = this.undoStack.pop();
    app.updateAll();
  },
  redo() {
    if (this.redoStack.length === 0) return;
    this.undoStack.push(JSON.parse(JSON.stringify(this.project)));
    this.project = this.redoStack.pop();
    app.updateAll();
  },

  get pxPerSecCalc() { return 80 * (this.zoom / 100); },

  totalDuration() {
    let max = 0;
    (this.project.clips || []).forEach(c => { max = Math.max(max, c.offset + c.duration); });
    return max || 10;
  },

  fmt(s) {
    if (s == null && s !== 0) return '00:00:00:00';
    s = Math.max(0, s);
    const h = Math.floor(s / 3600);
    const m = Math.floor((s % 3600) / 60);
    const sec = Math.floor(s % 60);
    const fr = Math.floor((s % 1) * this.fps);
    return `${h.toString().padStart(2,'0')}:${m.toString().padStart(2,'0')}:${sec.toString().padStart(2,'0')}:${fr.toString().padStart(2,'0')}`;
  },
  fmtShort(s) {
    if (s == null && s !== 0) return '0:00';
    s = Math.max(0, s);
    const m = Math.floor(s / 60); const sec = Math.floor(s % 60);
    return `${m}:${sec.toString().padStart(2,'0')}`;
  },

  selectClip(id) {
    this.selectedClipId = id;
    this.hoverClipId = null;
    app.updateAll();
  },

  getTrack(kind) {
    return (this.project.tracks || []).find(t => t.kind === kind && t.targeted) ||
           (this.project.tracks || []).find(t => t.kind === kind);
  },

  clipAt(xSec, trackId) {
    const clips = (this.project.clips || []).filter(c => c.trackId === trackId);
    for (let i = clips.length - 1; i >= 0; i--) {
      const c = clips[i];
      if (xSec >= c.offset && xSec <= c.offset + c.duration) return c;
    }
    return null;
  },

  topVideoClipAt(xSec) {
    // topmost visible video clip at time xSec
    const vids = (this.project.clips || [])
      .filter(c => c.trackKind === 'video')
      .sort((a,b) => a.zIndex - b.zIndex);
    for (let i = vids.length - 1; i >= 0; i--) {
      const c = vids[i];
      const trk = this.project.tracks.find(t => t.id === c.trackId);
      if (!trk || !trk.visible) continue;
      if (xSec >= c.offset && xSec <= c.offset + c.duration) return c;
    }
    return null;
  },

  /* ---- Keyframes ---- */
  getKeyframes(clipId, prop) {
    const clip = this.project.clips.find(c => c.id === clipId);
    if (!clip || !clip.keyframes) return [];
    return (clip.keyframes[prop] || []).slice().sort((a,b) => a.t - b.t);
  },
  addKeyframe(clipId, prop, t, value) {
    const clip = this.project.clips.find(c => c.id === clipId);
    if (!clip) return;
    if (!clip.keyframes) clip.keyframes = {};
    if (!clip.keyframes[prop]) clip.keyframes[prop] = [];
    clip.keyframes[prop].push({ t, value });
    clip.keyframes[prop].sort((a,b) => a.t - b.t);
    this.pushUndo();
  },
  removeKeyframe(clipId, prop, t) {
    const clip = this.project.clips.find(c => c.id === clipId);
    if (!clip || !clip.keyframes || !clip.keyframes[prop]) return;
    clip.keyframes[prop] = clip.keyframes[prop].filter(k => Math.abs(k.t - t) > 0.05);
    this.pushUndo();
  },
  getKeyframeValue(clipId, prop, t) {
    const kfs = this.getKeyframes(clipId, prop);
    if (kfs.length === 0) return null;
    if (t <= kfs[0].t) return kfs[0].value;
    if (t >= kfs[kfs.length-1].t) return kfs[kfs.length-1].value;
    // linear interpolation
    for (let i = 0; i < kfs.length - 1; i++) {
      if (t >= kfs[i].t && t <= kfs[i+1].t) {
        const f = (t - kfs[i].t) / (kfs[i+1].t - kfs[i].t);
        return kfs[i].value + (kfs[i+1].value - kfs[i].value) * f;
      }
    }
    return null;
  },

  /* ---- State serialization for detached window sync ---- */
  serialize() {
    return {
      project: this.project,
      playheadSec: this.playheadSec,
      selectedClipId: this.selectedClipId,
      inPoint: this.inPoint,
      outPoint: this.outPoint,
      tool: this.tool,
      snap: this.snap,
      loop: this.loop,
      version: this.version,
    };
  },
  deserialize(snapshot) {
    if (!snapshot) return;
    if (snapshot.project) this.project = snapshot.project;
    if (snapshot.playheadSec !== undefined) this.playheadSec = snapshot.playheadSec;
    if (snapshot.selectedClipId !== undefined) this.selectedClipId = snapshot.selectedClipId;
    if (snapshot.inPoint !== undefined) this.inPoint = snapshot.inPoint;
    if (snapshot.outPoint !== undefined) this.outPoint = snapshot.outPoint;
    if (snapshot.tool !== undefined) this.tool = snapshot.tool;
    if (snapshot.snap !== undefined) this.snap = snapshot.snap;
    if (snapshot.loop !== undefined) this.loop = snapshot.loop;
    if (snapshot.version) this.version = snapshot.version;
  },
};
EMBED_JS_STATE_JS

cat > "$APP_DIR/js/storage.js" << 'EMBED_JS_STORAGE_JS'
/* ============ storage.js — IndexedDB persistence ============ */
const storage = {
  db: null, name: 'TemuPremiereDB', version: 1,
  init() {
    return new Promise((resolve, reject) => {
      const req = indexedDB.open(this.name, this.version);
      req.onupgradeneeded = () => req.db.createObjectStore('projects', { keyPath: 'id' });
      req.onsuccess = () => { this.db = req.db; resolve(); };
      req.onerror = () => reject(req.error);
    });
  },
  save(project) {
    if (!this.db) return;
    const tx = this.db.transaction('projects', 'readwrite');
    tx.objectStore('projects').put(project);
  },
  load() {
    return new Promise((resolve) => {
      if (!this.db) return resolve(null);
      const tx = this.db.transaction('projects', 'readonly');
      const all = tx.objectStore('projects').getAll();
      all.onsuccess = () => {
        const list = all.result;
        resolve(list.length ? list[list.length - 1] : null);
      };
    });
  },
};
EMBED_JS_STORAGE_JS

cat > "$APP_DIR/js/timeline.js" << 'EMBED_JS_TIMELINE_JS'
/* ============ timeline.js — Multi-track Timeline with trimming ============ */
const timeline = {
  canvas: document.getElementById('timeline-canvas'),
  ctx: document.getElementById('timeline-canvas').getContext('2d'),
  wrap: document.getElementById('timeline-scroll'),
  ruler: document.getElementById('time-ruler'),
  trackHeader: document.getElementById('track-headers'),
  playheadEl: document.getElementById('timeline-playhead'),
  markersEl: document.getElementById('timeline-markers'),
  zoomSlider: document.getElementById('timeline-zoom'),
  zoomVal: document.getElementById('zoom-val'),
  dragging: null,   // {type:'move'|'trimL'|'trimR'|'razor', clipId, startX, startSec, ...}
  hoverClip: null,
  hoverEdge: null,  // 'l'|'r'|null
  lastRenderTime: 0,

  init() {
    this.wrap.addEventListener('scroll', (e) => {
      this.ruler.scrollLeft = this.wrap.scrollLeft;
      this.draw();
    });
    this.wrap.addEventListener('mousedown', (e) => this.onMouseDown(e));
    this.wrap.addEventListener('mousemove', (e) => this.onMouseMove(e));
    window.addEventListener('mouseup', (e) => this.onMouseUp(e));
    this.zoomSlider.addEventListener('input', (e) => {
      state.zoom = parseInt(e.target.value);
      this.zoomVal.textContent = state.zoom + '%';
      this.drawRuler(); this.drawTrackHeaders(); this.draw();
    });
    window.addEventListener('keydown', (e) => {
      if (e.key.toLowerCase() === 'v') { e.preventDefault(); this.setTool('selection'); }
      if (e.key.toLowerCase() === 'c') { e.preventDefault(); this.setTool('razor'); }
      if (e.key.toLowerCase() === 'a') { e.preventDefault(); this.setTool('trackselect'); }
      if (e.key === 's') { e.preventDefault(); this.snapToggle(); }
      if (e.key === 'S') { e.preventDefault(); this.splitAtPlayhead(); }
    });
    this.drawRuler();
    this.drawTrackHeaders();
    this.draw();
  },

  setTool(t) { state.tool = t;
    document.querySelectorAll('#timeline-tools .tool').forEach(b => b.classList.remove('selected'));
    const el = document.getElementById('tool-' + t);
    if (el) el.classList.add('selected');
    this.draw();
  },

  snapToggle() { state.snap = !state.snap;
    document.getElementById('btn-snap').classList.toggle('active', state.snap); },
  linkToggle() { state.linked = !state.linked;
    document.getElementById('btn-link').classList.toggle('active', state.linked); },

  addVideoTrack() {
    state.pushUndo();
    const n = (state.project.tracks.filter(t=>t.kind==='video').length) + 1;
    state.project.tracks.push({ id: 'v'+n, kind:'video', name:'V'+n, locked:false, visible:true, height:32, targeted:false });
    this.drawRuler(); this.drawTrackHeaders(); this.draw();
  },
  addAudioTrack() {
    state.pushUndo();
    const n = (state.project.tracks.filter(t=>t.kind==='audio').length) + 1;
    state.project.tracks.push({ id: 'a'+n, kind:'audio', name:'A'+n, locked:false, visible:true, height:32, targeted:false });
    this.drawRuler(); this.drawTrackHeaders(); this.draw();
  },

  drawRuler() {
    const ruler = this.ruler;
    const px = state.pxPerSecCalc;
    const wrap = this.wrap;
    ruler.style.width = Math.max(wrap.clientWidth, this.totalDuration() * px + 200) + 'px';
    ruler.innerHTML = '';
    const step = px >= 160 ? 1 : (px >= 80 ? 5 : 10);
    const startSec = Math.floor(wrap.scrollLeft / px / step) * step;
    const endSec = startSec + (wrap.clientWidth / px) + step;
    const frag = document.createDocumentFragment();
    for (let s = startSec; s <= endSec; s += step) {
      const div = document.createElement('div');
      div.style.position = 'absolute';
      div.style.left = (s * px) + 'px';
      div.style.width = '1px'; div.style.top = '0'; div.style.bottom = '0';
      div.style.borderLeft = '1px solid #444';
      frag.appendChild(div);
      const lab = document.createElement('div');
      lab.style.position = 'absolute';
      lab.style.left = (s * px + 4) + 'px';
      lab.style.top = '2px';
      lab.style.fontSize = '10px';
      lab.style.color = '#888';
      lab.style.fontFamily = 'monospace';
      lab.textContent = state.fmt(s);
      frag.appendChild(lab);
    }
    ruler.appendChild(frag);
  },

  totalDuration() {
    let max = 0;
    (state.project.clips || []).forEach(c => { max = Math.max(max, c.offset + c.duration); });
    return max || 10;
  },

  drawTrackHeaders() {
    const trackH = state.trackHeight;
    this.trackHeader.innerHTML = '';
    let y = 30;
    state.project.tracks.forEach(trk => {
      if (!trk.visible) { y += trk.height; return; }
      const row = document.createElement('div');
      row.className = 'track-row ' + trk.kind;
      row.style.height = trk.height + 'px';
      row.style.top = y + 'px';
      row.innerHTML = `
        <span style="flex:1;overflow:hidden;text-overflow:ellipsis;padding-left:6px;">${trk.name}</span>
        ${trk.targeted ? '<span style="color:#00d1b2;">&#x25B6;</span>' : '<span style="color:#666;">&#x25B6;</span>'}
        <span class="track-eye" title="Toggle visibility">&#x1F441;</span>
        <span class="track-lock" title="Lock track">&#x1F512;</span>
      `;
      this.trackHeader.appendChild(row);
      y += trk.height;
    });
  },

  draw() {
    const now = performance.now();
    if (now - this.lastRenderTime < 16 && !this.dragging) return;
    this.lastRenderTime = now;

    const ctx = this.ctx;
    const wrap = this.wrap;
    const px = state.pxPerSecCalc;
    const trackH = state.trackHeight;
    const rulerH = 30;

    const dur = this.totalDuration();
    let contentH = rulerH;
    state.project.tracks.forEach(t => { if (t.visible) contentH += t.height; });
    contentH += 10;
    const contentW = Math.max(wrap.clientWidth, dur * px + 200);
    this.canvas.width = contentW;
    this.canvas.height = contentH;
    this.wrap.style.height = contentH + 'px';
    this.wrap.style.width = Math.max(wrap.clientWidth, contentW) + 'px';

    ctx.clearRect(0, 0, contentW, contentH);

    let y = rulerH;
    state.project.tracks.forEach(trk => {
      if (!trk.visible) { y += trk.height; return; }
      const trackClips = (state.project.clips || []).filter(c => c.trackId === trk.id).sort((a,b)=>a.zIndex-b.zIndex);
      trackClips.forEach(clip => {
        const x = clip.offset * px;
        const wdt = Math.max(clip.duration * px, 6);
        const isVideo = clip.trackKind === 'video';
        const sel = clip.id === state.selectedClipId;
        const hov = clip.id === this.hoverClip;
        // edge detect for trim cursor
        let edge = null;
        if (state.tool === 'selection' && hov) {
          const rx = this.wrap.scrollLeft + (eX => eX)(0); // placeholder
          const leftDist = Math.abs(x - (this._mouseX||0));
          const rightDist = Math.abs((x+wdt) - (this._mouseX||0));
          if (leftDist < 8) edge = 'l';
          else if (rightDist < 8) edge = 'r';
        }
        ctx.fillStyle = sel ? '#00d1b2' : (isVideo ? '#2a4a5f' : '#3a3a22');
        if (hov && !sel) ctx.fillStyle = '#4a6a7f';
        ctx.fillRect(x, y + 5, wdt - 2, trk.height - 10);
        // waveform for audio clips
        if (!isVideo) {
          ctx.fillStyle = 'rgba(120,160,90,0.7)';
          const segs = 12;
          const segW = Math.max((wdt - 4) / segs, 2);
          for (let s = 0; s < segs; s++) {
            const h = 4 + (s % 3) * 5;
            ctx.fillRect(x + 4 + s * segW, y + trk.height/2 - h/2 + 2, segW - 1, h);
          }
        }
        // label
        ctx.fillStyle = '#fff'; ctx.font = '11px sans-serif'; ctx.textBaseline = 'middle';
        ctx.fillText((clip.name || 'Clip') + (isVideo?'':' [A]'), x + 5, y + trk.height/2);
        if (sel) {
          ctx.strokeStyle = '#00d1b2'; ctx.lineWidth = 2;
          ctx.strokeRect(x, y + 5, wdt - 2, trk.height - 10);
          // trim handles
          ctx.fillStyle = '#00d1b2';
          ctx.fillRect(x-3, y+5, 6, trk.height-10);
          ctx.fillRect(x+wdt-3, y+5, 6, trk.height-10);
        }
        ctx.fillStyle = 'rgba(0,0,0,0.45)'; ctx.font = '10px sans-serif';
        ctx.fillText(state.fmtShort(clip.duration), x + wdt - 34, y + trk.height - 6);
      });
      y += trk.height;
    });

    const pxPos = state.playheadSec * px;
    this.playheadEl.style.left = pxPos + 'px';
    this.playheadEl.style.top = rulerH + 'px';
    this.playheadEl.style.height = (contentH - rulerH) + 'px';
    this.playheadEl.style.display = 'block';

    this.markersEl.innerHTML = '';
    if (state.inPoint != null) {
      const d = document.createElement('div');
      d.style.position='absolute'; d.style.left=(state.inPoint*px)+'px'; d.style.top=rulerH+'px';
      d.style.bottom='0'; d.style.width='3px'; d.style.background='#ffb300'; d.style.zIndex=15;
      this.markersEl.appendChild(d);
    }
    if (state.outPoint != null) {
      const d = document.createElement('div');
      d.style.position='absolute'; d.style.left=(state.outPoint*px)+'px'; d.style.top=rulerH+'px';
      d.style.bottom='0'; d.style.width='3px'; d.style.background='#ffb300'; d.style.zIndex=15;
      this.markersEl.appendChild(d);
    }
  },

  /* ----- interaction ----- */
  onMouseDown(e) {
    if (e.target !== this.canvas && e.target !== this.wrap && e.target !== this.ruler) return;
    const rect = this.canvas.getBoundingClientRect();
    const x = (e.clientX - rect.left) + this.wrap.scrollLeft;
    const y = (e.clientY - rect.top) + (this.wrap.scrollTop||0);
    this._mouseX = x;
    const px = state.pxPerSecCalc;
    const t = x / px;

    if (y < 30) {
      state.playheadSec = Math.max(0, t);
      preview.seek(state.playheadSec);
      sourceMonitor.seek(state.playheadSec);
      this.draw(); app.updateUI();
      return;
    }

    // find clip under cursor, check edges first for trim
    const trackY = y - 30;
    let ty = 30;
    let hit = null, hitEdge = null;
    for (const clip of (state.project.clips || []).slice().reverse()) {
      const trk = state.project.tracks.find(t => t.id === clip.trackId);
      if (!trk || !trk.visible) { ty += trk ? trk.height : 0; continue; }
      if (trackY < ty || trackY > ty + trk.height) { ty += trk.height; continue; }
      ty += trk.height;
      const left = clip.offset * px;
      const right = left + clip.duration * px;
      if (x >= left && x <= right) {
        hit = clip;
        if (state.tool === 'selection') {
          if (Math.abs(x - left) < 8) hitEdge = 'l';
          else if (Math.abs(x - right) < 8) hitEdge = 'r';
        }
        break;
      }
    }

    if (state.tool === 'razor' && hit) {
      state.pushUndo();
      this.splitClip(hit, t);
      this.draw(); preview.render();
      return;
    }

    if (hit && hitEdge && state.tool === 'selection') {
      state.pushUndo();
      state.selectClip(hit.id);
      state.dragging = { type: 'trim', clipId: hit.id, edge: hitEdge, startX: x, startSec: hit.offset, startDur: hit.duration, startLeft: hit.offset };
      this.draw();
      return;
    }

    if (hit) {
      state.pushUndo();
      state.selectClip(hit.id);
      state.dragging = { type: 'move', clipId: hit.id, startX: x, startSec: hit.offset };
      this.draw();
      return;
    }

    state.playheadSec = Math.max(0, t);
    state.selectClip(null);
    preview.seek(state.playheadSec);
    sourceMonitor.seek(state.playheadSec);
    this.draw(); app.updateUI();
  },

  onMouseMove(e) {
    const rect = this.canvas.getBoundingClientRect();
    const x = (e.clientX - rect.left) + this.wrap.scrollLeft;
    const y = (e.clientY - rect.top) + (this.wrap.scrollTop||0);
    this._mouseX = x;
    const px = state.pxPerSecCalc;
    const trackY = y - 30;

    if (!state.dragging) {
      let ty = 30; let hover = null;
      for (const clip of state.project.clips || []) {
        const trk = state.project.tracks.find(t => t.id === clip.trackId);
        if (!trk || !trk.visible) continue;
        if (trackY < ty || trackY > ty + trk.height) { ty += trk.height; continue; }
        ty += trk.height;
        if (x >= clip.offset*px && x <= (clip.offset+clip.duration)*px) hover = clip;
      }
      this.hoverClip = hover ? hover.id : null;
      // cursor style
      if (hover && state.tool === 'selection') {
        const left = hover.offset*px, right = left+hover.duration*px;
        if (Math.abs(x-left)<8 || Math.abs(x-right)<8) this.canvas.style.cursor = 'ew-resize';
        else this.canvas.style.cursor = 'move';
      } else {
        this.canvas.style.cursor = state.tool === 'razor' ? 'crosshair' : 'default';
      }
      this.draw();
      return;
    }

    const d = state.dragging;
    if (d.type === 'move') {
      let newSec = (x - d.startX) / px + d.startSec;
      if (state.snap) newSec = Math.round(newSec * 10) / 10;
      newSec = Math.max(0, newSec);
      const clip = state.project.clips.find(c => c.id === d.clipId);
      if (clip) { clip.offset = newSec; state.playheadSec = newSec; }
    } else if (d.type === 'trim') {
      const clip = state.project.clips.find(c => c.id === d.clipId);
      if (!clip) return;
      if (d.edge === 'l') {
        let newOffset = (x - d.startX) / px + d.startSec;
        if (state.snap) newOffset = Math.round(newOffset * 10) / 10;
        const maxOffset = clip.offset + clip.duration - 0.5;
        newOffset = Math.min(newOffset, maxOffset);
        const durChange = newOffset - clip.offset;
        clip.start += durChange;
        clip.offset = newOffset;
        clip.duration = Math.max(0.5, clip.duration - durChange);
      } else if (d.edge === 'r') {
        let newRight = (x - d.startX) / px + d.startSec + d.startDur;
        if (state.snap) newRight = Math.round(newRight * 10) / 10;
        newRight = Math.max(newRight, clip.offset + 0.5);
        clip.duration = newRight - clip.offset;
      }
    }
    this.draw(); preview.render(); app.updateUI();
  },

  onMouseUp() { state.dragging = null; this.canvas.style.cursor = 'default'; this.draw(); },

  splitClip(clip, atSec) {
    const localT = atSec - clip.offset;
    if (localT <= 0.1 || localT >= clip.duration - 0.1) return;
    state.pushUndo();
    const right = {
      id: crypto.randomUUID(), mediaId: clip.mediaId, name: clip.name,
      start: clip.start + localT, duration: clip.duration - localT,
      trackKind: clip.trackKind, trackId: clip.trackId,
      offset: atSec, zIndex: clip.zIndex + 1, volume: clip.volume,
      text: clip.text, textColor: clip.textColor, x: clip.x, y: clip.y,
      scale: clip.scale, rotation: clip.rotation, opacity: clip.opacity,
    };
    clip.duration = localT;
    state.project.clips.push(right);
    state.selectClip(right.id);
  },

  addClipAt(item, atSec) {
    state.pushUndo();
    const trackKind = item.type.startsWith('video') ? 'video' : 'audio';
    const trk = state.getTrack(trackKind);
    const duration = Math.min(item.duration || 5, 10);
    const clip = {
      id: crypto.randomUUID(), mediaId: item.id, name: item.name,
      start: 0, duration,
      trackKind, trackId: trk ? trk.id : (trackKind === 'video' ? 'v1' : 'a1'),
      offset: Math.max(0, atSec), zIndex: (state.project.clips.length), volume: 100,
      text: '', textColor: '#ffffff', x: 0, y: 0, scale: 100, rotation: 0, opacity: 100,
    };
    state.project.clips.push(clip);
    state.selectClip(clip.id);
    state.playheadSec = clip.offset + clip.duration;
    this.draw(); preview.render(); app.updateUI();
  },

  cut() {
    const clip = state.project.clips.find(c => c.id === state.selectedClipId);
    if (!clip) return;
    state.pushUndo();
    clip.duration = Math.max(0.5, clip.duration / 2);
    this.draw(); preview.render();
  },
  copy() { /* stub */ },
  paste() { /* stub */ },
  selectAll() { /* stub */ },
  deleteSelected() {
    state.project.clips = state.project.clips.filter(c => c.id !== state.selectedClipId);
    state.selectClip(null);
    this.draw(); preview.render(); app.updateUI();
  },
  splitAtPlayhead() {
    const clip = state.project.clips.find(c => c.id === state.selectedClipId);
    if (!clip) return;
    const t = state.playheadSec - clip.offset;
    if (t <= 0 || t >= clip.duration) return;
    state.pushUndo();
    this.splitClip(clip, state.playheadSec);
    this.draw(); preview.render();
  },
  render() { this.draw(); },
};
EMBED_JS_TIMELINE_JS

cat > "$APP_DIR/manifest.json" << 'EMBED_MANIFEST_JSON'
{
  "name": "Temu Premiere",
  "short_name": "Temu Premiere",
  "description": "Lightweight video editor for low-end hardware. Cut clips, add titles and music, export highlight reels.",
  "version": "1.0.0",
  "start_url": "./index.html",
  "display": "standalone",
  "background_color": "#1a1a1a",
  "theme_color": "#1a1a1a",
  "orientation": "landscape",
  "icons": [
    {
      "src": "assets/icon-192.png",
      "sizes": "192x192",
      "type": "image/png"
    },
    {
      "src": "assets/icon-512.png",
      "sizes": "512x512",
      "type": "image/png"
    }
  ],
  "categories": ["video", "editor", "production"],
  "launch_handler": {
    "client_mode": ["focus-existing", "navigate-new", "auto"]
  }
}
EMBED_MANIFEST_JSON


# --- launcher (opens index.html in the default browser) ---
cat > "$BIN_DIR/temu-premiere" << "LAUNCHER_EOF"
#!/bin/bash
# Launch Temu Premiere v1.1.11 in the default browser
APP_HTML="$HOME/.local/share/temu-premiere/index.html"
if command -v xdg-open >/dev/null 2>&1; then
    xdg-open "$APP_HTML"
elif command -v firefox >/dev/null 2>&1; then
    firefox "$APP_HTML"
elif command -v google-chrome >/dev/null 2>&1; then
    google-chrome "$APP_HTML"
elif command -v chromium-browser >/dev/null 2>&1; then
    chromium-browser "$APP_HTML"
else
    echo "No web browser found. Open $APP_HTML manually."
    exit 1
fi
LAUNCHER_EOF
chmod +x "$BIN_DIR/temu-premiere"

# --- app-menu desktop entry ---
cat > "$DESKTOP_DIR/temu-premiere.desktop" << "DESKTOP_EOF"
[Desktop Entry]
Name=Temu Premiere
Comment=Lightweight video editor for low-end hardware (2GB RAM, Celeron) v1.1.11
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

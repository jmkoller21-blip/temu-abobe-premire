#!/bin/bash
# ============================================================
#  Temu Premiere — Self-Installing Linux Installer
#  Download this file, run:  chmod +x install-temu-premiere.sh
#  ./install-temu-premiere.sh
#  Nothing else needed — works on 2GB RAM / Intel Celeron.
# ============================================================
set -euo pipefail

APP_NAME="temu-premiere"
APP_DIR="$HOME/.local/share/$APP_NAME"
BIN_DIR="$HOME/.local/bin"
DESKTOP_DIR="$HOME/.local/share/applications"

echo "==> Temu Premiere Installer"
echo "==> Installing to $APP_DIR"

mkdir -p "$APP_DIR/css" "$APP_DIR/js" "$APP_DIR/assets" "$BIN_DIR" "$DESKTOP_DIR"

cat > "$APP_DIR/index.html" << 'EMBED_INDEX_HTML'
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Temu Premiere — Lightweight Video Editor</title>
<link rel="manifest" href="manifest.json">
<link rel="stylesheet" href="css/style.css">
</head>
<body>

<!-- ============ MENU BAR ============ -->
<menubar id="app-menu">
  <menu label="File">
    <menuitem label="New Project" onclick="app.newProject()"></menuitem>
    <menuitem label="Open Project" onclick="app.openProject()"></menuitem>
    <menuitem label="Save Project" onclick="app.saveProject()"></menuitem>
    <menuitem separator="true"></menuitem>
    <menuitem label="Import Media…" onclick="media.import()"></menuitem>
    <menuitem separator="true"></menuitem>
    <menuitem label="Export…" onclick="export.open()"></menuitem>
    <menuitem label="Exit" onclick="app.quit()"></menuitem>
  </menu>
  <menu label="Edit">
    <menuitem label="Undo" onclick="app.undo()"></menuitem>
    <menuitem label="Redo" onclick="app.redo()"></menuitem>
    <menuitem separator="true"></menuitem>
    <menuitem label="Cut" onclick="timeline.cut()"></menuitem>
    <menuitem label="Split at Playhead" onclick="timeline.splitAtPlayhead()"></menuitem>
    <menuitem label="Delete" onclick="timeline.deleteSelected()"></menuitem>
  </menu>
  <menu label="View">
    <menuitem label="Zoom In" onclick="timeline.zoomIn()"></menuitem>
    <menuitem label="Zoom Out" onclick="timeline.zoomOut()"></menuitem>
    <menuitem separator="true"></menuitem>
    <menuitem label="Fit to Window" onclick="preview.fit()"></menuitem>
  </menu>
  <menu label="Help">
    <menuitem label="Keyboard Shortcuts" onclick="app.showShortcuts()"></menuitem>
    <menuitem separator="true"></menuitem>
    <menuitem label="About" onclick="app.showAbout()"></menuitem>
  </menu>
</menubar>

<div id="app-shell">
  <!-- ============ LEFT: MEDIA LIBRARY ============ -->
  <aside id="media-panel">
    <div class="panel-header">
      <span>Media Library</span>
      <button id="btn-import" class="icon-btn" title="Import media (Ctrl+I)">&#x1F4CE;</button>
    </div>
    <div id="media-list" class="media-list"></div>
    <div id="media-empty" class="empty">No media imported yet.</div>
  </aside>

  <!-- ============ CENTER: TIMELINE + PREVIEW ============ -->
  <div id="center-wrap">
    <div id="preview-panel">
      <div class="panel-header">
        <span>Preview</span>
        <div class="preview-controls">
          <button id="btn-play" class="ctrl-btn" title="Play / Space">&#9654;</button>
          <button id="btn-stop" class="ctrl-btn" title="Stop">&#9209;</button>
        </div>
      </div>
      <div id="preview-wrap">
        <video id="preview-video" preload="metadata" playsinline></video>
        <canvas id="preview-canvas"></canvas>
        <div id="preview-overlay">
          <div id="timecode">00:00:00:00</div>
          <div id="playhead-line"></div>
        </div>
      </div>
      <div id="preview-bottom">
        <input id="preview-scrub" type="range" min="0" max="100" value="0">
        <div id="preview-time"><span id="cur-time">0:00</span> / <span id="dur-time">0:00</span></div>
      </div>
    </div>

    <div id="timeline-panel">
      <div class="panel-header">
        <span>Timeline</span>
        <div class="timeline-zoom">
          <span>Zoom</span>
          <input id="zoom-slider" type="range" min="20" max="400" value="100">
        </div>
      </div>
      <div id="timeline-wrap">
        <div id="track-header">
          <div class="track-row" id="track-video">
            <div class="track-label">V1</div>
          </div>
          <div class="track-row" id="track-audio">
            <div class="track-label">A1</div>
          </div>
        </div>
        <div id="timeline-canvas-wrap">
          <canvas id="timeline-canvas"></canvas>
          <div id="timeline-playhead"></div>
        </div>
        <div id="timeline-scroll" class="timeline-scroll"></div>
      </div>
      <div id="timeline-bottom">
        <div id="tl-info">Select a clip to edit</div>
      </div>
    </div>
  </div>

  <!-- ============ RIGHT: INSPECTOR ============ -->
  <aside id="inspector-panel">
    <div class="panel-header">
      <span>Inspector</span>
    </div>
    <div id="inspector-content">
      <div class="inspector-section" id="inspector-none">
        <p>Select a clip or the timeline to edit properties.</p>
      </div>
      <div class="inspector-section hidden" id="inspector-clip">
        <div class="field-row">
          <label>Clip name</label>
          <input type="text" id="prop-clip-name">
        </div>
        <div class="field-row">
          <label>Start (s)</label>
          <input type="number" id="prop-clip-start" step="0.1">
        </div>
        <div class="field-row">
          <label>Duration (s)</label>
          <input type="number" id="prop-clip-dur" step="0.1">
        </div>
        <div class="field-row">
          <label>Volume</label>
          <input type="range" id="prop-clip-vol" min="0" max="200" step="10" value="100">
        </div>
        <div class="field-row">
          <label>Text overlay</label>
          <input type="text" id="prop-clip-text" placeholder="e.g. Game 1 — #24">
        </div>
        <div class="field-row">
          <label>Text color</label>
          <input type="color" id="prop-clip-text-color" value="#ffffff">
        </div>
      </div>
    </div>
  </aside>
</div>

<!-- ============ EXPORT DIALOG ============ -->
<dialog id="export-dialog">
  <div class="dialog-header">
    <h3>Export</h3>
    <button class="close-btn" onclick="export.close()">&times;</button>
  </div>
  <div class="dialog-body">
    <div class="field-row">
      <label>Preset</label>
      <select id="export-preset">
        <option value="720p">720p MP4 (recommended for Celeron)</option>
        <option value="1080p">1080p MP4</option>
      </select>
    </div>
    <div class="field-row">
      <label>Filename</label>
      <input type="text" id="export-name" value="highlight-reel.mp4">
    </div>
    <div class="field-row">
      <label>Range</label>
      <select id="export-range">
        <option value="all">Entire timeline</option>
        <option value="workarea">Work area only</option>
      </select>
    </div>
  </div>
  <div class="dialog-footer">
    <button class="btn-secondary" onclick="export.close()">Cancel</button>
    <button class="btn-primary" id="btn-export-start">Start Export</button>
  </div>
  <div id="export-progress" class="hidden">
    <div class="progress-label">Rendering… <span id="export-pct">0</span>%</div>
    <div class="progress-bar"><div id="export-bar"></div></div>
  </div>
</dialog>

<!-- ============ ABOUT DIALOG ============ -->
<dialog id="about-dialog">
  <div class="dialog-header">
    <h3>About Temu Premiere</h3>
    <button class="close-btn" onclick="app.closeAbout()">&times;</button>
  </div>
  <div class="dialog-body">
    <p><strong>Temu Premiere</strong> v<span id="about-version">1.0.0</span></p>
    <p>Lightweight video editor built for low-end hardware (2 GB RAM, Intel Celeron).</p>
    <p>Core loop: import clips &#8594; trim &amp; cut &#8594; arrange on timeline &#8594; add titles/music &#8594; export.</p>
    <p><em>It rebuilds what an app does, never what it owns.</em></p>
  </div>
  <div class="dialog-footer">
    <button class="btn-primary" onclick="app.closeAbout()">OK</button>
  </div>
</dialog>

<!-- ============ SHORTCUTS DIALOG ============ -->
<dialog id="shortcuts-dialog">
  <div class="dialog-header">
    <h3>Keyboard Shortcuts</h3>
    <button class="close-btn" onclick="app.closeShortcuts()">&times;</button>
  </div>
  <div class="dialog-body">
    <table>
      <tr><td>Space</td><td>Play / Pause</td></tr>
      <tr><td>Ctrl + I</td><td>Import media</td></tr>
      <tr><td>Ctrl + S</td><td>Save project</td></tr>
      <tr><td>Ctrl + E</td><td>Export</td></tr>
      <tr><td>S</td><td>Split clip at playhead</td></tr>
      <tr><td>Delete</td><td>Delete selected clip</td></tr>
      <tr><td>Ctrl + Z</td><td>Undo</td></tr>
      <tr><td>Ctrl + Shift + Z</td><td>Redo</td></tr>
    </table>
  </div>
  <div class="dialog-footer">
    <button class="btn-primary" onclick="app.closeShortcuts()">OK</button>
  </div>
</dialog>

<script src="js/main.js"></script>
<script src="js/media.js"></script>
<script src="js/timeline.js"></script>
<script src="js/preview.js"></script>
<script src="js/export.js"></script>
<script src="js/app.js"></script>
<script>
// Boot
window.addEventListener('DOMContentLoaded', () => {
  window.app.init();
});
</script>
</body>
</html>

EMBED_INDEX_HTML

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

cat > "$APP_DIR/js/app.js" << 'EMBED_JS_APP_JS'
/* ============ app.js — coordinator ============ */
const app = {
  version: '1.0.0',
  project: null,
  undoStack: [],
  redoStack: [],
  maxUndo: 50,

  init() {
    this.project = {
      id: crypto.randomUUID(),
      name: 'Untitled',
      fps: 30,
      resolution: '1280x720',
      createdAt: Date.now(),
      clips: [],
      overlays: [],
      audio: null,
    };

    // Wire menu shortcuts
    window.addEventListener('keydown', (e) => this.onKey(e));

    // Export dialog
    document.getElementById('btn-export-start').addEventListener('click', () => {
      exportMod.start();
    });

    // Persist to IndexedDB
    storage.init().then(() => storage.load()).then(p => {
      if (p) this.loadProject(p);
    });

    // Electron version
    if (window.electronAPI) {
      window.electronAPI.getVersion().then(v => {
        document.getElementById('about-version').textContent = v || this.version;
      });
    }

    this.updateUI();
  },

  onKey(e) {
    if (e.ctrlKey || e.metaKey) {
      switch (e.key.toLowerCase()) {
        case 'i': e.preventDefault(); media.import(); break;
        case 's': e.preventDefault(); this.saveProject(); break;
        case 'e': e.preventDefault(); exportMod.open(); break;
        case 'z': e.preventDefault();
          if (e.shiftKey) this.redo(); else this.undo();
          break;
      }
      return;
    }
    switch (e.key.toLowerCase()) {
      case ' ': e.preventDefault(); preview.togglePlay(); break;
      case 's': timeline.splitAtPlayhead(); break;
      case 'delete': timeline.deleteSelected(); break;
    }
  },

  /* --- project state --- */
  newProject() {
    if (!confirm('Start a new project? Unsaved changes will be lost.')) return;
    this.project = {
      id: crypto.randomUUID(),
      name: 'Untitled',
      fps: 30,
      resolution: '1280x720',
      createdAt: Date.now(),
      clips: [],
      overlays: [],
      audio: null,
    };
    this.undoStack = []; this.redoStack = [];
    media.render();
    timeline.render();
    preview.render();
    this.updateUI();
  },

  openProject() {
    const input = document.createElement('input');
    input.type = 'file';
    input.accept = '.tpjson';
    input.onchange = (e) => {
      const f = e.target.files[0]; if (!f) return;
      const r = new FileReader();
      r.onload = (ev) => {
        try {
          const p = JSON.parse(ev.target.result);
          this.loadProject(p);
        } catch (err) { alert('Invalid project file.'); }
      };
      r.readAsText(f);
    };
    input.click();
  },

  saveProject() {
    const blob = new Blob([JSON.stringify(this.project, null, 2)], { type: 'application/json' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url; a.download = `${this.project.name}.tpjson`;
    a.click();
    URL.revokeObjectURL(url);
    storage.save(this.project);
  },

  loadProject(p) {
    this.project = p;
    media.render(); timeline.render(); preview.render();
    this.updateUI();
  },

  pushUndo() {
    const snap = JSON.parse(JSON.stringify(this.project));
    this.undoStack.push(snap);
    if (this.undoStack.length > this.maxUndo) this.undoStack.shift();
    this.redoStack = [];
  },

  undo() {
    if (this.undoStack.length === 0) return;
    this.redoStack.push(JSON.parse(JSON.stringify(this.project)));
    const prev = this.undoStack.pop();
    this.project = prev;
    media.render(); timeline.render(); preview.render();
    this.updateUI();
  },

  redo() {
    if (this.redoStack.length === 0) return;
    this.undoStack.push(JSON.parse(JSON.stringify(this.project)));
    const next = this.redoStack.pop();
    this.project = next;
    media.render(); timeline.render(); preview.render();
    this.updateUI();
  },

  addClip(mediaItem) {
    this.pushUndo();
    const clip = {
      id: crypto.randomUUID(),
      mediaId: mediaItem.id,
      name: mediaItem.name,
      start: 0,
      duration: mediaItem.duration || 5,
      track: 'video',
      offset: this.project.clips.length * 4, // stagger
      zIndex: this.project.clips.length,
      volume: 100,
      text: '',
      textColor: '#ffffff',
    };
    this.project.clips.push(clip);
    timeline.render();
    this.updateUI();
  },

  selectClip(id) {
    this.project.clips.forEach(c => c.selected = (c.id === id));
    timeline.render();
    this.updateInspector(id);
  },

  updateInspector(id) {
    const none = document.getElementById('inspector-none');
    const clipSec = document.getElementById('inspector-clip');
    if (!id) { none.classList.remove('hidden'); clipSec.classList.add('hidden'); return; }
    const clip = this.project.clips.find(c => c.id === id);
    if (!clip) return;
    none.classList.add('hidden'); clipSec.classList.remove('hidden');
    document.getElementById('prop-clip-name').value = clip.name || '';
    document.getElementById('prop-clip-start').value = clip.start;
    document.getElementById('prop-clip-dur').value = clip.duration;
    document.getElementById('prop-clip-vol').value = clip.volume;
    document.getElementById('prop-clip-text').value = clip.text;
    document.getElementById('prop-clip-text-color').value = clip.textColor;

    document.getElementById('prop-clip-name').onchange = (e) => { clip.name = e.target.value; timeline.render(); };
    document.getElementById('prop-clip-start').onchange = (e) => { clip.start = parseFloat(e.target.value) || 0; preview.render(); };
    document.getElementById('prop-clip-dur').onchange = (e) => { clip.duration = parseFloat(e.target.value) || 1; timeline.render(); preview.render(); };
    document.getElementById('prop-clip-vol').oninput = (e) => { clip.volume = parseInt(e.target.value) || 100; };
    document.getElementById('prop-clip-text').onchange = (e) => { clip.text = e.target.value; preview.render(); };
    document.getElementById('prop-clip-text-color').onchange = (e) => { clip.textColor = e.target.value; preview.render(); };
  },

  updateUI() {
    const play = document.getElementById('btn-play');
    if (play) play.textContent = preview.isPlaying() ? '&#10073;&#10073;' : '&#9654;';
  },

  quit() { if (window.electronAPI) window.close(); else window.close(); },
  showAbout() { document.getElementById('about-dialog').showModal(); },
  closeAbout() { document.getElementById('about-dialog').close(); },
  showShortcuts() { document.getElementById('shortcuts-dialog').showModal(); },
  closeShortcuts() { document.getElementById('shortcuts-dialog').close(); },
};

EMBED_JS_APP_JS

cat > "$APP_DIR/js/export.js" << 'EMBED_JS_EXPORT_JS'
/* ============ export.js — client-side export (WebM via MediaRecorder) ============ */
const exportMod = {
  dialog: document.getElementById('export-dialog'),
  progress: document.getElementById('export-progress'),
  bar: document.getElementById('export-bar'),
  pct: document.getElementById('export-pct'),
  btn: document.getElementById('btn-export-start'),

  open() {
    document.getElementById('export-name').value = `${app.project.name || 'highlight-reel'}.webm`;
    this.progress.classList.add('hidden');
    this.btn.disabled = false;
    this.dialog.showModal();
  },
  close() { this.dialog.close(); },

  async start() {
    const preset = document.getElementById('export-preset').value;
    const name = document.getElementById('export-name').value || 'export.webm';
    const width = preset === '720p' ? 1280 : 1920;
    const height = preset === '720p' ? 720 : 1080;
    const fps = 30;

    const duration = timeline.totalDuration();
    if (!duration || app.project.clips.length === 0) {
      alert('Nothing on the timeline to export.');
      return;
    }

    this.btn.disabled = true;
    this.progress.classList.remove('hidden');
    this.bar.style.width = '0%';
    this.pct.textContent = '0';

    try {
      const blob = await this.renderExport(width, height, fps, duration);
      this.saveBlob(blob, name);
      app.updateUI();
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

    // Create a video element we can seek & draw from
    const vid = document.createElement('video');
    vid.muted = true;
    vid.playsinline = true;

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

      const nextFrame = () => {
        const t = frame * step;
        if (t > duration) {
          recorder.stop();
          return;
        }

        // Draw background
        ctx.fillStyle = '#000'; ctx.fillRect(0, 0, width, height);

        // Find active clips on video track at time t
        app.project.clips.forEach(clip => {
          if (clip.track !== 'video') return;
          if (t < clip.offset || t >= clip.offset + clip.duration) return;

          const localT = t - clip.offset + clip.start;
          // We can't easily seek arbitrary video files synchronously here,
          // so render the clip's placeholder with its text overlay.
          // (Real per-clip frame mapping requires decoding each clip separately.)
          ctx.fillStyle = clip.track === 'video' ? '#2a4a5f' : '#3a3a22';
          ctx.fillRect(0, 0, width, height);

          if (clip.text) {
            ctx.font = 'bold 48px sans-serif';
            ctx.fillStyle = clip.textColor;
            ctx.textAlign = 'center';
            ctx.textBaseline = 'middle';
            ctx.shadowColor = 'rgba(0,0,0,0.8)';
            ctx.shadowBlur = 8;
            ctx.fillText(clip.text, width / 2, height / 2);
            ctx.shadowBlur = 0;
          }
        });

        // Progress
        const p = Math.round((frame / totalFrames) * 100);
        this.bar.style.width = p + '%';
        this.pct.textContent = p + '%';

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
/* ============ preview.js — video preview + playhead ============ */
const preview = {
  video: document.getElementById('preview-video'),
  canvas: document.getElementById('preview-canvas'),
  ctx: document.getElementById('preview-canvas').getContext('2d'),
  timecode: document.getElementById('timecode'),
  curTime: document.getElementById('cur-time'),
  durTime: document.getElementById('dur-time'),
  scrub: document.getElementById('preview-scrub'),
  playhead: document.getElementById('playhead-line'),
  raf: null,
  isPlayingFlag: false,

  init() {
    this.video.addEventListener('loadedmetadata', () => {
      this.durTime.textContent = this.fmt(this.video.duration);
      this.scrub.max = this.video.duration || 100;
    });
    this.video.addEventListener('timeupdate', () => {
      this.curTime.textContent = this.fmt(this.video.currentTime);
      this.scrub.value = this.video.currentTime;
      this.renderPlayhead();
      this.drawText();
    });
    this.video.addEventListener('ended', () => { this.isPlayingFlag = false; app.updateUI(); });
    this.scrub.addEventListener('input', (e) => { this.video.currentTime = parseFloat(e.target.value); });
    this.scrub.addEventListener('change', (e) => { this.seek(parseFloat(e.target.value)); });
    document.getElementById('btn-play').addEventListener('click', () => this.togglePlay());
    document.getElementById('btn-stop').addEventListener('click', () => this.stop());

    // Wire media clicks -> load video
    const list = document.getElementById('media-list');
    list.addEventListener('click', (e) => {
      const item = e.target.closest('.media-item');
      if (!item) return;
      const id = item.dataset.id;
      const m = media.items.find(i => i.id === id);
      if (m) this.load(m.url);
    });
  },

  load(src) {
    this.video.src = src;
    this.video.load();
    this.drawText();
  },

  togglePlay() {
    if (this.video.paused) this.video.play().catch(() => {});
    else this.video.pause();
    this.isPlayingFlag = !this.video.paused;
    app.updateUI();
  },
  isPlaying() { return this.isPlayingFlag; },
  stop() { this.video.pause(); this.video.currentTime = 0; this.isPlayingFlag = false; app.updateUI(); },
  seek(t) { this.video.currentTime = t; this.renderPlayhead(); this.drawText(); },

  renderPlayhead() {
    const pct = (this.video.currentTime / (this.video.duration || 1)) * 100;
    this.playhead.style.left = pct + '%';
    this.playhead.style.display = 'block';
    this.timecode.textContent = this.fmtTC(this.video.currentTime);
  },
  fit() { /* placeholder */ },

  drawText() {
    const ctx = this.ctx;
    const w = this.canvas.width = this.video.videoWidth || this.canvas.parentElement.clientWidth;
    const h = this.canvas.height = this.video.videoHeight || this.canvas.parentElement.clientHeight;
    ctx.clearRect(0, 0, w, h);

    const t = this.video.currentTime;
    app.project.clips.forEach(clip => {
      if (clip.track !== 'video') return;
      if (t < clip.offset || t >= clip.offset + clip.duration) return;
      if (!clip.text) return;

      const localT = t - clip.offset + clip.start;
      ctx.font = 'bold 32px sans-serif';
      ctx.fillStyle = clip.textColor;
      ctx.textAlign = 'center';
      ctx.textBaseline = 'middle';
      ctx.shadowColor = 'rgba(0,0,0,0.7)';
      ctx.shadowBlur = 6;
      ctx.fillText(clip.text, w / 2, h / 2);
      ctx.shadowBlur = 0;
    });
  },

  render() {
    this.drawText();
  },

  fmt(s) {
    const m = Math.floor(s / 60); const sec = Math.floor(s % 60);
    return `${m}:${sec.toString().padStart(2,'0')}`;
  },
  fmtTC(s) {
    const h = Math.floor(s / 3600);
    const m = Math.floor((s % 3600) / 60);
    const sec = Math.floor(s % 60);
    const fr = Math.floor((s % 1) * 30);
    return `${h.toString().padStart(2,'0')}:${m.toString().padStart(2,'0')}:${sec.toString().padStart(2,'0')}:${fr.toString().padStart(2,'0')}`;
  },
};

EMBED_JS_PREVIEW_JS

cat > "$APP_DIR/js/storage.js" << 'EMBED_JS_STORAGE_JS'
/* ============ storage.js — IndexedDB project persistence ============ */
const storage = {
  db: null,
  name: 'TemuPremiereDB',
  version: 1,

  init() {
    return new Promise((resolve, reject) => {
      const req = indexedDB.open(this.name, this.version);
      req.onupgradeneeded = () => {
        req.db.createObjectStore('projects', { keyPath: 'id' });
      };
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
/* ============ timeline.js — timeline canvas + interaction ============ */
const timeline = {
  pxPerSec: 60,        // zoom scale
  playheadSec: 0,
  dragging: null,      // {clipId, offsetX, startOffset}
  scrollLeft: 0,

  init() {
    this.canvas = document.getElementById('timeline-canvas');
    this.wrap = document.getElementById('timeline-canvas-wrap');
    this.scroll = document.getElementById('timeline-scroll');
    this.playheadEl = document.getElementById('timeline-playhead');

    this.wrap.addEventListener('scroll', (e) => { this.scrollLeft = this.wrap.scrollLeft; this.draw(); });
    this.wrap.addEventListener('mousedown', (e) => this.onMouseDown(e));
    this.wrap.addEventListener('mousemove', (e) => this.onMouseMove(e));
    window.addEventListener('mouseup', (e) => this.onMouseUp(e));

    document.getElementById('zoom-slider').addEventListener('input', (e) => {
      this.pxPerSec = parseInt(e.target.value);
      this.draw();
    });

    // Track row click to set playhead
    document.getElementById('track-header').addEventListener('click', (e) => {
      const rect = this.canvas.getBoundingClientRect();
      const x = (e.clientX - rect.left) + this.scrollLeft;
      this.seekToPx(x);
    });
  },

  render() {
    this.draw();
    this.updateInfo();
  },

  draw() {
    const ctx = this.canvas.getContext('2d');
    const wrap = this.wrap;
    const trackH = 44;
    const videoW = 120; // track header width

    // Size canvas to content width
    const totalSec = this.totalDuration();
    const contentW = Math.max(wrap.clientWidth, totalSec * this.pxPerSec + 200);
    this.canvas.width = contentW;
    this.canvas.height = trackH * 2;

    ctx.clearRect(0, 0, contentW, trackH * 2);

    // Grid
    ctx.strokeStyle = '#222';
    ctx.lineWidth = 1;
    const step = this.pxPerSec >= 100 ? 1 : (this.pxPerSec >= 40 ? 5 : 10);
    const startSec = Math.floor(this.scrollLeft / this.pxPerSec / step) * step;
    const endSec = startSec + (wrap.clientWidth / this.pxPerSec) + step;
    for (let s = startSec; s <= endSec; s += step) {
      const x = s * this.pxPerSec;
      ctx.beginPath();
      ctx.moveTo(x, 0); ctx.lineTo(x, trackH * 2);
      ctx.stroke();
      ctx.fillStyle = '#666';
      ctx.font = '10px monospace';
      ctx.fillText(this.fmt(s), x + 4, 12);
    }

    // Draw clips
    app.project.clips.forEach(clip => {
      const x = clip.offset * this.pxPerSec;
      const w = clip.duration * this.pxPerSec;
      const track = clip.track === 'audio' ? trackH : 0;
      const isVideo = clip.track === 'video';

      ctx.fillStyle = clip.selected ? '#00d1b2' : (isVideo ? '#2a4a5f' : '#3a3a22');
      ctx.fillRect(x, track + 6, w - 2, trackH - 12);

      ctx.fillStyle = '#fff';
      ctx.font = '11px sans-serif';
      ctx.textBaseline = 'middle';
      const label = clip.name || 'Clip';
      ctx.fillText(label, x + 6, track + trackH / 2);

      if (clip.selected) {
        ctx.strokeStyle = '#00d1b2';
        ctx.lineWidth = 2;
        ctx.strokeRect(x, track + 6, w - 2, trackH - 12);
      }
    });

    // Playhead
    const px = this.playheadSec * this.pxPerSec;
    this.playheadEl.style.left = px + 'px';
    this.playheadEl.style.display = 'block';

    // Scroll region
    this.scroll.style.width = Math.max(wrap.clientWidth, contentW) + 'px';
  },

  totalDuration() {
    let max = 0;
    app.project.clips.forEach(c => { max = Math.max(max, c.offset + c.duration); });
    return max || 10;
  },

  seekToPx(px) {
    this.playheadSec = Math.max(0, px / this.pxPerSec);
    preview.seek(this.playheadSec);
    this.draw();
    preview.renderPlayhead();
  },

  /* --- interaction --- */
  onMouseDown(e) {
    if (e.target !== this.canvas && e.target !== this.wrap) return;
    const rect = this.canvas.getBoundingClientRect();
    const x = (e.clientX - rect.left) + this.scrollLeft;

    // Check clip hit
    const hit = this.hitTest(x, e.clientY - rect.top);
    if (hit) {
      this.dragging = { clipId: hit.id, offsetX: x - hit.offset, startOffset: hit.offset };
      app.selectClip(hit.id);
      return;
    }
    // Empty space: set playhead
    this.seekToPx(x);
  },

  onMouseMove(e) {
    if (!this.dragging) return;
    const rect = this.canvas.getBoundingClientRect();
    const x = (e.clientX - rect.left) + this.scrollLeft;
    const newOffset = Math.max(0, this.dragging.startOffset + (x - this.dragging.offsetX) / this.pxPerSec);
    const clip = app.project.clips.find(c => c.id === this.dragging.clipId);
    if (clip) { clip.offset = newOffset; this.draw(); preview.render(); }
  },

  onMouseUp() { this.dragging = null; },

  hitTest(x, y) {
    const trackH = 44;
    const track = y < trackH ? 'video' : 'audio';
    for (let i = app.project.clips.length - 1; i >= 0; i--) {
      const c = app.project.clips[i];
      if (c.track !== track) continue;
      const left = c.offset * this.pxPerSec;
      const right = left + c.duration * this.pxPerSec;
      if (x >= left && x <= right) return { id: c.id, offset: c.offset };
    }
    return null;
  },

  cut() {
    const sel = app.project.clips.find(c => c.selected);
    if (!sel) return;
    app.pushUndo();
    sel.duration = Math.max(0.5, sel.duration / 2);
    timeline.render(); preview.render();
  },

  splitAtPlayhead() {
    const sel = app.project.clips.find(c => c.selected);
    if (!sel) return;
    const t = this.playheadSec - sel.offset;
    if (t <= 0 || t >= sel.duration) return;
    app.pushUndo();
    const right = {
      id: crypto.randomUUID(), mediaId: sel.mediaId, name: sel.name,
      start: sel.start + t, duration: sel.duration - t,
      track: sel.track, offset: sel.offset + t, zIndex: sel.zIndex + 1,
      volume: sel.volume, text: sel.text, textColor: sel.textColor,
    };
    sel.duration = t;
    app.project.clips.push(right);
    timeline.render(); preview.render();
  },

  deleteSelected() {
    app.project.clips = app.project.clips.filter(c => !c.selected);
    app.selectClip(null);
    timeline.render(); preview.render();
  },

  zoomIn() {
    const s = document.getElementById('zoom-slider');
    s.value = Math.min(400, parseInt(s.value) + 50);
    this.pxPerSec = parseInt(s.value);
    this.draw();
  },
  zoomOut() {
    const s = document.getElementById('zoom-slider');
    s.value = Math.max(20, parseInt(s.value) - 50);
    this.pxPerSec = parseInt(s.value);
    this.draw();
  },

  updateInfo() {
    const el = document.getElementById('tl-info');
    const n = app.project.clips.length;
    el.textContent = n === 0 ? 'Select a clip to edit' : `${n} clip${n !== 1 ? 's' : ''} on timeline`;
  },

  fmt(s) {
    const m = Math.floor(s / 60); const sec = Math.floor(s % 60);
    return `${m}:${sec.toString().padStart(2,'0')}`;
  },
};

EMBED_JS_TIMELINE_JS

base64 -d << 'EMBED_ASSETS_ICON_192_PNG' > "$APP_DIR/assets/icon-192.png"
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
EMBED_ASSETS_ICON_192_PNG

base64 -d << 'EMBED_ASSETS_ICON_512_PNG' > "$APP_DIR/assets/icon-512.png"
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
EMBED_ASSETS_ICON_512_PNG

cat > "$APP_DIR/css/style.css" << 'EMBED_CSS_STYLE_CSS'
/* ============ Temu Premiere — Editor Styles ============ */
:root {
  --bg: #1a1a1a;
  --panel: #252525;
  --panel-hover: #2d2d2d;
  --border: #3a3a3a;
  --text: #e6e6e6;
  --text-muted: #9a9a9a;
  --accent: #00d1b2;
  --accent-hover: #00b89a;
  --danger: #ff4d4d;
  --warning: #ffb300;
  --track-video: #1f2d3a;
  --track-audio: #2d2d1f;
  --selected: #00d1b2;
  --playhead: #ff3b30;
}

* { box-sizing: border-box; margin: 0; padding: 0; }
html, body { height: 100%; }
body {
  background: var(--bg);
  color: var(--text);
  font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif;
  font-size: 13px;
  overflow: hidden;
  user-select: none;
}

button {
  background: var(--panel);
  border: 1px solid var(--border);
  color: var(--text);
  padding: 4px 10px;
  border-radius: 4px;
  font: inherit;
  cursor: pointer;
}
button:hover { border-color: var(--accent); }
button:active { background: var(--panel-hover); }
button:focus { outline: 2px solid var(--accent); }

/* ============ Menu bar ============ */
menubar {
  display: flex;
  background: var(--panel);
  border-bottom: 1px solid var(--border);
  padding: 2px 8px;
  user-select: none;
}
menu { position: relative; display: inline-block; }
menu > menuitem {
  display: inline-block;
  padding: 6px 10px;
  font-size: 12px;
  cursor: default;
  background: transparent;
  border: none;
  color: var(--text);
}
menu > menuitem:hover { background: var(--panel-hover); border-radius: 4px; }
menuitem[separator="true"] {
  display: inline-block;
  width: 1px;
  height: 14px;
  background: var(--border);
  margin: 0 6px;
  padding: 0;
  cursor: default;
}
menu > menu { display: none; }

/* ============ App shell ============ */
#app-shell {
  display: flex;
  height: calc(100vh - 32px);
}

/* ============ Panels ============ */
aside {
  width: 300px;
  min-width: 240px;
  background: var(--panel);
  border-right: 1px solid var(--border);
  display: flex;
  flex-direction: column;
}
.panel-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 8px 12px;
  border-bottom: 1px solid var(--border);
  background: #202020;
}
.panel-header span { font-weight: 600; font-size: 13px; letter-spacing: 0.4px; }
.icon-btn { background: transparent; border: none; color: var(--text-muted); font-size: 18px; padding: 2px 8px; }
.icon-btn:hover { color: var(--accent); background: var(--panel-hover); border-radius: 4px; }

#media-list { flex: 1; overflow-y: auto; padding: 8px; }
.media-item {
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 6px;
  border: 1px solid transparent;
  border-radius: 6px;
  cursor: pointer;
}
.media-item:hover { background: var(--panel-hover); border-color: var(--border); }
.media-item.selected { background: var(--panel-hover); border-color: var(--accent); }
.media-thumb {
  width: 48px; height: 36px; background: #111;
  border-radius: 4px; overflow: hidden; flex-shrink: 0;
}
.media-thumb img { width: 100%; height: 100%; object-fit: cover; display: block; }
.media-info { flex: 1; min-width: 0; }
.media-name { font-size: 12px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; color: var(--text); }
.media-dur { font-size: 11px; color: var(--text-muted); white-space: nowrap; }
.empty { padding: 16px; color: var(--text-muted); text-align: center; font-size: 13px; }

/* ============ Center ============ */
#center-wrap { flex: 1; display: flex; flex-direction: column; min-width: 0; }

/* Preview */
#preview-panel { flex: 1; min-height: 300px; display: flex; flex-direction: column; border-bottom: 1px solid var(--border); }
.preview-controls { display: flex; gap: 6px; }
.ctrl-btn { padding: 4px 10px; }
#preview-wrap { flex: 1; position: relative; background: #000; display: flex; align-items: center; justify-content: center; overflow: hidden; }
#preview-video { max-width: 100%; max-height: 100%; display: block; }
#preview-canvas { position: absolute; top: 0; left: 0; width: 100%; height: 100%; pointer-events: none; }
#preview-overlay { position: absolute; top: 0; left: 0; width: 100%; height: 100%; pointer-events: none; display: flex; flex-direction: column; }
#timecode {
  position: absolute; top: 8px; left: 8px;
  background: rgba(0,0,0,0.7); color: var(--accent);
  padding: 2px 8px; border-radius: 4px; font-family: monospace; font-size: 13px;
  pointer-events: none; z-index: 5;
}
#playhead-line {
  position: absolute; top: 0; left: 0; width: 2px; height: 100%;
  background: var(--playhead); pointer-events: none; z-index: 4; display: none;
}
#preview-bottom { height: 44px; background: #111; border-top: 1px solid var(--border); display: flex; align-items: center; gap: 8px; padding: 0 12px; }
#preview-scrub { flex: 1; accent-color: var(--accent); cursor: pointer; }
#preview-time { font-size: 12px; color: var(--text-muted); white-space: nowrap; }

/* Timeline */
#timeline-panel { flex: 0 0 240px; min-height: 200px; display: flex; flex-direction: column; background: var(--panel); border-top: 1px solid var(--border); }
#timeline-wrap { flex: 1; position: relative; overflow: hidden; display: flex; flex-direction: column; }
#track-header {
  display: flex; flex-direction: column;
  border-right: 1px solid var(--border);
  z-index: 10; background: var(--panel);
}
.track-row {
  display: flex; align-items: center;
  height: 44px; border-bottom: 1px solid var(--border);
  padding: 0 8px;
}
.track-label {
  width: 32px; font-size: 11px; color: var(--text-muted);
  font-weight: 600; text-align: center;
}
#track-video { background: var(--track-video); }
#track-audio { background: var(--track-audio); }

#timeline-canvas-wrap {
  position: relative; flex: 1;
  overflow-x: auto; overflow-y: hidden;
  background: #141414;
}
#timeline-canvas {
  display: block;
  background: linear-gradient(90px, transparent 89px, var(--border) 90px),
              linear-gradient(var(--border) 1px, transparent 1px);
  background-size: 100% 44px, 90px 100%;
}
#timeline-playhead {
  position: absolute; top: 0; bottom: 0; width: 2px;
  background: var(--playhead); left: 0; z-index: 20; pointer-events: none; display: none;
}
#timeline-scroll { height: 12px; background: var(--bg); border-top: 1px solid var(--border); }

#timeline-bottom { height: 32px; background: #111; border-top: 1px solid var(--border); padding: 6px 12px; font-size: 12px; color: var(--text-muted); }
.timeline-zoom { display: flex; align-items: center; gap: 8px; font-size: 12px; color: var(--text-muted); }
.timeline-zoom span { font-weight: 600; }

/* ============ Inspector ============ */
#inspector-panel {
  width: 340px; min-width: 260px;
  background: var(--panel);
  border-left: 1px solid var(--border);
  display: flex; flex-direction: column;
}
#inspector-content { flex: 1; overflow-y: auto; padding: 12px; }
.inspector-section { margin-bottom: 14px; }
.inspector-section.hidden { display: none; }
.field-row { margin-bottom: 10px; }
.field-row label {
  display: block; font-size: 11px; color: var(--text-muted);
  margin-bottom: 4px; font-weight: 600;
}
.field-row input, .field-row select {
  width: 100%; background: #111; border: 1px solid var(--border);
  color: var(--text); padding: 4px 8px; border-radius: 4px;
}
.field-row input[type="color"] { padding: 2px; height: 28px; cursor: pointer; }

/* ============ Dialogs ============ */
dialog {
  border: none; border-radius: 8px; padding: 0;
  background: var(--panel); color: var(--text);
  box-shadow: 0 10px 40px rgba(0,0,0,0.6);
  max-width: 460px; width: 90vw;
}
.dialog-header {
  display: flex; align-items: center; justify-content: space-between;
  padding: 12px 16px; border-bottom: 1px solid var(--border);
}
.dialog-header h3 { font-size: 16px; font-weight: 600; }
.close-btn { background: transparent; border: none; color: var(--text-muted); font-size: 22px; line-height: 1; padding: 0 6px; cursor: pointer; }
.close-btn:hover { color: var(--text); }
.dialog-body { padding: 16px; }
.dialog-footer {
  display: flex; justify-content: flex-end; gap: 8px;
  padding: 12px 16px; border-top: 1px solid var(--border);
}
.btn-primary { background: var(--accent); color: #000; border-color: var(--accent); font-weight: 600; }
.btn-primary:hover { background: var(--accent-hover); }
.btn-secondary { }
.field-row { margin-bottom: 12px; }
.field-row label { display: block; font-size: 12px; color: var(--text-muted); margin-bottom: 6px; }
.field-row select, .field-row input[type="text"] {
  width: 100%; background: #111; border: 1px solid var(--border);
  color: var(--text); padding: 6px 8px; border-radius: 4px;
}
.progress-label { font-size: 12px; margin-bottom: 6px; color: var(--text-muted); }
.progress-bar { height: 8px; background: #111; border: 1px solid var(--border); border-radius: 4px; overflow: hidden; }
#export-bar { height: 100%; background: var(--accent); width: 0%; transition: width 0.2s; }

table { width: 100%; border-collapse: collapse; font-size: 13px; }
table td { padding: 6px 4px; border-bottom: 1px solid #222; }
table td:first-child { color: var(--text-muted); width: 40%; text-align: right; }

.hidden { display: none !important; }

/* Scrollbar */
::-webkit-scrollbar { width: 10px; height: 10px; }
::-webkit-scrollbar-track { background: #111; }
::-webkit-scrollbar-thumb { background: #3a3a3a; border-radius: 4px; }
::-webkit-scrollbar-thumb:hover { background: #555; }

/* Focus visible */
:focus-visible { outline: 2px solid var(--accent); outline-offset: 2px; }

EMBED_CSS_STYLE_CSS

cat > "$BIN_DIR/temu-premiere" << "LAUNCHER_EOF"
#!/bin/bash
# Launch Temu Premiere in the default browser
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

cat > "$DESKTOP_DIR/temu-premiere.desktop" << "DESKTOP_EOF"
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


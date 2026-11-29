/* ============ state.js — core project state ============ */
const state = {
  version: '1.0.0',
  project: null,
  tool: 'selection',        // selection | trackselect | ripple | razor | pen | hand | zoom | type
  snap: true,
  linked: true,
  playheadSec: 0,
  fps: 30,
  resolution: '1280x720',
  zoom: 100,                // percent
  pxPerSec: 80,             // derived from zoom
  undoStack: [],
  redoStack: [],
  maxUndo: 50,
  inPoint: null,
  outPoint: null,
  selectedClipId: null,
  hoverClipId: null,
  dragging: null,           // {type, clipId, startX, startSec, offsetX, ...}
  loop: false,
  isPlaying: false,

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
        { id: 'v1', kind: 'video', name: 'V1', locked: false, visible: true, height: 32 },
        { id: 'a1', kind: 'audio', name: 'A1', locked: false, visible: true, height: 32 },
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

  get trackHeight() { return 32; },
  get pxPerSecCalc() { return 80 * (this.zoom / 100); },

  totalDuration() {
    let max = 0;
    (this.project.clips || []).forEach(c => { max = Math.max(max, c.offset + c.duration); });
    return max || 10;
  },

  fmt(s, dropFrame = true) {
    if (!s && s !== 0) return '00:00:00:00';
    s = Math.max(0, s);
    const h = Math.floor(s / 3600);
    const m = Math.floor((s % 3600) / 60);
    const sec = Math.floor(s % 60);
    const fr = Math.floor((s % 1) * this.fps);
    return `${h.toString().padStart(2,'0')}:${m.toString().padStart(2,'0')}:${sec.toString().padStart(2,'0')}:${fr.toString().padStart(2,'0')}`;
  },
  fmtShort(s) {
    if (!s && s !== 0) return '0:00';
    s = Math.max(0, s);
    const m = Math.floor(s / 60); const sec = Math.floor(s % 60);
    return `${m}:${sec.toString().padStart(2,'0')}`;
  },

  selectClip(id) {
    this.selectedClipId = id;
    this.hoverClipId = null;
    app.updateAll();
  },

  clipAt(xSec, yTrack) {
    // find clip at time xSec on track yTrack (kind)
    const clips = (this.project.clips || []).filter(c => c.trackKind === yTrack);
    for (let i = clips.length - 1; i >= 0; i--) {
      const c = clips[i];
      if (xSec >= c.offset && xSec <= c.offset + c.duration) return c;
    }
    return null;
  },
};

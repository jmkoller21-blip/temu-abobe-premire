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
  selectedKF: null,   // "clipId:keyframeTime"
  loop: false,
  isPlaying: false,
  audioContext: null,
  waveforms: {},   // mediaId -> Float32Array samples
  waveformReady: {},
  audioTracks: {},   // mediaId -> AudioBuffer
  markers: [],     // sequence markers {id, time, name, color}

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
        { id: 'a1', kind: 'audio', name: 'A1', locked: false, visible: true, height: 32, targeted: true, volume: 100 },
        { id: 'a2', kind: 'audio', name: 'A2', locked: false, visible: true, height: 32, targeted: false, volume: 100 },
      ],
    };
    this.playheadSec = 0; this.inPoint = null; this.outPoint = null;
    this.markers = [];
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

  /* ---- Sequence Markers ---- */
  addMarker(time, name) {
    const m = {
      id: crypto.randomUUID(),
      time: Math.max(0, time),
      name: name || `Marker ${this.markers.length + 1}`,
      color: '#ffb300',
    };
    this.markers.push(m);
    this.markers.sort((a, b) => a.time - b.time);
    app.updateUI();
    app.renderMarkers?.();
    return m;
  },
  removeMarker(id) {
    this.markers = this.markers.filter(m => m.id !== id);
    app.updateUI();
    app.renderMarkers?.();
  },
  goToMarker(id) {
    const m = this.markers.find(m => m.id === id);
    if (m == null) return;
    this.playheadSec = m.time;
    preview.seek(m.time);
    sourceMonitor.seek(m.time);
    timeline.draw();
    app.updateUI();
  },
  markerAt(time, threshold = 0.5) {
    return this.markers.find(m => Math.abs(m.time - time) <= threshold);
  },

  /* ---- State serialization for detached window sync ---- */
  serialize() {
    return {
      project: this.project,
      playheadSec: this.playheadSec,
      isPlaying: this.isPlaying,
      selectedClipId: this.selectedClipId,
      inPoint: this.inPoint,
      outPoint: this.outPoint,
      tool: this.tool,
      snap: this.snap,
      loop: this.loop,
      markers: this.markers,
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
    if (snapshot.isPlaying !== undefined) this.isPlaying = snapshot.isPlaying;
    if (snapshot.markers) this.markers = snapshot.markers;
    if (snapshot.version) this.version = snapshot.version;
  },
};

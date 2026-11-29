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

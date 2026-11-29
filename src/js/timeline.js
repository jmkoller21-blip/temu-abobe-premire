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

/* ============ timeline.js — Multi-track Timeline ============ */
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
  dragging: null,  // {type:'move'|'trim'|'razor'|'scroll', clipId, startX, startSec, offsetX}
  hoverClip: null,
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
      this.drawRuler(); this.draw();
    });
    document.getElementById('zoom-slider').addEventListener('input', (e) => {
      state.zoom = parseInt(e.target.value);
      this.zoomVal.textContent = state.zoom + '%';
      this.drawRuler(); this.draw();
    });
    // keyboard
    window.addEventListener('keydown', (e) => {
      if (e.key.toLowerCase() === 'v') { e.preventDefault(); this.setTool('selection'); }
      if (e.key.toLowerCase() === 'c') { e.preventDefault(); this.setTool('razor'); }
      if (e.key.toLowerCase() === 'a') { e.preventDefault(); this.setTool('trackselect'); }
      if (e.key === 's') { e.preventDefault(); this.snapToggle(); }
      if (e.key === 'S') { e.preventDefault(); this.splitAtPlayhead(); }
    });
    this.drawRuler();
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
    state.project.tracks.push({ id: 'v'+n, kind:'video', name:'V'+n, locked:false, visible:true, height:32 });
    this.drawRuler(); this.draw();
  },
  addAudioTrack() {
    state.pushUndo();
    const n = (state.project.tracks.filter(t=>t.kind==='audio').length) + 1;
    state.project.tracks.push({ id: 'a'+n, kind:'audio', name:'A'+n, locked:false, visible:true, height:32 });
    this.drawRuler(); this.draw();
  },

  drawRuler() {
    const ruler = this.ruler;
    const px = state.pxPerSecCalc;
    const wrap = this.wrap;
    ruler.style.width = Math.max(wrap.clientWidth, this.totalDuration() * px + 200) + 'px';
    // clear and redraw tick marks via CSS gradient is in CSS; we just size it
    ruler.innerHTML = '';
    const step = px >= 160 ? 1 : (px >= 80 ? 5 : 10);
    const startSec = Math.floor(wrap.scrollLeft / px / step) * step;
    const endSec = startSec + (wrap.clientWidth / px) + step;
    const frag = document.createDocumentFragment();
    for (let s = startSec; s <= endSec; s += step) {
      const div = document.createElement('div');
      div.style.position = 'absolute';
      div.style.left = (s * px) + 'px';
      div.style.width = '1px';
      div.style.top = '0'; div.style.bottom = '0';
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

  draw() {
    const now = performance.now();
    if (now - this.lastRenderTime < 16 && !this.dragging) return;
    this.lastRenderTime = now;

    const ctx = this.ctx;
    const wrap = this.wrap;
    const px = state.pxPerSecCalc;
    const trackH = state.trackHeight;
    const headerW = 60;
    const rulerH = 30;

    const dur = this.totalDuration();
    const contentW = Math.max(wrap.clientWidth, dur * px + 200);
    const contentH = rulerH + (state.project.tracks.reduce((sum,t)=>sum+(t.visible?t.height:0),0)) + 10;
    this.canvas.width = contentW;
    this.canvas.height = contentH;
    this.wrap.style.height = contentH + 'px';
    // scroll width
    this.wrap.style.width = Math.max(wrap.clientWidth, contentW) + 'px';

    ctx.clearRect(0, 0, contentW, contentH);

    // draw clips per track
    let y = rulerH;
    state.project.tracks.forEach(trk => {
      if (!trk.visible) { y += trk.height; return; }
      const trackClips = (state.project.clips || []).filter(c => c.trackId === trk.id).sort((a,b)=>a.zIndex-b.zIndex);
      trackClips.forEach(clip => {
        const x = clip.offset * px;
        const wdt = Math.max(clip.duration * px, 6);
        const isVideo = trk.kind === 'video';
        const sel = clip.id === state.selectedClipId;
        const hov = clip.id === this.hoverClip;
        ctx.fillStyle = sel ? varSelected() : (isVideo ? '#2a4a5f' : '#3a3a22');
        if (hov) ctx.fillStyle = '#4a6a7f';
        ctx.fillRect(x, y + 5, wdt - 2, trk.height - 10);
        // label
        ctx.fillStyle = '#fff'; ctx.font = '11px sans-serif'; ctx.textBaseline = 'middle';
        ctx.fillText(clip.name || 'Clip', x + 5, y + trk.height/2);
        // selected border
        if (sel) {
          ctx.strokeStyle = '#00d1b2'; ctx.lineWidth = 2;
          ctx.strokeRect(x, y + 5, wdt - 2, trk.height - 10);
        }
        // duration badge
        ctx.fillStyle = 'rgba(0,0,0,0.5)'; ctx.font = '10px sans-serif';
        ctx.fillText(state.fmtShort(clip.duration), x + wdt - 30, y + trk.height - 6);
      });
      y += trk.height;
    });

    // playhead
    const pxPos = state.playheadSec * px;
    this.playheadEl.style.left = pxPos + 'px';
    this.playheadEl.style.top = rulerH + 'px';
    this.playheadEl.style.height = (contentH - rulerH) + 'px';
    this.playheadEl.style.display = 'block';

    // markers (in/out on timeline)
    this.markersEl.innerHTML = '';
    if (state.inPoint != null) {
      const d = document.createElement('div');
      d.style.position='absolute'; d.style.left=(state.inPoint*px)+'px'; d.style.top=rulerH+'px';
      d.style.bottom='0'; d.style.width='2px'; d.style.background='#ffb300'; d.style.zIndex=15;
      this.markersEl.appendChild(d);
    }
    if (state.outPoint != null) {
      const d = document.createElement('div');
      d.style.position='absolute'; d.style.left=(state.outPoint*px)+'px'; d.style.top=rulerH+'px';
      d.style.bottom='0'; d.style.width='2px'; d.style.background='#ffb300'; d.style.zIndex=15;
      this.markersEl.appendChild(d);
    }

    // track headers
    this.drawTrackHeaders(rulerH);
  },
  drawTrackHeaders(rulerH) {
    const trackH = state.trackHeight;
    this.trackHeader.innerHTML = '';
    let y = rulerH;
    state.project.tracks.forEach(trk => {
      if (!trk.visible) { y += trk.height; return; }
      const row = document.createElement('div');
      row.className = 'track-row ' + trk.kind;
      row.style.height = trk.height + 'px';
      row.innerHTML = `
        <span style="flex:1;overflow:hidden;text-overflow:ellipsis;">${trk.name}</span>
        <span class="track-eye" title="Toggle visibility">&#x1F441;</span>
        <span class="track-lock" title="Lock track">&#x1F512;</span>
      `;
      this.trackHeader.appendChild(row);
      y += trk.height;
    });
  },

  /* ----- interaction ----- */
  onMouseDown(e) {
    if (e.target !== this.canvas && e.target !== this.wrap && e.target !== this.ruler) return;
    const rect = this.canvas.getBoundingClientRect();
    const x = (e.clientX - rect.left) + this.wrap.scrollLeft;
    const y = (e.clientY - rect.top) + (this.wrap.scrollTop || 0);
    const px = state.pxPerSecCalc;
    const t = x / px;

    // ruler click: set playhead
    if (y < 30) {
      state.playheadSec = Math.max(0, t);
      preview.seek(state.playheadSec);
      sourceMonitor.seek(state.playheadSec);
      this.draw(); app.updateUI();
      return;
    }

    // find clip under cursor
    const trackY = y - 30;
    let ty = 30;
    const hit = (state.project.clips || []).slice().reverse().find(clip => {
      const trk = state.project.tracks.find(t => t.id === clip.trackId);
      if (!trk || !trk.visible) return false;
      if (trackY < ty || trackY > ty + trk.height) { ty += trk.height; return false; }
      ty += trk.height;
      const left = clip.offset * px;
      const right = left + clip.duration * px;
      return x >= left && x <= right;
    });

    if (state.tool === 'razor' && hit) {
      state.pushUndo();
      this.splitClip(hit, t);
      this.draw(); preview.render();
      return;
    }

    if (hit) {
      state.selectClip(hit.id);
      state.dragging = { type: 'move', clipId: hit.id, startX: x, startSec: hit.offset, offsetX: x };
      this.draw();
      return;
    }
    // empty space: set playhead
    state.playheadSec = Math.max(0, t);
    state.selectClip(null);
    preview.seek(state.playheadSec);
    sourceMonitor.seek(state.playheadSec);
    this.draw(); app.updateUI();
  },

  onMouseMove(e) {
    if (!state.dragging) {
      // hover detection
      const rect = this.canvas.getBoundingClientRect();
      const x = (e.clientX - rect.left) + this.wrap.scrollLeft;
      const y = (e.clientY - rect.top) + (this.wrap.scrollTop || 0);
      const px = state.pxPerSecCalc;
      const trackY = y - 30;
      let ty = 30;
      let hover = null;
      for (const clip of state.project.clips || []) {
        const trk = state.project.tracks.find(t => t.id === clip.trackId);
        if (!trk || !trk.visible) continue;
        if (trackY < ty || trackY > ty + trk.height) { ty += trk.height; continue; }
        ty += trk.height;
        if (x >= clip.offset*px && x <= (clip.offset+clip.duration)*px) { hover = clip; }
      }
      this.hoverClip = hover ? hover.id : null;
      this.draw();
      return;
    }
    const rect = this.canvas.getBoundingClientRect();
    const x = (e.clientX - rect.left) + this.wrap.scrollLeft;
    const px = state.pxPerSecCalc;
    let newSec = (x - state.dragging.startX) / px + state.dragging.startSec;
    if (state.snap) {
      newSec = Math.round(newSec * 10) / 10;
    }
    newSec = Math.max(0, newSec);
    const clip = state.project.clips.find(c => c.id === state.dragging.clipId);
    if (clip) {
      clip.offset = newSec;
      state.playheadSec = newSec;
      this.draw(); preview.render(); app.updateUI();
    }
  },

  onMouseUp() { state.dragging = null; this.draw(); },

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
  updateInfo() {
    const el = document.getElementById('tl-status');
    const n = (state.project.clips||[]).length;
    el.textContent = n === 0 ? 'Select a clip to edit properties' : n + ' clip' + (n!==1?'s':'') + ' on sequence';
  },
};
function varSelected() { return '#00d1b2'; }

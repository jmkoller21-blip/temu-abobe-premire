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
  dragging: null,   // {type:'move'|'trimL'|'trimR'|'razor'|'rippleTrim'|'roll'|'slip'|'slide', ...}
  hoverClip: null,
  hoverEdge: null,  // 'l'|'r'|null
  lastRenderTime: 0,
  minDur: 0.5,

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
      if (e.key.toLowerCase() === 'b') { e.preventDefault(); this.setTool('ripple'); }
      if (e.key.toLowerCase() === 'r') { e.preventDefault(); this.setTool('roll'); }
      if (e.key.toLowerCase() === 'y') { e.preventDefault(); this.setTool('slip'); }
      if (e.key.toLowerCase() === 'u') { e.preventDefault(); this.setTool('slide'); }
      if (e.key.toLowerCase() === 'm') { e.preventDefault(); this.addMarker(); }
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
    audioMixer.renderStrips?.();
  },
  addAudioTrack() {
    state.pushUndo();
    const n = (state.project.tracks.filter(t=>t.kind==='audio').length) + 1;
    state.project.tracks.push({ id: 'a'+n, kind:'audio', name:'A'+n, locked:false, visible:true, height:32, targeted:false, volume:100 });
    this.drawRuler(); this.drawTrackHeaders(); this.draw();
    audioMixer.renderStrips?.();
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
        // waveform for audio clips (real peaks)
        if (!isVideo) {
          const peaks = audio.getClipPeaks(clip);
          if (peaks) {
            ctx.fillStyle = 'rgba(120,160,90,0.8)';
            const segW = Math.max((wdt - 4) / peaks.length, 1);
            for (let s = 0; s < peaks.length; s++) {
              const h = Math.max(peaks[s] * (trk.height - 14), 2);
              ctx.fillRect(x + 2 + s * segW, y + trk.height/2 - h/2 + 3, segW - 0.5, h);
            }
          } else {
            ctx.fillStyle = 'rgba(120,160,90,0.7)';
            const segs = 12;
            const segW = Math.max((wdt - 4) / segs, 2);
            for (let s = 0; s < segs; s++) {
              const h = 4 + (s % 3) * 5;
              ctx.fillRect(x + 4 + s * segW, y + trk.height/2 - h/2 + 2, segW - 1, h);
            }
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

        // ---- Keyframe track under clip ----
        const kfY = y + trk.height - 4;
        ctx.fillStyle = '#333';
        ctx.fillRect(x + 1, kfY, wdt - 2, 3);
        const kfs = state.getKeyframes(clip.id, 'opacity');
        kfs.forEach(kf => {
          const kfX = x + (kf.t / clip.duration) * (wdt - 2);
          const isSelectedKF = state.selectedKF === clip.id + ':' + kf.t;
          ctx.fillStyle = isSelectedKF ? '#00d1b2' : '#fff';
          ctx.beginPath();
          ctx.moveTo(kfX, kfY + 3);
          ctx.lineTo(kfX + 4, kfY + 7);
          ctx.lineTo(kfX, kfY + 11);
          ctx.lineTo(kfX - 4, kfY + 7);
          ctx.closePath();
          ctx.fill();
          ctx.strokeStyle = '#000'; ctx.lineWidth = 1; ctx.stroke();
        });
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
    // Sequence markers (teal)
    (state.markers || []).forEach(m => {
      const d = document.createElement('div');
      d.style.position='absolute'; d.style.left=(m.time*px)+'px'; d.style.top=rulerH+'px';
      d.style.bottom='0'; d.style.width='3px'; d.style.background=m.color||'#00d1b2'; d.style.zIndex=15;
      d.title = m.name;
      this.markersEl.appendChild(d);
    });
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

      // Check keyframe track area (bottom 4px of clip row)
      const kfTrackTop = ty - 4;
      const kfTrackBottom = ty;
      if (y >= kfTrackTop && y <= kfTrackBottom) {
        const px = state.pxPerSecCalc;
        const left = clip.offset * px;
        const right = left + clip.duration * px;
        if (x >= left && x <= right) {
          // Click on keyframe track - add or remove keyframe
          const kfTime = (x - left) / (right - left) * clip.duration;
          const existingKFs = state.getKeyframes(clip.id, 'opacity');
          const existing = existingKFs.find(k => Math.abs(k.t - kfTime) < 0.05);
          state.pushUndo();
          if (existing) {
            state.removeKeyframe(clip.id, 'opacity', existing.t);
          } else {
            const val = state.getKeyframeValue(clip.id, 'opacity', kfTime) || 100;
            state.addKeyframe(clip.id, 'opacity', kfTime, val);
          }
          state.selectedKF = clip.id + ':' + kfTime;
          this.draw(); preview.render();
          return;
        }
      }

      if (trackY < ty - trk.height || trackY > ty) { ty += trk.height; continue; }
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

    /* ---- Roll tool: move the edit point between two adjacent clips ---- */
    if (state.tool === 'roll' && hit) {
      const px = state.pxPerSecCalc;
      const left = hit.offset * px;
      const right = left + hit.duration * px;
      let neighbor = null, pivotSec = 0;
      if (Math.abs(x - right) < 10) {
        neighbor = this.neighborClip(hit, 'next');
        pivotSec = hit.offset + hit.duration;
      } else if (Math.abs(x - left) < 10) {
        neighbor = this.neighborClip(hit, 'prev');
        pivotSec = hit.offset;
      }
      if (neighbor) {
        state.pushUndo();
        state.selectClip(hit.id);
        state.dragging = {
          type: 'roll', clipId: hit.id, neighborId: neighbor.id,
          startX: x, pivotSec, pivotX: x,
        };
        this.draw();
        return;
      }
    }

    if (hit && hitEdge && state.tool === 'selection') {
      state.pushUndo();
      state.selectClip(hit.id);
      state.dragging = { type: 'trim', clipId: hit.id, edge: hitEdge, startX: x, startSec: hit.offset, startDur: hit.duration, startLeft: hit.offset };
      this.draw();
      return;
    }

    if (hit && hitEdge && state.tool === 'ripple') {
      state.pushUndo();
      state.selectClip(hit.id);
      state.dragging = { type: 'rippleTrim', clipId: hit.id, edge: hitEdge, startX: x, startSec: hit.offset, startDur: hit.duration };
      this.draw();
      return;
    }

    /* ---- Slip tool: change source in-point without moving timeline position ---- */
    if (state.tool === 'slip' && hit) {
      state.pushUndo();
      state.selectClip(hit.id);
      state.dragging = { type: 'slip', clipId: hit.id, startX: x, startSource: hit.start || 0 };
      this.draw();
      return;
    }

    /* ---- Slide tool: move clip, absorb with neighbors on either side ---- */
    if (state.tool === 'slide' && hit) {
      const prev = this.neighborClip(hit, 'prev');
      const next = this.neighborClip(hit, 'next');
      state.pushUndo();
      state.selectClip(hit.id);
      state.dragging = {
        type: 'slide', clipId: hit.id, startX: x, startOffset: hit.offset,
        prevId: prev ? prev.id : null, nextId: next ? next.id : null,
        nextEnd: next ? next.offset + next.duration : null,
      };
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
      } else if (state.tool === 'roll') {
        this.canvas.style.cursor = 'ew-resize';
      } else if (state.tool === 'slip') {
        this.canvas.style.cursor = 'ew-resize';
      } else if (state.tool === 'slide') {
        this.canvas.style.cursor = 'move';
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
    } else if (d.type === 'rippleTrim') {
      const clip = state.project.clips.find(c => c.id === d.clipId);
      if (!clip) return;
      const trk = state.project.tracks.find(t => t.id === clip.trackId);
      if (d.edge === 'r') {
        let newRight = (x - d.startX) / px + d.startSec + d.startDur;
        if (state.snap) newRight = Math.round(newRight * 10) / 10;
        newRight = Math.max(newRight, clip.offset + 0.5);
        const durChange = newRight - (clip.offset + clip.duration);
        clip.duration = Math.max(0.5, newRight - clip.offset);
        // Ripple: move all subsequent clips on same track
        state.project.clips.forEach(c => {
          if (c.id !== clip.id && c.trackId === clip.trackId && c.offset >= clip.offset + clip.duration) {
            c.offset += durChange;
          }
        });
      } else if (d.edge === 'l') {
        let newOffset = (x - d.startX) / px + d.startSec;
        if (state.snap) newOffset = Math.round(newOffset * 10) / 10;
        const maxOffset = clip.offset + clip.duration - 0.5;
        newOffset = Math.min(newOffset, maxOffset);
        const durChange = newOffset - clip.offset;
        const oldOffset = clip.offset;
        clip.start += durChange;
        clip.offset = newOffset;
        clip.duration = Math.max(0.5, clip.duration - durChange);
        // Ripple: move all subsequent clips on same track
        state.project.clips.forEach(c => {
          if (c.id !== clip.id && c.trackId === clip.trackId && c.offset >= oldOffset) {
            c.offset += durChange;
          }
        });
      }
    } else if (d.type === 'roll') {
      const clip = state.project.clips.find(c => c.id === d.clipId);
      const neighbor = state.project.clips.find(c => c.id === d.neighborId);
      if (!clip || !neighbor) return;
      const px = state.pxPerSecCalc;
      const delta = (x - d.startX) / px;
      const newBoundary = d.pivotSec + delta;
      // Determine which side of the boundary the clicked clip was on:
      // neighborIsNext means neighbor is to the right (boundary = clip's right edge).
      const neighborIsNext = neighbor.offset >= clip.offset;
      if (neighborIsNext) {
        // boundary = clip's right edge = neighbor's left edge; neighbor's end stays fixed
        const neighborEnd = neighbor.offset + neighbor.duration;
        clip.duration = Math.max(this.minDur, newBoundary - clip.offset);
        neighbor.offset = newBoundary;
        neighbor.duration = Math.max(this.minDur, neighborEnd - newBoundary);
        neighbor.start = (neighbor.start || 0) + (newBoundary - d.pivotSec);
      } else {
        // boundary = neighbor's right edge = clip's left edge; clip's end stays fixed
        const clipEnd = clip.offset + clip.duration;
        neighbor.duration = Math.max(this.minDur, newBoundary - neighbor.offset);
        clip.offset = newBoundary;
        clip.duration = Math.max(this.minDur, clipEnd - newBoundary);
        clip.start = (clip.start || 0) + (newBoundary - d.pivotSec);
      }
    } else if (d.type === 'slip') {
      const clip = state.project.clips.find(c => c.id === d.clipId);
      if (!clip) return;
      const media = project.items.find(m => m.id === clip.mediaId);
      const maxStart = media ? media.duration - clip.duration : 0;
      let newStart = d.startSource + (x - d.startX) / px;
      newStart = Math.max(0, Math.min(newStart, maxStart > 0 ? maxStart : 0));
      clip.start = newStart;
    } else if (d.type === 'slide') {
      const clip = state.project.clips.find(c => c.id === d.clipId);
      const prev = d.prevId ? state.project.clips.find(c => c.id === d.prevId) : null;
      const next = d.nextId ? state.project.clips.find(c => c.id === d.nextId) : null;
      if (!clip) return;
      const px = state.pxPerSecCalc;
      const newOffset = Math.max(0, d.startOffset + (x - d.startX) / px);
      const clipEnd = newOffset + clip.duration;
      const nextEnd = d.nextEnd != null ? d.nextEnd : (next ? next.offset + next.duration : clipEnd);
      // move clip
      clip.offset = newOffset;
      // absorb left: prev ends where clip begins
      if (prev) {
        prev.duration = Math.max(this.minDur, newOffset - prev.offset);
      }
      // absorb right: next starts where clip ends, next's end fixed
      if (next) {
        next.offset = clipEnd;
        next.duration = Math.max(this.minDur, nextEnd - next.offset);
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

  /* ---- adjacent-clip helpers on the same track ---- */
  clipsOnTrack(trackId) {
    return (state.project.clips || [])
      .filter(c => c.trackId === trackId)
      .sort((a, b) => a.offset - b.offset);
  },
  neighborClip(clip, dir) {
    const list = this.clipsOnTrack(clip.trackId);
    const i = list.findIndex(c => c.id === clip.id);
    if (dir === 'prev') return list[i - 1];
    if (dir === 'next') return list[i + 1];
    return null;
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
  addMarker() {
    state.addMarker(state.playheadSec, `Marker ${(state.markers || []).length + 1}`);
    this.draw();
  },
  render() { this.draw(); },
};

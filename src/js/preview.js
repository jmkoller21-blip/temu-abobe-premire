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

      // Keyframe-interpolated values at time t
      const opacity = state.getKeyframeValue(clip.id, 'opacity', t) !== null
        ? state.getKeyframeValue(clip.id, 'opacity', t) : (clip.opacity || 100);
      const scale = state.getKeyframeValue(clip.id, 'scale', t) !== null
        ? state.getKeyframeValue(clip.id, 'scale', t) : (clip.scale || 100);
      const xPos = state.getKeyframeValue(clip.id, 'position', t) !== null
        ? state.getKeyframeValue(clip.id, 'position', t) : (clip.x || 0);
      const yPos = state.getKeyframeValue(clip.id, 'position', t) !== null
        ? state.getKeyframeValue(clip.id, 'position', t) : (clip.y || 0);
      const rotation = state.getKeyframeValue(clip.id, 'rotation', t) !== null
        ? state.getKeyframeValue(clip.id, 'rotation', t) : (clip.rotation || 0);

      const sc = scale / 100;
      const drawW = cw * sc, drawH = ch * sc;
      const dx = w/2 + xPos - drawW/2;
      const dy = h/2 + yPos - drawH/2;
      ctx.globalAlpha = opacity/100;
      ctx.drawImage(clipVid, dx, dy, drawW, drawH);
      ctx.globalAlpha = 1;

      // Text overlay
      if (clip.text) {
        ctx.save();
        const rot = state.getKeyframeValue(clip.id, 'rotation', t);
        ctx.translate(w/2 + xPos, h/2 + yPos);
        ctx.rotate((rot !== null ? rot : (clip.rotation||0)) * Math.PI/180);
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

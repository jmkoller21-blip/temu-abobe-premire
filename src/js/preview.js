/* ============ preview.js — Program Monitor ============ */
const preview = {
  video: document.getElementById('program-video'),
  canvas: document.getElementById('program-canvas'),
  ctx: document.getElementById('program-canvas').getContext('2d'),
  timecode: document.getElementById('program-timecode'),
  playhead: document.getElementById('program-playhead'),
  scrub: document.getElementById('program-scrub'),
  raf: null, isPlayingFlag: false,

  init() {
    this.video.addEventListener('loadedmetadata', () => {
      this.scrub.max = this.video.duration || 100;
      document.getElementById('prog-duration').textContent = state.fmt(this.video.duration);
    });
    this.video.addEventListener('timeupdate', () => {
      this.curTimeText(); this.scrub.value = this.video.currentTime;
      this.renderPlayhead(); this.drawText();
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
    } else {
      this.video.pause(); this.isPlayingFlag = false;
    }
    app.updateUI();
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
    this.video.playbackRate = dir;
    this.video.play().catch(() => {});
    this.isPlayingFlag = true;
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
  drawText() {
    const ctx = this.ctx;
    const w = this.canvas.width = this.video.videoWidth || this.canvas.parentElement.clientWidth;
    const h = this.canvas.height = this.video.videoHeight || this.canvas.parentElement.clientHeight;
    ctx.clearRect(0, 0, w, h);
    const t = state.playheadSec;
    state.project.clips.forEach(clip => {
      if (clip.trackKind !== 'video') return;
      if (t < clip.offset || t >= clip.offset + clip.duration) return;
      if (!clip.text) return;
      const localT = t - clip.offset + clip.start;
      ctx.save();
      ctx.translate(w/2, h/2);
      ctx.rotate((clip.rotation || 0) * Math.PI / 180);
      ctx.scale(clip.scale/100, clip.scale/100);
      ctx.font = 'bold 40px sans-serif';
      ctx.fillStyle = clip.textColor || '#ffffff';
      ctx.textAlign = 'center'; ctx.textBaseline = 'middle';
      ctx.shadowColor = 'rgba(0,0,0,0.8)'; ctx.shadowBlur = 8;
      ctx.fillText(clip.text, clip.x || 0, clip.y || 0);
      ctx.restore();
    });
    // Lumetri color filter applied via CSS filter on canvas
    const f = lumetri.currentFilter();
    if (f) this.canvas.style.filter = f;
    else this.canvas.style.filter = 'none';
  },
  render() { this.drawText(); },
  fit() {},
  renderRange() { /* placeholder */ },
};

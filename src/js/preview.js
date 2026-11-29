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

/* ============ export.js — Export Media ============ */
const exportMod = {
  dialog: document.getElementById('export-dialog'),
  progress: document.getElementById('export-progress'),
  bar: document.getElementById('export-bar'),
  pct: document.getElementById('export-pct'),
  btn: document.getElementById('btn-export-start'),

  init() {
    this.btn.addEventListener('click', () => this.start());
  },
  open() {
    document.getElementById('export-name').value = (state.project.name || 'export') + '.mp4';
    this.progress.classList.add('hidden');
    this.btn.disabled = false;
    this.dialog.showModal();
  },
  close() { this.dialog.close(); },
  async start() {
    const preset = document.getElementById('export-preset').value;
    const name = document.getElementById('export-name').value || 'export.mp4';
    const width = preset === '720p' ? 1280 : (preset === '1080p' ? 1920 : 3840);
    const height = preset === '720p' ? 720 : (preset === '1080p' ? 1080 : 2160);
    const fps = 30;
    const duration = timeline.totalDuration();
    if (!duration || state.project.clips.length === 0) {
      alert('Nothing on the timeline to export.');
      return;
    }
    this.btn.disabled = true;
    this.progress.classList.remove('hidden');
    this.bar.style.width = '0%'; this.pct.textContent = '0';
    try {
      const blob = await this.renderExport(width, height, fps, duration);
      this.saveBlob(blob, name);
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
      const nextFrame = () => {
        const t = frame * step();
        if (t > duration) { recorder.stop(); return; }
        ctx.fillStyle = '#000'; ctx.fillRect(0, 0, width, height);
        state.project.clips.forEach(clip => {
          if (clip.trackKind !== 'video') return;
          if (t < clip.offset || t >= clip.offset + clip.duration) return;
          ctx.fillStyle = '#2a4a5f';
          ctx.fillRect(0, 0, width, height);
          if (clip.text) {
            ctx.font = 'bold 48px sans-serif';
            ctx.fillStyle = clip.textColor || '#ffffff';
            ctx.textAlign = 'center'; ctx.textBaseline = 'middle';
            ctx.shadowColor = 'rgba(0,0,0,0.8)'; ctx.shadowBlur = 8;
            ctx.fillText(clip.text, width/2 + (clip.x||0), height/2 + (clip.y||0));
            ctx.shadowBlur = 0;
          }
        });
        const p = Math.round((frame / totalFrames) * 100);
        this.bar.style.width = p + '%'; this.pct.textContent = p + '%';
        frame++;
        requestAnimationFrame(nextFrame);
      };
      const step = () => 1 / fps;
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

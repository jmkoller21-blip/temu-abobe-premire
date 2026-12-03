/* ============ export.js — Export Media (real frame compositing) ============ */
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
      const step = 1 / fps;
      // cache clip video elements
      const clipVids = {};
      const getVid = (mediaId) => {
        if (clipVids[mediaId]) return clipVids[mediaId];
        const v = document.createElement('video');
        v.muted = true; v.playsinline = true;
        const media = project.items.find(m => m.id === mediaId);
        v.src = media ? media.url : '';
        clipVids[mediaId] = v;
        return v;
      };
      const nextFrame = () => {
        const t = frame * step;
        if (t > duration) { recorder.stop(); return; }
        ctx.fillStyle = '#000'; ctx.fillRect(0, 0, width, height);
        const clip = state.topVideoClipAt(t);
        if (clip) {
          const media = project.items.find(m => m.id === clip.mediaId);
          const v = getVid(clip.mediaId);
          const localT = t - clip.offset + clip.start;
          if (localT >= 0 && media && v.readyState >= 1 && v.videoWidth) {
            v.currentTime = localT;
            const cw = v.videoWidth, ch = v.videoHeight;
            const scale = (clip.scale||100)/100;
            const drawW = cw*scale, drawH = ch*scale;
            const dx = width/2 + (clip.x||0) - drawW/2;
            const dy = height/2 + (clip.y||0) - drawH/2;
            ctx.globalAlpha = (clip.opacity||100)/100;
            ctx.drawImage(v, dx, dy, drawW, drawH);
            ctx.globalAlpha = 1;
          }
          if (clip.text) {
            ctx.save();
            ctx.translate(width/2 + (clip.x||0), height/2 + (clip.y||0));
            ctx.rotate((clip.rotation||0)*Math.PI/180);
            ctx.font = 'bold 48px sans-serif';
            ctx.fillStyle = clip.textColor || '#ffffff';
            ctx.textAlign='center'; ctx.textBaseline='middle';
            ctx.shadowColor='rgba(0,0,0,0.8)'; ctx.shadowBlur=8;
            ctx.fillText(clip.text, 0, 0);
            ctx.restore();
          }
        }
        // Apply Lumetri colour wheels to the finished frame (same grade as the preview)
        if (typeof lumetri !== 'undefined' && lumetri.hasWheels()) {
          lumetri.applyWheels(ctx, width, height);
        }
        const p = Math.round((frame / totalFrames) * 100);
        this.bar.style.width = p + '%'; this.pct.textContent = p + '%';
        frame++;
        requestAnimationFrame(nextFrame);
      };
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

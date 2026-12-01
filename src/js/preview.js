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

  /* Real compositing: find clips at time t, handle cross-dissolve on overlaps */
  drawFrame(t) {
    const ctx = this.ctx;
    const wrap = this.canvas.parentElement;
    const w = this.canvas.width = wrap.clientWidth || 960;
    const h = this.canvas.height = wrap.clientHeight || 540;
    ctx.clearRect(0, 0, w, h);

    const clipsAtT = (state.project.clips || [])
      .filter(c => c.trackKind === 'video')
      .filter(c => {
        const trk = state.project.tracks.find(t => t.id === c.trackId);
        return trk && trk.visible && t >= c.offset && t <= c.offset + c.duration;
      })
      .sort((a,b) => a.zIndex - b.zIndex);

    if (clipsAtT.length === 0) {
      ctx.fillStyle = '#0a0a0a'; ctx.fillRect(0,0,w,h);
      ctx.fillStyle = '#444'; ctx.font = '16px sans-serif'; ctx.textAlign='center';
      ctx.fillText('No clip at playhead', w/2, h/2);
      this.curTimeText();
      return;
    }

    // Group clips by track and check for overlaps (cross-dissolve)
    const byTrack = {};
    clipsAtT.forEach(c => {
      if (!byTrack[c.trackId]) byTrack[c.trackId] = [];
      byTrack[c.trackId].push(c);
    });

    // Render each track (lower zIndex first, so higher zIndex draws on top)
    const trackIds = Object.keys(byTrack).sort();
    for (const trackId of trackIds) {
      const trackClips = byTrack[trackId].sort((a,b) => a.zIndex - b.zIndex);
      this.renderTrackClips(ctx, trackClips, t, w, h);
    }

    this.curTimeText();

    // Lumetri filter (sliders)
    const f = lumetri.currentFilter();
    this.canvas.style.filter = f || 'none';

    // Color wheels (three-way) applied via pixel manipulation
    if (lumetri.hasWheels()) {
      lumetri.applyWheels(this.ctx, w, h);
    }

    // Chroma key / background removal on top clip
    const topClip = clipsAtT[clipsAtT.length - 1];
    if (topClip && topClip.effects && topClip.effects.chroma) {
      effects.chromaKey(this.ctx, w, h, topClip);
    }
  },

  /* Render clips on a single track, handling cross-dissolve between overlapping clips */
  renderTrackClips(ctx, trackClips, t, w, h) {
    for (let i = 0; i < trackClips.length; i++) {
      const clip = trackClips[i];
      const media = project.items.find(m => m.id === clip.mediaId);
      if (!media) continue;

      const localT = t - clip.offset + clip.start;
      if (localT < 0 || localT > (media.duration || 0)) continue;

      // Check overlap with next clip on same track for cross-dissolve
      const nextClip = trackClips[i + 1];
      let dissolveAlpha = 1.0; // 1.0 = fully visible, 0.0 = fully transparent
      let nextDissolveAlpha = 0.0;

      if (nextClip && t >= nextClip.offset && t <= clip.offset + clip.duration) {
        // Overlap region: cross-dissolve
        const overlapStart = nextClip.offset;
        const overlapEnd = clip.offset + clip.duration;
        const overlapDur = overlapEnd - overlapStart;
        const progress = (t - overlapStart) / overlapDur; // 0 = start of dissolve, 1 = end
        dissolveAlpha = 1.0 - progress; // clip A fades out
        nextDissolveAlpha = progress;   // clip B fades in
      }

      // Keyframe-interpolated values at time t
      const kfOpacity = state.getKeyframeValue(clip.id, 'opacity', t);
      const opacity = (kfOpacity !== null ? kfOpacity : (clip.opacity || 100)) / 100 * dissolveAlpha;
      const kfScale = state.getKeyframeValue(clip.id, 'scale', t);
      const scale = (kfScale !== null ? kfScale : (clip.scale || 100)) / 100;
      const kfX = state.getKeyframeValue(clip.id, 'position', t);
      const kfY = state.getKeyframeValue(clip.id, 'position', t);
      const xPos = kfX !== null ? kfX : (clip.x || 0);
      const yPos = kfY !== null ? kfY : (clip.y || 0);
      const kfRot = state.getKeyframeValue(clip.id, 'rotation', t);
      const rotation = kfRot !== null ? kfRot : (clip.rotation || 0);

      // Create clip video element (reuse cache)
      let clipVid = preview._clipVideos && preview._clipVideos[clip.mediaId];
      if (!clipVid) {
        clipVid = document.createElement('video');
        clipVid.muted = true; clipVid.playsinline = true;
        if (!preview._clipVideos) preview._clipVideos = {};
        preview._clipVideos[clip.mediaId] = clipVid;
      }
      clipVid.src = media.url;
      if (localT >= 0 && localT <= (media.duration || 0)) {
        clipVid.currentTime = localT;
      }

      if (clipVid.readyState >= 1 && clipVid.videoWidth && opacity > 0) {
        const cw = clipVid.videoWidth, ch = clipVid.videoHeight;
        const drawW = cw * scale, drawH = ch * scale;
        const dx = w/2 + xPos - drawW/2;
        const dy = h/2 + yPos - drawH/2;
        ctx.globalAlpha = opacity;
        ctx.drawImage(clipVid, dx, dy, drawW, drawH);
        ctx.globalAlpha = 1;

        // Text overlay
        if (clip.text) {
          ctx.save();
          ctx.translate(w/2 + xPos, h/2 + yPos);
          ctx.rotate(rotation * Math.PI/180);
          ctx.font = 'bold 40px sans-serif';
          ctx.fillStyle = clip.textColor || '#ffffff';
          ctx.textAlign='center'; ctx.textBaseline='middle';
          ctx.shadowColor='rgba(0,0,0,0.8)'; ctx.shadowBlur=8;
          ctx.fillText(clip.text, 0, 0);
          ctx.restore();
        }
      }

      // Render next clip (the one fading in) if there's a dissolve
      if (nextClip && nextDissolveAlpha > 0) {
        this.renderSingleClip(ctx, nextClip, t, w, h, nextDissolveAlpha);
      }
    }
  },

  /* Render a single clip with a given alpha multiplier (for dissolve fade-in) */
  renderSingleClip(ctx, clip, t, w, h, alphaMult) {
    const media = project.items.find(m => m.id === clip.mediaId);
    if (!media) return;

    const localT = t - clip.offset + clip.start;
    if (localT < 0 || localT > (media.duration || 0)) return;

    const kfOpacity = state.getKeyframeValue(clip.id, 'opacity', t);
    const opacity = ((kfOpacity !== null ? kfOpacity : (clip.opacity || 100)) / 100) * alphaMult;
    const kfScale = state.getKeyframeValue(clip.id, 'scale', t);
    const scale = (kfScale !== null ? kfScale : (clip.scale || 100)) / 100;
    const kfX = state.getKeyframeValue(clip.id, 'position', t);
    const kfY = state.getKeyframeValue(clip.id, 'position', t);
    const xPos = kfX !== null ? kfX : (clip.x || 0);
    const yPos = kfY !== null ? kfY : (clip.y || 0);
    const kfRot = state.getKeyframeValue(clip.id, 'rotation', t);
    const rotation = kfRot !== null ? kfRot : (clip.rotation || 0);

    let clipVid = preview._clipVideos && preview._clipVideos[clip.mediaId];
    if (!clipVid) {
      clipVid = document.createElement('video');
      clipVid.muted = true; clipVid.playsinline = true;
      if (!preview._clipVideos) preview._clipVideos = {};
      preview._clipVideos[clip.mediaId] = clipVid;
    }
    clipVid.src = media.url;
    if (localT >= 0 && localT <= (media.duration || 0)) {
      clipVid.currentTime = localT;
    }

    if (clipVid.readyState >= 1 && clipVid.videoWidth && opacity > 0) {
      const cw = clipVid.videoWidth, ch = clipVid.videoHeight;
      const drawW = cw * scale, drawH = ch * scale;
      const dx = w/2 + xPos - drawW/2;
      const dy = h/2 + yPos - drawH/2;
      ctx.globalAlpha = opacity;
      ctx.drawImage(clipVid, dx, dy, drawW, drawH);
      ctx.globalAlpha = 1;

      if (clip.text) {
        ctx.save();
        ctx.translate(w/2 + xPos, h/2 + yPos);
        ctx.rotate(rotation * Math.PI/180);
        ctx.font = 'bold 40px sans-serif';
        ctx.fillStyle = clip.textColor || '#ffffff';
        ctx.textAlign='center'; ctx.textBaseline='middle';
        ctx.shadowColor='rgba(0,0,0,0.8)'; ctx.shadowBlur=8;
        ctx.fillText(clip.text, 0, 0);
        ctx.restore();
      }
    }
  },

  render() { this.drawFrame(state.playheadSec); },
  fit() {},
};

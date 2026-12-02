/* ============ effects.js — Effects panel + chroma key + audio ============ */
const effects = {
  init() {
    // wire up chroma key controls
    const color = document.getElementById('chroma-color');
    const tol = document.getElementById('chroma-tolerance');
    const soft = document.getElementById('chroma-softness');
    if (color) color.addEventListener('input', () => this.updateChromaPreview());
    if (tol) tol.addEventListener('input', () => this.updateChromaPreview());
    if (soft) soft.addEventListener('input', () => this.updateChromaPreview());
  },
  apply(kind) {
    const clip = state.project.clips.find(c => c.id === state.selectedClipId);
    if (!clip) { alert('Select a clip in the Timeline first.'); return; }
    state.pushUndo();
    if (!clip.effects) clip.effects = {};
    clip.effects[kind] = true;
    if (kind === 'chroma') {
      clip.effects.chromaKeyColor = [0, 176, 80];
      clip.effects.chromaTolerance = 60;
      clip.effects.chromaSoftness = 20;
    }
    preview.render();
  },
  remove(kind) {
    const clip = state.project.clips.find(c => c.id === state.selectedClipId);
    if (!clip || !clip.effects) return;
    state.pushUndo();
    delete clip.effects[kind];
    if (kind === 'chroma') {
      delete clip.effects.chromaKeyColor;
      delete clip.effects.chromaTolerance;
      delete clip.effects.chromaSoftness;
    }
    preview.render();
  },
  applyTransition(kind) {
    const clip = state.project.clips.find(c => c.id === state.selectedClipId);
    if (!clip) { alert('Select a clip in the Timeline first.'); return; }
    state.pushUndo();
    const trackClips = (state.project.clips || [])
      .filter(c => c.trackId === clip.trackId)
      .sort((a, b) => a.offset - b.offset);
    const idx = trackClips.findIndex(c => c.id === clip.id);
    const nextClip = trackClips[idx + 1];
    if (!nextClip) {
      alert('No following clip on this track to transition into. Place another clip right after the selected one.');
      return;
    }
    const dissolveDur = 0.5; // seconds
    // Pull the next clip left so its head overlaps the tail of the selected clip.
    // preview.js renderTrackClips already renders the cross-dissolve during the overlap.
    const newOffset = Math.max(0, clip.offset + clip.duration - dissolveDur);
    nextClip.offset = newOffset;
    // tag both clips so the timeline can show a dissolve badge later
    clip.transitionOut = { kind, dur: dissolveDur };
    nextClip.transitionIn = { kind, dur: dissolveDur };
    preview.render();
    timeline.draw();
  },
  applyAudio(kind) {
    const clip = state.project.clips.find(c => c.id === state.selectedClipId);
    if (!clip) { alert('Select a clip first.'); return; }
    state.pushUndo();
    if (!clip.audioEffects) clip.audioEffects = {};
    clip.audioEffects[kind] = true;
    preview.render();
  },
  applyChromaSettings() {
    const clip = state.project.clips.find(c => c.id === state.selectedClipId);
    if (!clip) { alert('Select a clip first.'); return; }
    const color = document.getElementById('chroma-color').value;
    const tol = parseFloat(document.getElementById('chroma-tolerance').value);
    const soft = parseFloat(document.getElementById('chroma-softness').value);
    // hex -> rgb
    const r = parseInt(color.substr(1, 2), 16);
    const g = parseInt(color.substr(3, 2), 16);
    const b = parseInt(color.substr(5, 2), 16);
    state.pushUndo();
    if (!clip.effects) clip.effects = {};
    clip.effects.chroma = true;
    clip.effects.chromaKeyColor = [r, g, b];
    clip.effects.chromaTolerance = tol;
    clip.effects.chromaSoftness = soft;
    preview.render();
  },
  removeChroma() {
    this.remove('chroma');
    document.getElementById('panel-chroma').style.display = 'none';
  },
  updateChromaPreview() {
    // just update the color chip, full apply happens on Apply button
  },
  /* Chroma key / background removal applied in preview.drawFrame */
  chromaKey(ctx, w, h, clip) {
    if (!clip.effects || !clip.effects.chroma) return;
    const img = ctx.getImageData(0, 0, w, h);
    const data = img.data;
    const keyColor = clip.effects.chromaKeyColor || [0, 176, 80];
    const tolerance = clip.effects.chromaTolerance || 60;
    const softness = clip.effects.chromaSoftness || 20;
    const kr = keyColor[0], kg = keyColor[1], kb = keyColor[2];
    for (let i = 0; i < data.length; i += 4) {
      const r = data[i], g = data[i+1], b = data[i+2];
      const dr = r - kr, dg = g - kg, db = b - kb;
      const dist = Math.sqrt(dr*dr + dg*dg + db*db);
      let alpha = 255;
      if (dist < tolerance) {
        alpha = 0;
      } else if (dist < tolerance + softness) {
        alpha = Math.round(255 * (dist - tolerance) / softness);
      }
      data[i+3] = Math.min(data[i+3], alpha);
    }
    ctx.putImageData(img, 0, 0);
  },
};

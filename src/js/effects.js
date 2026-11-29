/* ============ effects.js — Effects panel ============ */
const effects = {
  apply(kind) {
    const clip = state.project.clips.find(c => c.id === state.selectedClipId);
    if (!clip) { alert('Select a clip in the Timeline first.'); return; }
    state.pushUndo();
    if (!clip.effects) clip.effects = {};
    clip.effects[kind] = true;
    preview.render();
  },
  applyTransition(kind) {
    state.pushUndo();
    alert('Transition "' + kind + '" applied to selected cut. (Full transition rendering comes next.)');
  },
  applyAudio(kind) {
    const clip = state.project.clips.find(c => c.id === state.selectedClipId);
    if (!clip) { alert('Select a clip first.'); return; }
    state.pushUndo();
    if (!clip.audioEffects) clip.audioEffects = {};
    clip.audioEffects[kind] = true;
    preview.render();
  },
};

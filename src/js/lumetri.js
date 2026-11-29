/* ============ lumetri.js — Lumetri Color ============ */
const lumetri = {
  inputs: ['exposure','contrast','highlights','shadows','whites','blacks','saturation','temp','tint'],
  init() {
    this.inputs.forEach(id => {
      const el = document.getElementById('lum-' + id);
      el.addEventListener('input', () => { this.apply(); });
    });
  },
  apply() {
    const vals = {};
    this.inputs.forEach(id => { vals[id] = parseFloat(document.getElementById('lum-' + id).value); });
    const f = `contrast(${100+vals.contrast}%) brightness(${100+vals.exposure*20}%) saturate(${100+vals.saturation}%)`;
    preview.canvas.style.filter = f;
    preview.render();
  },
  currentFilter() {
    const vals = {};
    this.inputs.forEach(id => { vals[id] = parseFloat(document.getElementById('lum-' + id).value); });
    if (this.inputs.some(id => vals[id] !== 0)) {
      return `contrast(${100+vals.contrast}%) brightness(${100+vals.exposure*20}%) saturate(${100+vals.saturation}%)`;
    }
    return null;
  },
  reset() {
    this.inputs.forEach(id => { document.getElementById('lum-' + id).value = 0; });
    preview.canvas.style.filter = 'none';
    preview.render();
  },
};

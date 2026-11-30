/* ============ lumetri.js — Lumetri Color (with color wheels) ============ */
const lumetri = {
  inputs: ['exposure','contrast','highlights','shadows','whites','blacks','saturation','temp','tint'],
  // Three-way color wheels: shadows / midtones / highlights
  wheels: {
    shadows:  { hue: 0, sat: 0, amt: 0 },
    midtones: { hue: 0, sat: 0, amt: 0 },
    highlights: { hue: 0, sat: 0, amt: 0 },
  },
  wheelCtx: {},   // wheelName -> CanvasRenderingContext2D
  wheelActive: null,  // which wheel is being dragged

  init() {
    this.inputs.forEach(id => {
      const el = document.getElementById('lum-' + id);
      if (el) el.addEventListener('input', () => { this.apply(); });
    });
    // wire up color wheel canvases
    ['shadows','midtones','highlights'].forEach(name => {
      const cv = document.getElementById('lum-wheel-' + name);
      const amt = document.getElementById('lum-wheel-amt-' + name);
      if (cv) {
        this.wheelCtx[name] = cv.getContext('2d');
        this.drawWheel(name);
        cv.addEventListener('mousedown', (e) => { this.wheelActive = name; this.handleWheel(e, name); });
        cv.addEventListener('mousemove', (e) => { if (this.wheelActive === name) this.handleWheel(e, name); });
        cv.addEventListener('mouseup', () => { this.wheelActive = null; });
        cv.addEventListener('mouseleave', () => { this.wheelActive = null; });
      }
      if (amt) amt.addEventListener('input', () => { this.wheels[name].amt = parseFloat(amt.value); this.apply(); });
    });
    window.addEventListener('mouseup', () => { this.wheelActive = null; });
  },

  /* ---- color wheel drawing ---- */
  drawWheel(name) {
    const ctx = this.wheelCtx[name];
    if (!ctx) return;
    const cv = ctx.canvas;
    const size = cv.width || cv.clientWidth || 120;
    const r = size / 2;
    const cx = r, cy = r;
    const img = ctx.createImageData(size, size);
    const d = img.data;
    for (let y = 0; y < size; y++) {
      for (let x = 0; x < size; x++) {
        const dx = x - cx, dy = y - cy;
        const dist = Math.sqrt(dx*dx + dy*dy);
        if (dist > r) {
          const i = (y * size + x) * 4;
          d[i] = d[i+1] = d[i+2] = 40; d[i+3] = 255;
          continue;
        }
        const hue = (Math.atan2(dy, dx) * 180 / Math.PI + 360) % 360;
        const sat = Math.min(dist / r, 1);
        const rgb = this.hslToRgb(hue / 360, sat, 0.5);
        const i = (y * size + x) * 4;
        d[i] = rgb[0]; d[i+1] = rgb[1]; d[i+2] = rgb[2]; d[i+3] = 255;
      }
    }
    ctx.putImageData(img, 0, 0);
    ctx.strokeStyle = 'rgba(255,255,255,0.3)'; ctx.lineWidth = 1;
    ctx.beginPath(); ctx.arc(cx, cy, r, 0, Math.PI*2); ctx.stroke();
    ctx.beginPath(); ctx.moveTo(cx-r, cy); ctx.lineTo(cx+r, cy); ctx.stroke();
    ctx.beginPath(); ctx.moveTo(cx, cy-r); ctx.lineTo(cx, cy+r); ctx.stroke();
    this.drawWheelSelector(name);
  },

  drawWheelSelector(name) {
    const ctx = this.wheelCtx[name];
    if (!ctx) return;
    const cv = ctx.canvas;
    const w = this.wheels[name];
    const size = cv.width || 120;
    const r = size / 2;
    const cx = r, cy = r;
    const amt = Math.min(w.amt / 100, 1);
    const rad = (w.hue * Math.PI / 180);
    const dist = r * 0.62 * amt * (w.sat / 100);
    const sx = cx + Math.cos(rad) * dist;
    const sy = cy + Math.sin(rad) * dist;
    ctx.strokeStyle = '#fff'; ctx.lineWidth = 2;
    ctx.beginPath(); ctx.arc(sx, sy, 6, 0, Math.PI*2); ctx.stroke();
    ctx.strokeStyle = '#000'; ctx.lineWidth = 1;
    ctx.beginPath(); ctx.arc(sx, sy, 6, 0, Math.PI*2); ctx.stroke();
  },

  handleWheel(e, name) {
    const cv = document.getElementById('lum-wheel-' + name);
    const rect = cv.getBoundingClientRect();
    const cx = rect.width / 2, cy = rect.height / 2;
    const dx = (e.clientX - rect.left) - cx;
    const dy = (e.clientY - rect.top) - cy;
    let hue = (Math.atan2(dy, dx) * 180 / Math.PI + 360) % 360;
    const dist = Math.min(Math.sqrt(dx*dx + dy*dy) / (cx * 0.62), 1);
    const sat = Math.round(dist * 100);
    const amt = Math.round(dist * 100);
    this.wheels[name] = { hue, sat, amt };
    const amtEl = document.getElementById('lum-wheel-amt-' + name);
    if (amtEl) { amtEl.value = amt; }
    this.drawWheel(name);
    this.apply();
  },

  /* ---- helpers ---- */
  hslToRgb(h, s, l) {
    let r, g, b;
    if (s === 0) { r = g = b = l; }
    else {
      const hue2rgb = (p, q, t) => {
        if (t < 0) t += 1; if (t > 1) t -= 1;
        if (t < 1/6) return p + (q - p) * 6 * t;
        if (t < 1/2) return q;
        if (t < 2/3) return p + (q - p) * (2/3 - t) * 6;
        return p;
      };
      const q = l < 0.5 ? l * (1 + s) : l + s - l * s;
      const p = 2 * l - q;
      r = hue2rgb(p, q, h + 1/3);
      g = hue2rgb(p, q, h);
      b = hue2rgb(p, q, h - 1/3);
    }
    return [Math.round(r * 255), Math.round(g * 255), Math.round(b * 255)];
  },

  /* ---- apply color wheels + sliders ---- */
  apply() {
    const vals = {};
    this.inputs.forEach(id => {
      const el = document.getElementById('lum-' + id);
      vals[id] = el ? parseFloat(el.value) : 0;
    });
    const f = `contrast(${100+vals.contrast}%) brightness(${100+vals.exposure*20}%) saturate(${100+vals.saturation}%)`;
    preview.canvas.style.filter = f || 'none';
    preview.render();
  },

  /* Draw color-wheel grading on top of the composited frame */
  applyWheels(ctx, w, h) {
    const wheels = this.wheels;
    if (wheels.shadows.amt === 0 && wheels.midtones.amt === 0 && wheels.highlights.amt === 0) return;
    const img = ctx.getImageData(0, 0, w, h);
    const data = img.data;
    for (let i = 0; i < data.length; i += 4) {
      const r = data[i], g = data[i+1], b = data[i+2];
      const lum = 0.299*r + 0.587*g + 0.114*b;
      let t = 0, weight = 0;
      if (lum < 86) { t = 0; weight = 1 - lum / 86; }
      else if (lum > 170) { t = 2; weight = (lum - 170) / 86; }
      else { t = 1; weight = 1 - Math.abs(lum - 128) / 42; }
      if (weight <= 0) continue;
      const wheel = t === 0 ? wheels.shadows : (t === 1 ? wheels.midtones : wheels.highlights);
      if (wheel.amt <= 0) continue;
      const blend = Math.min(wheel.amt / 100, 1) * weight;
      const rgb = this.hslToRgb(wheel.hue / 360, wheel.sat / 100, 0.5);
      data[i]     = r + (rgb[0] - r) * blend;
      data[i+1]   = g + (rgb[1] - g) * blend;
      data[i+2]   = b + (rgb[2] - b) * blend;
    }
    ctx.putImageData(img, 0, 0);
  },

  currentFilter() {
    const vals = {};
    this.inputs.forEach(id => {
      const el = document.getElementById('lum-' + id);
      vals[id] = el ? parseFloat(el.value) : 0;
    });
    if (this.inputs.some(id => vals[id] !== 0)) {
      return `contrast(${100+vals.contrast}%) brightness(${100+vals.exposure*20}%) saturate(${100+vals.saturation}%)`;
    }
    return null;
  },
  hasWheels() {
    return this.wheels.shadows.amt !== 0 || this.wheels.midtones.amt !== 0 || this.wheels.highlights.amt !== 0;
  },
  reset() {
    this.inputs.forEach(id => {
      const el = document.getElementById('lum-' + id);
      if (el) el.value = 0;
    });
    ['shadows','midtones','highlights'].forEach(name => {
      this.wheels[name] = { hue: 0, sat: 0, amt: 0 };
      const amtEl = document.getElementById('lum-wheel-amt-' + name);
      if (amtEl) amtEl.value = 0;
      if (this.wheelCtx[name]) this.drawWheel(name);
    });
    preview.canvas.style.filter = 'none';
    preview.render();
  },
};

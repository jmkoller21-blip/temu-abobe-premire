/* ============ lumetri.js — Lumetri Color (three-way color wheels) ============ */
/*
 * Each wheel stores a position on the disc:
 *   x, y  in [-1, 1]  (distance from centre = how much tint, angle = which colour)
 *   amt   0..100      (overall strength of that wheel)
 * The tint is applied per pixel, weighted by luminance zone:
 *   shadows    -> dark pixels
 *   midtones   -> mid-grey pixels
 *   highlights -> bright pixels
 * Zone weights overlap smoothly, so there are no banding edges.
 */
const lumetri = {
  inputs: ['exposure','contrast','highlights','shadows','whites','blacks','saturation','temp','tint'],
  WHEEL_NAMES: ['shadows', 'midtones', 'highlights'],
  DISC_RADIUS_FRAC: 0.9,   // disc fills 90% of the canvas, leaving room for the border
  wheels: {
    shadows:    { x: 0, y: 0, amt: 100 },
    midtones:   { x: 0, y: 0, amt: 100 },
    highlights: { x: 0, y: 0, amt: 100 },
  },
  wheelCtx: {},    // name -> 2D context
  wheelDisc: {},   // name -> cached ImageData of the colour disc
  wheelDrag: null, // name of wheel currently being dragged

  init() {
    this.inputs.forEach(id => {
      const el = document.getElementById('lum-' + id);
      if (el) el.addEventListener('input', () => { this.apply(); });
    });

    this.WHEEL_NAMES.forEach(name => {
      const cv = document.getElementById('lum-wheel-' + name);
      const amt = document.getElementById('lum-wheel-amt-' + name);
      if (cv) {
        this.wheelCtx[name] = cv.getContext('2d');
        this.buildDisc(name);
        this.drawWheel(name);

        cv.addEventListener('pointerdown', (e) => {
          this.wheelDrag = name;
          cv.setPointerCapture?.(e.pointerId);
          this.pickWheel(e, name);
        });
        cv.addEventListener('pointermove', (e) => {
          if (this.wheelDrag === name) this.pickWheel(e, name);
        });
        const end = () => { this.wheelDrag = null; };
        cv.addEventListener('pointerup', end);
        cv.addEventListener('pointercancel', end);
        cv.addEventListener('dblclick', () => this.resetWheel(name));
      }
      if (amt) {
        amt.value = this.wheels[name].amt;
        amt.addEventListener('input', () => {
          this.wheels[name].amt = parseFloat(amt.value);
          this.apply();
        });
      }
    });
  },

  /* ---- geometry shared by drawing and picking ---- */
  // Canvas-pixel radius of the disc for a given canvas.
  discRadius(cv) {
    return (Math.min(cv.width, cv.height) / 2) * this.DISC_RADIUS_FRAC;
  },

  // Convert a pointer event to a normalised disc position (x,y in [-1,1], length <= 1).
  eventToDisc(e, cv) {
    const rect = cv.getBoundingClientRect();
    // Map CSS pixels to canvas pixels, so it works at any display size.
    const px = (e.clientX - rect.left) * (cv.width / rect.width);
    const py = (e.clientY - rect.top) * (cv.height / rect.height);
    const R = this.discRadius(cv);
    let x = (px - cv.width / 2) / R;
    let y = (py - cv.height / 2) / R;
    const len = Math.hypot(x, y);
    if (len > 1) { x /= len; y /= len; }
    return { x, y };
  },

  /* ---- drawing ---- */
  // Build the colour disc once. Hue = angle, saturation = distance from centre.
  buildDisc(name) {
    const ctx = this.wheelCtx[name];
    if (!ctx) return;
    const cv = ctx.canvas;
    const size = cv.width;
    const cx = size / 2, cy = cv.height / 2;
    const R = this.discRadius(cv);
    const img = ctx.createImageData(size, cv.height);
    const d = img.data;
    for (let y = 0; y < cv.height; y++) {
      for (let x = 0; x < size; x++) {
        const dx = x - cx, dy = y - cy;
        const dist = Math.hypot(dx, dy);
        const i = (y * size + x) * 4;
        if (dist > R) {
          d[i] = d[i+1] = d[i+2] = 28; d[i+3] = 255;   // dark backdrop outside the disc
          continue;
        }
        const hue = ((Math.atan2(dy, dx) * 180 / Math.PI) + 360) % 360 / 360;
        const sat = dist / R;
        const [r, g, b] = this.hslToRgb(hue, sat, 0.5);
        d[i] = r; d[i+1] = g; d[i+2] = b; d[i+3] = 255;
      }
    }
    this.wheelDisc[name] = img;
  },

  drawWheel(name) {
    const ctx = this.wheelCtx[name];
    if (!ctx) return;
    if (!this.wheelDisc[name]) this.buildDisc(name);
    const cv = ctx.canvas;
    const cx = cv.width / 2, cy = cv.height / 2;
    const R = this.discRadius(cv);

    ctx.putImageData(this.wheelDisc[name], 0, 0);

    // Crosshair and outer ring
    ctx.strokeStyle = 'rgba(255,255,255,0.25)';
    ctx.lineWidth = 1;
    ctx.beginPath(); ctx.arc(cx, cy, R, 0, Math.PI * 2); ctx.stroke();
    ctx.beginPath(); ctx.moveTo(cx - R, cy); ctx.lineTo(cx + R, cy); ctx.stroke();
    ctx.beginPath(); ctx.moveTo(cx, cy - R); ctx.lineTo(cx, cy + R); ctx.stroke();

    // Current position marker
    const w = this.wheels[name];
    const sx = cx + w.x * R, sy = cy + w.y * R;
    ctx.beginPath(); ctx.arc(sx, sy, 6, 0, Math.PI * 2);
    ctx.strokeStyle = '#000'; ctx.lineWidth = 3; ctx.stroke();
    ctx.beginPath(); ctx.arc(sx, sy, 6, 0, Math.PI * 2);
    ctx.strokeStyle = '#fff'; ctx.lineWidth = 1.5; ctx.stroke();
  },

  /* ---- interaction ---- */
  pickWheel(e, name) {
    const cv = document.getElementById('lum-wheel-' + name);
    if (!cv) return;
    const { x, y } = this.eventToDisc(e, cv);
    this.wheels[name].x = x;
    this.wheels[name].y = y;
    this.drawWheel(name);
    this.apply();
  },

  resetWheel(name) {
    this.wheels[name].x = 0;
    this.wheels[name].y = 0;
    this.drawWheel(name);
    this.apply();
  },

  /* ---- helpers ---- */
  hslToRgb(h, s, l) {
    let r, g, b;
    if (s === 0) { r = g = b = l; }
    else {
      const hue2rgb = (p, q, t) => {
        if (t < 0) t += 1;
        if (t > 1) t -= 1;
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

  smoothstep(a, b, x) {
    const t = Math.min(Math.max((x - a) / (b - a), 0), 1);
    return t * t * (3 - 2 * t);
  },

  // Per-channel RGB offset (0..255 units) for one wheel, or [0,0,0] when centred.
  wheelOffset(name) {
    const w = this.wheels[name];
    const mag = Math.min(Math.hypot(w.x, w.y), 1);
    if (mag === 0 || w.amt === 0) return [0, 0, 0];
    const hue = ((Math.atan2(w.y, w.x) * 180 / Math.PI) + 360) % 360 / 360;
    const [r, g, b] = this.hslToRgb(hue, 1, 0.5);
    // Centre-of-channel is neutral: 127.5 maps to 0 shift, 255 to a full push.
    const k = mag * (w.amt / 100) * 0.5;
    return [(r - 127.5) * k, (g - 127.5) * k, (b - 127.5) * k];
  },

  /* ---- sliders (filter layer for the preview element) ---- */
  apply() {
    const f = this.currentFilter();
    if (preview.canvas) preview.canvas.style.filter = f || 'none';
    preview.render();
  },

  currentFilter() {
    const vals = {};
    this.inputs.forEach(id => {
      const el = document.getElementById('lum-' + id);
      vals[id] = el ? parseFloat(el.value) : 0;
    });
    if (this.inputs.some(id => vals[id] !== 0)) {
      return `contrast(${100 + vals.contrast}%) brightness(${100 + vals.exposure * 20}%) saturate(${100 + vals.saturation}%)`;
    }
    return null;
  },

  /* ---- colour wheel grading ----
   * Works on a canvas context (preview or export). Call after the frame is composited. */
  applyWheels(ctx, w, h) {
    if (!this.hasWheels()) return;
    const offS = this.wheelOffset('shadows');
    const offM = this.wheelOffset('midtones');
    const offH = this.wheelOffset('highlights');

    const img = ctx.getImageData(0, 0, w, h);
    const d = img.data;
    for (let i = 0; i < d.length; i += 4) {
      const r = d[i], g = d[i+1], b = d[i+2];
      const L = (0.2126 * r + 0.7152 * g + 0.0722 * b) / 255;

      const wh = this.smoothstep(0.5, 1.0, L);        // highlights
      const ws = 1 - this.smoothstep(0.0, 0.5, L);    // shadows
      const wm = Math.max(0, 1 - ws - wh);            // midtones

      d[i]   = this.clamp8(r + offS[0] * ws + offM[0] * wm + offH[0] * wh);
      d[i+1] = this.clamp8(g + offS[1] * ws + offM[1] * wm + offH[1] * wh);
      d[i+2] = this.clamp8(b + offS[2] * ws + offM[2] * wm + offH[2] * wh);
    }
    ctx.putImageData(img, 0, 0);
  },

  clamp8(v) { return v < 0 ? 0 : (v > 255 ? 255 : Math.round(v)); },

  hasWheels() {
    return this.WHEEL_NAMES.some(n => {
      const w = this.wheels[n];
      return w.amt > 0 && (w.x !== 0 || w.y !== 0);
    });
  },

  reset() {
    this.inputs.forEach(id => {
      const el = document.getElementById('lum-' + id);
      if (el) el.value = 0;
    });
    this.WHEEL_NAMES.forEach(name => {
      this.wheels[name] = { x: 0, y: 0, amt: 100 };
      const amtEl = document.getElementById('lum-wheel-amt-' + name);
      if (amtEl) amtEl.value = 100;
      this.drawWheel(name);
    });
    if (preview.canvas) preview.canvas.style.filter = 'none';
    preview.render();
  },
};

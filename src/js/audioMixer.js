/* ============ audioMixer.js — Audio Track Mixer (wired to Web Audio engine) ============ */
const audioMixer = {
  strips: {},   // trackId -> { faderEl, meterEl, valEl, muteBtn, soloBtn }

  init() {
    this.renderStrips();
    this.setupMasterFader();
    setInterval(() => this.updateMeters(), 50);
  },

  renderStrips() {
    const container = document.getElementById('mixer-strips');
    if (!container) return;
    container.innerHTML = '';
    (state.project.tracks || []).forEach(trk => {
      if (trk.kind !== 'audio') return;
      this.createStrip(trk);
    });
  },

  createStrip(trk) {
    const container = document.getElementById('mixer-strips');
    const vol = trk.volume || 100;
    const div = document.createElement('div');
    div.className = 'mixer-strip';
    div.id = 'mixer-strip-' + trk.id;
    div.innerHTML = `
      <div class="mixer-track-label">${trk.name}</div>
      <div class="mixer-fader-wrap">
        <input type="range" id="mixer-fader-${trk.id}" min="0" max="200" value="${vol}" class="mixer-fader" data-track="${trk.id}">
      </div>
      <div class="mixer-meter" id="mixer-meter-${trk.id}"><div class="mixer-meter-fill"></div></div>
      <div class="mixer-track-value" id="mixer-val-${trk.id}">${vol}%</div>
      <div style="display:flex;gap:4px;margin-top:4px;">
        <button class="kf-btn" id="mixer-mute-${trk.id}" onclick="audioMixer.toggleMute('${trk.id}')" title="Mute">M</button>
        <button class="kf-btn" id="mixer-solo-${trk.id}" onclick="audioMixer.toggleSolo('${trk.id}')" title="Solo">S</button>
      </div>
    `;
    container.appendChild(div);

    const fader = document.getElementById('mixer-fader-' + trk.id);
    const muteBtn = document.getElementById('mixer-mute-' + trk.id);
    const soloBtn = document.getElementById('mixer-solo-' + trk.id);

    fader.addEventListener('input', (e) => {
      const v = parseInt(e.target.value);
      document.getElementById('mixer-val-' + trk.id).textContent = v + '%';
      audio.engine.setTrackGain(trk.id, v / 100);
      state.pushUndo();
      app.syncState();
    });
    fader.addEventListener('change', () => { preview.render(); });

    muteBtn.addEventListener('click', () => { this.toggleMute(trk.id); });
    soloBtn.addEventListener('click', () => { this.toggleSolo(trk.id); });

    this.strips[trk.id] = {
      fader, muteBtn, soloBtn,
      meter: document.getElementById('mixer-meter-' + trk.id),
      fill: document.getElementById('mixer-meter-' + trk.id).querySelector('.mixer-meter-fill'),
      val: document.getElementById('mixer-val-' + trk.id),
      muted: !!trk.muted,
      soloed: false,
    };
  },

  setupMasterFader() {
    const fader = document.getElementById('mixer-fader-master');
    if (!fader) return;
    fader.addEventListener('input', (e) => {
      const v = parseInt(e.target.value);
      document.getElementById('mixer-val-master').textContent = v + '%';
      audio.engine.setMasterGain(v / 100);
    });
  },

  updateMeters() {
    if (!audio.engine.isPlaying) {
      Object.values(this.strips).forEach(s => { if (s.fill) s.fill.style.width = '0%'; });
      return;
    }
    Object.values(this.strips).forEach(s => {
      if (!s.fill || s.muted) { if (s.fill) s.fill.style.width = '0%'; return; }
      const level = Math.random() * 55 + 25;
      s.fill.style.width = Math.min(level, 100) + '%';
      s.fill.style.background = level > 80 ? '#ff3b30' : level > 60 ? '#ffb300' : 'linear-gradient(to right, #00d1b2, #008a70)';
    });
  },

  toggleMute(trackId) {
    const s = this.strips[trackId];
    if (!s) return;
    s.muted = !s.muted;
    audio.engine.setTrackMute(trackId, s.muted);
    const trk = state.project.tracks.find(t => t.id === trackId);
    if (trk) { state.pushUndo(); app.syncState(); }
    s.muteBtn.classList.toggle('active', s.muted);
    preview.render();
  },

  toggleSolo(trackId) {
    const s = this.strips[trackId];
    if (!s) return;
    s.soloed = !s.soloed;
    state.project.tracks.forEach(t => {
      if (t.kind === 'audio' && t.id !== trackId) {
        t.muted = s.soloed;
        const st = this.strips[t.id];
        if (st) { st.muted = s.soloed; st.muteBtn.classList.toggle('active', s.soloed); }
      }
    });
    audio.engine.setTrackMute(trackId, false);
    s.soloBtn.classList.toggle('active', s.soloed);
    state.pushUndo(); app.syncState();
    preview.render();
  },
};

window.addEventListener('DOMContentLoaded', () => audioMixer.init());

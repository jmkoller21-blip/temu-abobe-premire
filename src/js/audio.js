/* ============ audio.js — Real audio waveforms & audio processing ============ */
const audio = {
  context: null,

  init() {
    const AudioContext = window.AudioContext || window.webkitAudioContext;
    if (AudioContext && !this.context) {
      this.context = new AudioContext();
    }
  },

  ensureContext() {
    if (!this.context) {
      const AudioContext = window.AudioContext || window.webkitAudioContext;
      this.context = new AudioContext();
    }
    if (this.context.state === 'suspended') {
      this.context.resume();
    }
  },

  /* Decode an audio file URL and generate waveform peak data */
  async loadWaveform(item) {
    if (!item) return;
    const isAudio = item.type.indexOf('audio') === 0;
    const isVideo = item.type.indexOf('video') === 0;
    if (!isAudio && !isVideo) return;
    if (state.waveformReady[item.id]) return;
    this.ensureContext();
    try {
      const response = await fetch(item.url);
      const arrayBuffer = await response.arrayBuffer();
      const audioBuffer = await this.context.decodeAudioData(arrayBuffer);
      state.audioTracks[item.id] = audioBuffer;
      const peaks = this.generatePeaks(audioBuffer, 512);
      state.waveforms[item.id] = peaks;
      state.waveformReady[item.id] = true;
      state.project.clips.forEach(c => { if (c.mediaId === item.id) c.peaks = peaks; });
      app.updateAll();
    } catch (e) {
      console.warn('Could not decode audio for', item.name, e);
    }
  },

  /* Generate downsampled peak data from an AudioBuffer */
  generatePeaks(buffer, numSamples) {
    const channelData = buffer.getChannelData(0);
    const blockSize = Math.floor(channelData.length / numSamples);
    const peaks = new Float32Array(numSamples);
    for (let i = 0; i < numSamples; i++) {
      const start = i * blockSize;
      const end = Math.min(start + blockSize, channelData.length);
      let max = 0;
      for (let j = start; j < end; j++) {
        max = Math.max(max, Math.abs(channelData[j]));
      }
      peaks[i] = max;
    }
    return peaks;
  },

  /* Get peaks for a clip */
  getClipPeaks(clip) {
    if (clip.peaks) return clip.peaks;
    const item = project.items.find(i => i.id === clip.mediaId);
    if (item && state.waveforms[item.id]) return state.waveforms[item.id];
    return null;
  },

  createSource() {
    this.ensureContext();
    return this.context.createBufferSource();
  },

  /* ============ Audio playback engine (drives timeline audio) ============ */
  engine: {
    context: null,
    masterGain: null,
    sources: [],
    trackGains: {},   // trackId -> GainNode
    isPlaying: false,

    init() {
      const AC = window.AudioContext || window.webkitAudioContext;
      if (AC && !this.context) this.context = new AC();
    },
    ensureContext() {
      if (!this.context) {
        const AC = window.AudioContext || window.webkitAudioContext;
        this.context = new AC();
      }
      if (this.context.state === 'suspended') this.context.resume();
    },

    /* Start playing all audio clips from timelineSec onward, synced to state.playheadSec */
    playFrom(timelineSec) {
      this.stop();
      this.ensureContext();
      const now = this.context.currentTime;
      const t0 = timelineSec;

      if (!this.masterGain) {
        this.masterGain = this.context.createGain();
        this.masterGain.gain.value = 1;
        this.masterGain.connect(this.context.destination);
      }

      // create / refresh per-track gain nodes
      state.project.tracks.forEach(trk => {
        if (trk.kind !== 'audio') return;
        let g = this.trackGains[trk.id];
        if (!g) {
          g = this.context.createGain();
          g.gain.value = (trk.volume || 100) / 100;
          g.connect(this.masterGain);
          this.trackGains[trk.id] = g;
        } else {
          g.gain.value = (trk.volume || 100) / 100;
        }
      });

      // schedule each audio clip
      state.project.clips.forEach(c => {
        if (c.trackKind !== 'audio') return;
        const g = this.trackGains[c.trackId];
        if (!g) return;
        const trk = state.project.tracks.find(t => t.id === c.trackId);
        if (trk && trk.muted) return;
        const buf = state.audioTracks[c.mediaId];
        if (!buf) return;
        const clipStart = c.offset;
        const clipEnd = c.offset + c.duration;
        const playFrom = Math.max(t0, clipStart);
        if (playFrom >= clipEnd) return; // clip entirely before playhead
        const src = this.context.createBufferSource();
        src.buffer = buf;
        src.connect(g);
        const when = now + (playFrom - t0);
        const offset = (playFrom - clipStart) + (c.start || 0);
        const dur = clipEnd - playFrom;
        src.start(when, offset, dur);
        this.sources.push(src);
      });
      this.isPlaying = true;
    },

    stop() {
      this.sources.forEach(s => { try { s.stop(); } catch (e) {} });
      this.sources = [];
      this.isPlaying = false;
    },

    setTrackGain(trackId, value) { // 0..1
      const g = this.trackGains[trackId];
      if (g) g.gain.value = value;
      const trk = state.project.tracks.find(t => t.id === trackId);
      if (trk) trk.volume = Math.round(value * 100);
    },
    setMasterGain(value) {
      if (this.masterGain) this.masterGain.gain.value = value;
    },
    setTrackMute(trackId, muted) {
      const g = this.trackGains[trackId];
      if (!g) return;
      const trk = state.project.tracks.find(t => t.id === trackId);
      const base = trk ? (trk.volume || 100) / 100 : 1;
      g.gain.value = muted ? 0 : base;
      if (trk) trk.muted = muted;
    },
  },
};

window.addEventListener('DOMContentLoaded', () => {
  audio.init();
  audio.engine.init();
});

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
};

window.addEventListener('DOMContentLoaded', () => audio.init());

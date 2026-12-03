/* ============ app.js — coordinator (multi-window / detached panels) ============ */
const app = {
  init() {
    state.init();
    project.init();
    sourceMonitor.init();
    preview.init();
    timeline.init();
    effects.init ? effects.init() : null;
    lumetri.init();
    exportMod.init();

    // Detect detached panel mode (separate Electron window)
    const params = new URLSearchParams(window.location.search);
    const detached = params.get('detached');
    if (detached && window.electronAPI) {
      this.isDetached = true;
      this.detachedPanelId = detached;
      this.initDetachedMode(detached);
      return;
    }
    this.isDetached = false;

    // menu: import
    document.getElementById('btn-overwrite')?.addEventListener('click', () => sourceMonitor.overwriteIntoTimeline());

    // workspace switching
    window.electronAPI?.getVersion?.().then(v => {
      document.getElementById('about-version').textContent = v || state.version;
    });
    this.updateAll();

    // Listen for state broadcasts (only detached panels receive state from main)
    if (window.electronAPI && this.isDetached) {
      window.electronAPI.panel.onState((stateJson) => {
        try {
          const incoming = JSON.parse(stateJson);
          this.applyRemoteState(incoming);
          this.renderDetachedPanel(this.detachedPanelId);
          // If this detached panel owns program playback and main reports play state,
          // mirror it so detaching while playing keeps playing.
          if (this.detachedPanelId === 'panel-program' && incoming.isPlaying !== undefined) {
            const shouldPlay = !!incoming.isPlaying;
            if (shouldPlay && !preview.isPlaying()) {
              // start detached playback from the broadcast playhead
              preview.seek(incoming.playheadSec != null ? incoming.playheadSec : state.playheadSec);
              preview.togglePlay();
            } else if (!shouldPlay && preview.isPlaying()) {
              preview.togglePlay();
            }
          }
        } catch (e) {}
      });

      // Relayed actions from other windows (e.g. playhead moved elsewhere)
      window.electronAPI.panel.on('playhead:changed', (t) => {
        // Program panel detached is the playback master; other detached panels (source, etc.)
        // follow the playhead. Program panel ignores incoming playhead while it owns playback.
        if (this.isDetached && this.detachedPanelId !== 'panel-program') {
          preview.seek(t);
        }
      });
      window.electronAPI.panel.on('playback:state', (payload) => {
        if (this.isDetached && this.detachedPanelId !== 'panel-program') {
          if (payload.playing && !preview.isPlaying()) { preview.togglePlay(); }
          if (!payload.playing && preview.isPlaying()) { preview.togglePlay(); }
        }
      });
    }

    // Main window: handle detached panel windows being closed (reattach panel inline)
    if (window.electronAPI && !this.isDetached) {
      window.electronAPI.panel.on('panel:window-closed', (panelId) => {
        if (this.floatState[panelId]) {
          this.floatState[panelId] = false;
          const el = document.getElementById(panelId);
          if (el) el.style.display = '';
          // When program monitor is reattached, stop detached-side playback is handled by window close.
          this.updateAll();
        }
      });

      // Main window is the playback slave when program monitor is detached.
      // Follow playhead and play state coming from the detached program panel.
      window.electronAPI.panel.on('playhead:changed', (t) => {
        if (this.floatState['panel-program']) {
          state.playheadSec = t;
          preview.drawFrame(t);
          preview.renderPlayhead();
          app.updateUI();
        }
      });
      window.electronAPI.panel.on('playback:state', (payload) => {
        if (this.floatState['panel-program']) {
          state.isPlaying = !!payload.playing;
          { const b = document.getElementById('btn-program-play'); if (b) b.textContent = payload.playing ? '\u25A0' : '\u25B6'; }
        }
      });
    }
  },

  /* ---- Detached panel mode (separate window) ---- */
  initDetachedMode(panelId) {
    // Hide everything except the target panel
    document.body.style.margin = '0';
    document.body.style.background = '#0a0a0a';
    document.body.style.overflow = 'hidden';

    document.querySelectorAll('#workspace > .panel').forEach(p => {
      if (p.id !== panelId) p.style.display = 'none';
    });

    // Also hide the top menubar in detached windows (keep it simple)
    const menubar = document.getElementById('main-menu');
    if (menubar) menubar.style.display = 'none';

    // Initial render of this panel
    this.renderDetachedPanel(panelId);

    // If the program monitor is pulled out while playback is active, keep it playing
    // on the detached window instead of restarting from scratch.
    if (panelId === 'panel-program' && state.isPlaying && preview.video && preview.video.duration) {
      preview.seek(state.playheadSec);
      preview.togglePlay();
    }

    // Re-render whenever state arrives from main
    window.electronAPI.panel.onState((stateJson) => {
      try {
        const incoming = JSON.parse(stateJson);
        this.applyRemoteState(incoming);
        this.renderDetachedPanel(panelId);
        if (panelId === 'panel-program' && incoming.isPlaying !== undefined) {
          const shouldPlay = !!incoming.isPlaying;
          if (shouldPlay && !preview.isPlaying()) {
            preview.seek(incoming.playheadSec != null ? incoming.playheadSec : state.playheadSec);
            preview.togglePlay();
          } else if (!shouldPlay && preview.isPlaying()) {
            preview.togglePlay();
          }
        }
      } catch (e) {}
    });

    // Relay local interactions back to the main window (and other detached panels)
    const origPreviewSeek = preview.seek.bind(preview);
    preview.seek = (t) => {
      origPreviewSeek(t);
      window.electronAPI.panel.sendAction('playhead:changed', t);
    };
    const origSourceSeek = sourceMonitor.seek.bind(sourceMonitor);
    sourceMonitor.seek = (t) => {
      origSourceSeek(t);
      window.electronAPI.panel.sendAction('playhead:changed', t);
    };
    const origPreviewToggle = preview.togglePlay.bind(preview);
    preview.togglePlay = () => {
      origPreviewToggle();
      window.electronAPI.panel.sendAction('playhead:changed', state.playheadSec);
    };
  },

  renderDetachedPanel(panelId) {
    switch (panelId) {
      case 'panel-project': project.render(); break;
      case 'panel-source': sourceMonitor.render(); break;
      case 'panel-program': preview.render(); break;
      case 'panel-timeline': timeline.render(); break;
      case 'panel-effects': effects.render ? effects.render() : null; break;
      case 'panel-properties': this.updateInspector(); break;
      case 'panel-lumetri': break; // sliders self-update via events
      case 'panel-audio-mixer': audioMixer.renderStrips?.(); break;
      case 'panel-markers': this.renderMarkers(); break;
      default: break;
    }
    this.updateUI();
  },

  /* ---- State sync for detached windows ---- */
  syncState() {
    if (!window.electronAPI || this.isDetached) return;
    window.electronAPI.panel.sendAction('state:broadcast', JSON.stringify(state.serialize()));
  },

  applyRemoteState(incoming) {
    state.deserialize(incoming);
  },

  /* ---- Toggle float: detach to separate Electron window ---- */
  floatState: {},
  toggleFloat(panelId) {
    const el = document.getElementById(panelId);
    if (!el) return;
    // Detaching needs the desktop app (Electron). In a plain browser there is no
    // second window to open, and hiding the panel would leave no button to bring it back.
    if (!window.electronAPI) {
      alert('Detaching panels only works in the Temu Premiere desktop app. Run it with temu-premiere, not in a browser tab.');
      return;
    }
    const isFloating = this.floatState[panelId];

    if (!isFloating) {
      // Detach to separate Electron window
      this.floatState[panelId] = true;
      el.style.display = 'none';
      // If pulling the Program Monitor out while playing, stop the main-window
      // video (so it doesn't play hidden) but keep playback state so the detached
      // window resumes from the same playhead.
      if (panelId === 'panel-program' && preview.isPlaying()) {
        state.isPlaying = true;
        preview.video.pause();
        cancelAnimationFrame(preview.raf);
        preview.isPlayingFlag = false;
        audio.engine.stop();
      }
      if (window.electronAPI) {
        window.electronAPI.panel.create(panelId);
      }
      this.updateAll();
    } else {
      // Reattach to main window
      this.floatState[panelId] = false;
      el.style.display = '';
      if (window.electronAPI) {
        window.electronAPI.panel.close(panelId);
      }
      this.updateAll();
    }
  },

  /* ---- Existing methods (unchanged behavior) ---- */
  onKey(e) {
    if (this.isDetached) return; // detached panels ignore global hotkeys
    if (e.ctrlKey || e.metaKey) {
      switch (e.key.toLowerCase()) {
        case 'i': e.preventDefault(); project.import(); break;
        case 's': e.preventDefault(); this.saveProject(); break;
        case 'e': e.preventDefault(); exportMod.open(); break;
        case 'z': e.preventDefault();
          if (e.shiftKey) state.redo(); else state.undo();
          break;
      }
      return;
    }
    switch (e.key.toLowerCase()) {
      case ' ': e.preventDefault();
        if (document.activeElement.tagName === 'INPUT' || document.activeElement.tagName === 'TEXTAREA') return;
        preview.togglePlay();
        if (!preview.video.paused) sourceMonitor.video.pause();
        break;
      case 'i': e.preventDefault(); sourceMonitor.setIn(); break;
      case 'o': e.preventDefault(); sourceMonitor.setOut(); break;
      case ',': e.preventDefault(); sourceMonitor.addToTimeline('insert'); break;
      case '.': e.preventDefault(); sourceMonitor.addToTimeline('overwrite'); break;
      case 's': e.preventDefault(); timeline.splitAtPlayhead(); break;
      case 'delete': e.preventDefault(); timeline.deleteSelected(); break;
    }
  },

  newProject() {
    if (!confirm('Start a new project? Unsaved changes will be lost.')) return;
    state.newProject();
  },
  openProject() {
    const input = document.createElement('input');
    input.type = 'file'; input.accept = '.tpjson';
    input.onchange = (e) => {
      const f = e.target.files[0]; if (!f) return;
      const r = new FileReader();
      r.onload = (ev) => {
        try { state.loadProject(JSON.parse(ev.target.result)); }
        catch (err) { alert('Invalid project file.'); }
      };
      r.readAsText(f);
    };
    input.click();
  },
  saveProject() {
    const blob = new Blob([JSON.stringify(state.project, null, 2)], { type: 'application/json' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url; a.download = (state.project.name || 'sequence') + '.tpjson';
    a.click();
    URL.revokeObjectURL(url);
    storage.save(state.project);
  },
  quit() { if (window.electronAPI) window.close(); else window.close(); },
  showAbout() { document.getElementById('about-dialog').showModal(); },
  closeAbout() { document.getElementById('about-dialog').close(); },
  showShortcuts() { document.getElementById('shortcuts-dialog').showModal(); },
  closeShortcuts() { document.getElementById('shortcuts-dialog').close(); },

  /* ---- Keyframes ---- */
  addKeyframe(prop) {
    const clip = state.project.clips.find(c => c.id === state.selectedClipId);
    if (!clip) return;
    state.pushUndo();
    const curVal = state.getKeyframeValue(clip.id, prop, state.playheadSec);
    const defaultVal = prop === 'opacity' ? 100 : (prop === 'volume' ? 100 : (prop === 'scale' ? 100 : 0));
    const val = curVal !== null ? curVal : defaultVal;
    state.addKeyframe(clip.id, prop, state.playheadSec, val);
    state.selectedKF = clip.id + ':' + state.playheadSec;
    this.updateInspector();
    timeline.draw();
    preview.render();
  },
  removeKeyframe(prop) {
    const clip = state.project.clips.find(c => c.id === state.selectedClipId);
    if (!clip) return;
    state.pushUndo();
    state.removeKeyframe(clip.id, prop, state.playheadSec);
    state.selectedKF = null;
    this.updateInspector();
    timeline.draw();
    preview.render();
  },

  setWorkspace(ws) {
    document.querySelectorAll('menuitem[label^="Workspace:"]').forEach(m => m.classList.remove('active'));
    const panels = document.querySelectorAll('#col-right .panel');
    panels.forEach(p => p.style.display = 'none');
    if (ws === 'editing') {
      document.getElementById('panel-effects').style.display = '';
      document.getElementById('panel-properties').style.display = '';
      document.getElementById('panel-lumetri').style.display = '';
    } else if (ws === 'color') {
      document.getElementById('panel-lumetri').style.display = '';
    } else if (ws === 'audio') {
      document.getElementById('panel-effects').style.display = '';
    }
  },

  updateAll() {
    this.updateUI();
    if (!this.floatState['panel-project']) project.render();
    if (!this.floatState['panel-source']) sourceMonitor.render();
    if (!this.floatState['panel-program']) preview.render();
    if (!this.floatState['panel-timeline']) timeline.render();
    this.updateInspector();
    this.renderMarkers();
    // Broadcast state to detached windows
    this.syncState();
  },
  renderMarkers() {
    if (this.isDetached) return;
    const list = document.getElementById('markers-list');
    if (!list) return;
    list.innerHTML = '';
    const markers = state.markers || [];
    if (markers.length === 0) {
      list.innerHTML = '<div class="empty">No markers. Press <kbd>M</kbd> or click &#x1F4CC; to add.</div>';
      return;
    }
    const frag = document.createDocumentFragment();
    markers.forEach(m => {
      const d = document.createElement('div');
      d.className = 'marker-item';
      d.style.padding = '4px 8px';
      d.style.borderBottom = '1px solid #333';
      d.style.fontSize = '11px';
      d.style.cursor = 'pointer';
      d.style.display = 'flex'; d.style.gap = '8px'; d.style.alignItems = 'center';
      d.onclick = () => state.goToMarker(m.id);
      d.innerHTML = `
        <div style="width:10px;height:10px;border-radius:50%;background:${m.color || '#00d1b2'};flex-shrink:0;"></div>
        <div style="flex:1;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;">${this.esc(m.name)}</div>
        <div style="font-family:monospace;color:var(--text-muted);font-size:10px;">${state.fmt(m.time)}</div>
      `;
      frag.appendChild(d);
    });
    list.appendChild(frag);
  },
  esc(s) { return String(s).replace(/[&<>"']/g, c => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":"&#39;"}[c])); },
  updateUI() {
    if (this.isDetached) return;
    const sp = document.getElementById('btn-source-play');
    const pp = document.getElementById('btn-program-play');
    if (sp) sp.textContent = sourceMonitor.isPlaying() ? '&#x25A0;' : '&#x25B6;';
    if (pp) pp.textContent = preview.isPlaying() ? '&#x25A0;' : '&#x25B6;';
    document.getElementById('btn-snap').classList.toggle('active', state.snap);
    document.getElementById('btn-link').classList.toggle('active', state.linked);
    document.getElementById('btn-loop').classList.toggle('active', state.loop);
  },
  updateInspector() {
    if (this.isDetached) return;
    const none = document.getElementById('props-none');
    const clip = document.getElementById('props-clip');
    if (!state.selectedClipId) { none.classList.remove('hidden'); clip.classList.add('hidden'); return; }
    const c = state.project.clips.find(x => x.id === state.selectedClipId);
    if (!c) return;
    none.classList.add('hidden'); clip.classList.remove('hidden');
    document.getElementById('prop-name').value = c.name || '';
    document.getElementById('prop-duration').value = c.duration;
    document.getElementById('prop-x').value = c.x || 0;
    document.getElementById('prop-y').value = c.y || 0;
    document.getElementById('prop-scale').value = c.scale || 100;
    document.getElementById('prop-rotation').value = c.rotation || 0;
    document.getElementById('prop-opacity').value = c.opacity || 100;
    document.getElementById('prop-volume').value = c.volume || 100;
    document.getElementById('prop-text').value = c.text || '';
    document.getElementById('prop-text-color').value = c.textColor || '#ffffff';

    // Keyframe UI
    const kfVal = document.getElementById('kf-val');
    const curKF = state.getKeyframeValue(clip.id, 'opacity', state.playheadSec);
    if (kfVal) kfVal.textContent = (curKF !== null ? curKF : (c.opacity || 100)) + '%';

    const kfProps = ['opacity','scale','position','rotation','volume'];
    const hasAnyKF = kfProps.some(p => state.getKeyframes(clip.id, p).length > 0);

    const bind = (id, key, kfProp) => {
      const el = document.getElementById(id);
      el.onchange = () => {
        const v = parseFloat(el.value);
        c[key] = v;
        state.pushUndo();
        state.addKeyframe(clip.id, kfProp || key, state.playheadSec, v);
        state.selectedKF = clip.id + ':' + state.playheadSec;
        preview.render(); app.syncState(); this.updateInspector();
      };
      el.oninput = () => {
        const v = parseFloat(el.value);
        c[key] = v;
        preview.render();
      };
    };
    bind('prop-duration','duration');
    bind('prop-x','x','position');
    bind('prop-y','y','position');
    bind('prop-scale','scale');
    bind('prop-rotation','rotation');
    bind('prop-opacity','opacity');
    bind('prop-volume','volume');
    bind('prop-text','text');
    bind('prop-text-color','textColor');
  },

  showWelcome() {
    if (this.isDetached) return;
    if (localStorage.getItem('temuWelcomeShown') === '1') return;
    const d = document.getElementById('welcome-dialog');
    if (d) d.showModal();
  },
  closeWelcome() {
    localStorage.setItem('temuWelcomeShown', '1');
    const d = document.getElementById('welcome-dialog');
    if (d) d.close();
  },
};

window.addEventListener('DOMContentLoaded', () => { app.init(); app.showWelcome(); });

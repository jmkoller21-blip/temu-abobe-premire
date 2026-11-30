/* ============ app.js — coordinator ============ */
const app = {
  init() {
    state.init();
    project.init();
    sourceMonitor.init();
    preview.init();
    timeline.init();
    effects.init? effects.init() : null;
    lumetri.init();
    exportMod.init();

    // menu: import
    document.getElementById('btn-overwrite')?.addEventListener('click', () => sourceMonitor.overwriteIntoTimeline());
    // workspace switching
    window.electronAPI?.getVersion?.().then(v => {
      document.getElementById('about-version').textContent = v || state.version;
    });
    this.updateAll();
  },

  onKey(e) {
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

  showWelcome() {
    if (localStorage.getItem('temuWelcomeShown') === '1') return;
    const d = document.getElementById('welcome-dialog');
    if (d) d.showModal();
  },
  closeWelcome() {
    localStorage.setItem('temuWelcomeShown', '1');
    const d = document.getElementById('welcome-dialog');
    if (d) d.close();
  },

  /* Float / detach a panel so it can be moved to a separate screen */
  floatState: {},
  toggleFloat(panelId) {
    const el = document.getElementById(panelId);
    if (!el) return;
    const isFloating = this.floatState[panelId];
    this.floatState[panelId] = !isFloating;
    if (!isFloating) {
      el.classList.add('floating');
      el.style.position = 'fixed';
      el.style.left = '100px';
      el.style.top = '100px';
      el.style.zIndex = '1000';
      el.style.width = el.offsetWidth + 'px';
      el.style.height = el.offsetHeight + 'px';
      this.makeDraggable(el);
    } else {
      el.classList.remove('floating');
      el.style.position = '';
      el.style.left = '';
      el.style.top = '';
      el.style.zIndex = '';
      el.style.width = '';
      el.style.height = '';
    }
    this.updateAll();
  },

  makeDraggable(el) {
    if (el._draggable) return;
    el._draggable = true;
    const header = el.querySelector('.panel-header');
    if (!header) return;
    let startX, startY, startLeft, startTop;
    header.addEventListener('mousedown', (e) => {
      if (!el.classList.contains('floating')) return;
      startX = e.clientX; startY = e.clientY;
      startLeft = el.offsetLeft; startTop = el.offsetTop;
      const onMove = (ev) => {
        el.style.left = (startLeft + ev.clientX - startX) + 'px';
        el.style.top = (startTop + ev.clientY - startY) + 'px';
      };
      const onUp = () => {
        window.removeEventListener('mousemove', onMove);
        window.removeEventListener('mouseup', onUp);
      };
      window.addEventListener('mousemove', onMove);
      window.addEventListener('mouseup', onUp);
    });
  },
  setWorkspace(ws) {
    document.querySelectorAll('menuitem[label^="Workspace:"]').forEach(m => m.classList.remove('active'));
    // simple: hide/show right panels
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
    project.render();
    sourceMonitor.render();
    preview.render();
    timeline.render();
    this.updateInspector();
  },
  updateUI() {
    const sp = document.getElementById('btn-source-play');
    const pp = document.getElementById('btn-program-play');
    if (sp) sp.textContent = sourceMonitor.isPlaying() ? '&#x25A0;' : '&#x25B6;';
    if (pp) pp.textContent = preview.isPlaying() ? '&#x25A0;' : '&#x25B6;';
    document.getElementById('btn-snap').classList.toggle('active', state.snap);
    document.getElementById('btn-link').classList.toggle('active', state.linked);
    document.getElementById('btn-loop').classList.toggle('active', state.loop);
  },
  updateInspector() {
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

    const bind = (id, key) => {
      const el = document.getElementById(id);
      el.onchange = () => { c[key] = el.value; preview.render(); };
      el.oninput = () => { c[key] = el.value; preview.render(); };
    };
    bind('prop-duration','duration');
    bind('prop-x','x');
    bind('prop-y','y');
    bind('prop-scale','scale');
    bind('prop-rotation','rotation');
    bind('prop-opacity','opacity');
    bind('prop-volume','volume');
    bind('prop-text','text');
    bind('prop-text-color','textColor');
  },
};

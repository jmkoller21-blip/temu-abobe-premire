/* ============ app.js — coordinator ============ */
const app = {
  version: '1.0.0',
  project: null,
  undoStack: [],
  redoStack: [],
  maxUndo: 50,

  init() {
    this.project = {
      id: crypto.randomUUID(),
      name: 'Untitled',
      fps: 30,
      resolution: '1280x720',
      createdAt: Date.now(),
      clips: [],
      overlays: [],
      audio: null,
    };

    // Wire menu shortcuts
    window.addEventListener('keydown', (e) => this.onKey(e));

    // Export dialog
    document.getElementById('btn-export-start').addEventListener('click', () => {
      exportMod.start();
    });

    // Persist to IndexedDB
    storage.init().then(() => storage.load()).then(p => {
      if (p) this.loadProject(p);
    });

    // Electron version
    if (window.electronAPI) {
      window.electronAPI.getVersion().then(v => {
        document.getElementById('about-version').textContent = v || this.version;
      });
    }

    this.updateUI();
  },

  onKey(e) {
    if (e.ctrlKey || e.metaKey) {
      switch (e.key.toLowerCase()) {
        case 'i': e.preventDefault(); media.import(); break;
        case 's': e.preventDefault(); this.saveProject(); break;
        case 'e': e.preventDefault(); exportMod.open(); break;
        case 'z': e.preventDefault();
          if (e.shiftKey) this.redo(); else this.undo();
          break;
      }
      return;
    }
    switch (e.key.toLowerCase()) {
      case ' ': e.preventDefault(); preview.togglePlay(); break;
      case 's': timeline.splitAtPlayhead(); break;
      case 'delete': timeline.deleteSelected(); break;
    }
  },

  /* --- project state --- */
  newProject() {
    if (!confirm('Start a new project? Unsaved changes will be lost.')) return;
    this.project = {
      id: crypto.randomUUID(),
      name: 'Untitled',
      fps: 30,
      resolution: '1280x720',
      createdAt: Date.now(),
      clips: [],
      overlays: [],
      audio: null,
    };
    this.undoStack = []; this.redoStack = [];
    media.render();
    timeline.render();
    preview.render();
    this.updateUI();
  },

  openProject() {
    const input = document.createElement('input');
    input.type = 'file';
    input.accept = '.tpjson';
    input.onchange = (e) => {
      const f = e.target.files[0]; if (!f) return;
      const r = new FileReader();
      r.onload = (ev) => {
        try {
          const p = JSON.parse(ev.target.result);
          this.loadProject(p);
        } catch (err) { alert('Invalid project file.'); }
      };
      r.readAsText(f);
    };
    input.click();
  },

  saveProject() {
    const blob = new Blob([JSON.stringify(this.project, null, 2)], { type: 'application/json' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url; a.download = `${this.project.name}.tpjson`;
    a.click();
    URL.revokeObjectURL(url);
    storage.save(this.project);
  },

  loadProject(p) {
    this.project = p;
    media.render(); timeline.render(); preview.render();
    this.updateUI();
  },

  pushUndo() {
    const snap = JSON.parse(JSON.stringify(this.project));
    this.undoStack.push(snap);
    if (this.undoStack.length > this.maxUndo) this.undoStack.shift();
    this.redoStack = [];
  },

  undo() {
    if (this.undoStack.length === 0) return;
    this.redoStack.push(JSON.parse(JSON.stringify(this.project)));
    const prev = this.undoStack.pop();
    this.project = prev;
    media.render(); timeline.render(); preview.render();
    this.updateUI();
  },

  redo() {
    if (this.redoStack.length === 0) return;
    this.undoStack.push(JSON.parse(JSON.stringify(this.project)));
    const next = this.redoStack.pop();
    this.project = next;
    media.render(); timeline.render(); preview.render();
    this.updateUI();
  },

  addClip(mediaItem) {
    this.pushUndo();
    const clip = {
      id: crypto.randomUUID(),
      mediaId: mediaItem.id,
      name: mediaItem.name,
      start: 0,
      duration: mediaItem.duration || 5,
      track: 'video',
      offset: this.project.clips.length * 4, // stagger
      zIndex: this.project.clips.length,
      volume: 100,
      text: '',
      textColor: '#ffffff',
    };
    this.project.clips.push(clip);
    timeline.render();
    this.updateUI();
  },

  selectClip(id) {
    this.project.clips.forEach(c => c.selected = (c.id === id));
    timeline.render();
    this.updateInspector(id);
  },

  updateInspector(id) {
    const none = document.getElementById('inspector-none');
    const clipSec = document.getElementById('inspector-clip');
    if (!id) { none.classList.remove('hidden'); clipSec.classList.add('hidden'); return; }
    const clip = this.project.clips.find(c => c.id === id);
    if (!clip) return;
    none.classList.add('hidden'); clipSec.classList.remove('hidden');
    document.getElementById('prop-clip-name').value = clip.name || '';
    document.getElementById('prop-clip-start').value = clip.start;
    document.getElementById('prop-clip-dur').value = clip.duration;
    document.getElementById('prop-clip-vol').value = clip.volume;
    document.getElementById('prop-clip-text').value = clip.text;
    document.getElementById('prop-clip-text-color').value = clip.textColor;

    document.getElementById('prop-clip-name').onchange = (e) => { clip.name = e.target.value; timeline.render(); };
    document.getElementById('prop-clip-start').onchange = (e) => { clip.start = parseFloat(e.target.value) || 0; preview.render(); };
    document.getElementById('prop-clip-dur').onchange = (e) => { clip.duration = parseFloat(e.target.value) || 1; timeline.render(); preview.render(); };
    document.getElementById('prop-clip-vol').oninput = (e) => { clip.volume = parseInt(e.target.value) || 100; };
    document.getElementById('prop-clip-text').onchange = (e) => { clip.text = e.target.value; preview.render(); };
    document.getElementById('prop-clip-text-color').onchange = (e) => { clip.textColor = e.target.value; preview.render(); };
  },

  updateUI() {
    const play = document.getElementById('btn-play');
    if (play) play.textContent = preview.isPlaying() ? '&#10073;&#10073;' : '&#9654;';
  },

  quit() { if (window.electronAPI) window.close(); else window.close(); },
  showAbout() { document.getElementById('about-dialog').showModal(); },
  closeAbout() { document.getElementById('about-dialog').close(); },
  showShortcuts() { document.getElementById('shortcuts-dialog').showModal(); },
  closeShortcuts() { document.getElementById('shortcuts-dialog').close(); },
};

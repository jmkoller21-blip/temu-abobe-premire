/* ============ project.js — Project / Media panel ============ */
const project = {
  items: [],
  viewMode: 'list', // list | icon

  init() {
    document.getElementById('project-search').addEventListener('input', (e) => this.render());
    document.getElementById('project-view-btn').addEventListener('click', () => this.viewToggle());
  },

  viewToggle() {
    this.viewMode = this.viewMode === 'list' ? 'icon' : 'list';
    const btn = document.getElementById('project-view-btn');
    btn.textContent = this.viewMode === 'list' ? '&#x1F4CB;' : '&#x1F4F0;';
    this.render();
  },

  async import() {
    const input = document.createElement('input');
    input.type = 'file'; input.multiple = true;
    input.accept = 'video/*,audio/*';
    input.onchange = (e) => {
      Array.from(e.target.files || []).forEach(f => this.addFile(f));
    };
    input.click();
  },

  async addFile(file) {
    if (this.items.some(i => i.name === file.name && i.size === file.size)) return;
    let url;
    let mediaPath = null;
    if (window.electronAPI) {
      mediaPath = await window.electronAPI.media.import(file);
      url = 'file://' + mediaPath;
    } else {
      url = URL.createObjectURL(file);
    }
    const item = {
      id: crypto.randomUUID(), name: file.name, size: file.size, type: file.type,
      duration: 0, url, file, mediaPath, thumb: null,
    };
    const el = document.createElement(item.type.startsWith('video') ? 'video' : 'audio');
    el.preload = 'metadata'; el.src = item.url;
    el.onloadedmetadata = () => { item.duration = el.duration || 0; this.render(); };
    if (item.type.startsWith('video')) {
      el.onseeked = () => {
        const c = document.createElement('canvas'); c.width = 96; c.height = 54;
        const ctx = c.getContext('2d'); ctx.drawImage(el, 0, 0, 96, 54);
        item.thumb = c.toDataURL('image/png'); this.render();
      };
      el.currentTime = Math.min(1, el.duration || 1);
    } else {
      item.thumb = null;
      this.render();
    }
    this.items.push(item);
    this.render(); app.updateUI();
    audio.loadWaveform(item);
  },

  remove(id) {
    const item = this.items.find(i => i.id === id);
    if (item) {
      if (item.mediaPath && window.electronAPI) {
        window.electronAPI.media.remove(item.mediaPath);
      } else if (item.url && item.url.startsWith('blob:')) {
        URL.revokeObjectURL(item.url);
      }
    }
    this.items = this.items.filter(i => i.id !== id);
    state.project.clips = state.project.clips.filter(c => c.mediaId !== id);
    this.render(); timeline.render(); preview.render(); app.updateUI();
  },

  refresh() { this.render(); },

  render() {
    const list = document.getElementById('project-list');
    const empty = document.getElementById('project-empty');
    const q = document.getElementById('project-search').value.toLowerCase();
    list.innerHTML = '';
    const filtered = this.items.filter(i => i.name.toLowerCase().includes(q));
    if (filtered.length === 0) {
      empty.style.display = 'block'; return;
    }
    empty.style.display = 'none';
    filtered.forEach(item => {
      const div = document.createElement('div');
      div.className = 'project-item' + (state.selectedClipId === item.id ? ' selected' : '');
      div.dataset.id = item.id;
      div.onclick = (e) => {
        e.stopPropagation();
        state.selectClip(item.id);
        sourceMonitor.load(item.url);
      };
      div.ondblclick = () => timeline.addClipAt(item, state.playheadSec);
      const dur = state.fmtShort(item.duration);
      const size = this.fmtSize(item.size);
      if (this.viewMode === 'list') {
        div.innerHTML = `
          <div class="project-thumb">${item.thumb ? `<img src="${item.thumb}">` : (item.type.startsWith('audio')?'&#127925;':'&#128250;')}</div>
          <div class="project-info">
            <div class="project-name">${this.esc(item.name)}</div>
            <div class="project-dur">${dur} &bull; ${size}</div>
          </div>
        `;
      } else {
        div.innerHTML = `
          <div class="project-thumb" style="width:72px;height:54px;">
            ${item.thumb ? `<img src="${item.thumb}">` : `<div style="width:100%;height:100%;display:flex;align-items:center;justify-content:center;font-size:14px;color:#666;">${item.type.startsWith('audio')?'&#127925;':'&#128250;'}</div>`}
          </div>
          <div class="project-info" style="min-width:72px;">
            <div class="project-name">${this.esc(item.name)}</div>
            <div class="project-dur">${dur}</div>
          </div>
        `;
      }
      list.appendChild(div);
    });
  },

  esc(s) { return String(s).replace(/[&<>"']/g, c => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":"&#39;"}[c])); },
  fmtSize(b) {
    if (!b) return '0 B';
    const k = 1024; const sizes = ['B','KB','MB','GB'];
    const i = Math.floor(Math.log(b) / Math.log(k));
    return `${(b / Math.pow(k, i)).toPrecision(3)} ${sizes[i]}`;
  },
};

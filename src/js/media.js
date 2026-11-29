/* ============ media.js — media library ============ */
const media = {
  items: [],

  init() {
    document.getElementById('btn-import').addEventListener('click', () => this.import());
  },

  async import() {
    const input = document.createElement('input');
    input.type = 'file';
    input.multiple = true;
    input.accept = 'video/*,audio/*';
    input.onchange = (e) => {
      const files = Array.from(e.target.files || []);
      files.forEach(f => this.addFile(f));
    };
    input.click();
  },

  addFile(file) {
    // Avoid duplicates
    if (this.items.some(i => i.name === file.name && i.size === file.size)) return;

    const item = {
      id: crypto.randomUUID(),
      name: file.name,
      size: file.size,
      type: file.type,
      duration: 0,
      url: URL.createObjectURL(file),
      file,
    };

    // Probe duration for video/audio
    const el = document.createElement(item.type.startsWith('video') ? 'video' : 'audio');
    el.preload = 'metadata';
    el.src = item.url;
    el.onloadedmetadata = () => {
      item.duration = el.duration || 0;
      this.render();
    };

    // Generate thumbnail for video
    if (item.type.startsWith('video')) {
      el.onseeked = () => {
        const c = document.createElement('canvas');
        c.width = 96; c.height = 54;
        const ctx = c.getContext('2d');
        ctx.drawImage(el, 0, 0, 96, 54);
        item.thumb = c.toDataURL('image/png');
        this.render();
      };
      el.currentTime = Math.min(1, el.duration || 1);
    } else {
      item.thumb = null;
      this.render();
    }

    this.items.push(item);
    this.render();
    app.updateUI();
  },

  remove(id) {
    const item = this.items.find(i => i.id === id);
    if (item) URL.revokeObjectURL(item.url);
    this.items = this.items.filter(i => i.id !== id);
    // Remove from timeline clips referencing this media
    app.project.clips = app.project.clips.filter(c => c.mediaId !== id);
    this.render(); timeline.render(); preview.render();
  },

  render() {
    const list = document.getElementById('media-list');
    const empty = document.getElementById('media-empty');
    list.innerHTML = '';
    if (this.items.length === 0) {
      empty.style.display = 'block';
      return;
    }
    empty.style.display = 'none';
    this.items.forEach(item => {
      const div = document.createElement('div');
      div.className = 'media-item'; div.dataset.id = item.id;
      div.onclick = () => app.addClip(item);
      div.innerHTML = `
        <div class="media-thumb">
          ${item.thumb ? `<img src="${item.thumb}">` : `<div style="width:100%;height:100%;display:flex;align-items:center;justify-content:center;font-size:10px;color:#666;">${item.type.startsWith('audio')?'&#127925;':'&#128250;'}</div>`}
        </div>
        <div class="media-info">
          <div class="media-name">${this.esc(item.name)}</div>
          <div class="media-dur">${this.fmt(item.duration)} &bull; ${this.fmtSize(item.size)}</div>
        </div>
      `;
      list.appendChild(div);
    });
  },

  esc(s) { return String(s).replace(/[&<>"']/g, c => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":"&#39;"}[c])); },
  fmt(sec) {
    if (!sec) return '0:00';
    const m = Math.floor(sec / 60); const s = Math.floor(sec % 60);
    return `${m}:${s.toString().padStart(2,'0')}`;
  },
  fmtSize(b) {
    if (!b) return '0 B';
    const k = 1024; const sizes = ['B','KB','MB','GB'];
    const i = Math.floor(Math.log(b) / Math.log(k));
    return `${(b / Math.pow(k, i)).toPrecision(3)} ${sizes[i]}`;
  },
};

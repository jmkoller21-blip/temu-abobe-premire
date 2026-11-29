/* ============ storage.js — IndexedDB project persistence ============ */
const storage = {
  db: null,
  name: 'TemuPremiereDB',
  version: 1,

  init() {
    return new Promise((resolve, reject) => {
      const req = indexedDB.open(this.name, this.version);
      req.onupgradeneeded = () => {
        req.db.createObjectStore('projects', { keyPath: 'id' });
      };
      req.onsuccess = () => { this.db = req.db; resolve(); };
      req.onerror = () => reject(req.error);
    });
  },

  save(project) {
    if (!this.db) return;
    const tx = this.db.transaction('projects', 'readwrite');
    tx.objectStore('projects').put(project);
  },

  load() {
    return new Promise((resolve) => {
      if (!this.db) return resolve(null);
      const tx = this.db.transaction('projects', 'readonly');
      const all = tx.objectStore('projects').getAll();
      all.onsuccess = () => {
        const list = all.result;
        resolve(list.length ? list[list.length - 1] : null);
      };
    });
  },
};

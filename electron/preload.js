const { contextBridge, ipcRenderer } = require('electron');

contextBridge.exposeInMainWorld('electronAPI', {
  getVersion: () => ipcRenderer.invoke('app:get-version'),
  openExternal: (url) => ipcRenderer.invoke('shell:open', url),

  // Persistent media: save imported files so file:// URLs work across detached windows
  media: {
    import: async (file) => {
      const ab = await file.arrayBuffer();
      const filePath = await ipcRenderer.invoke('media:import', { name: file.name, arrayBuffer: ab });
      return filePath; // absolute path; renderer prepends 'file://'
    },
    remove: (filePath) => ipcRenderer.invoke('media:remove', filePath),
  },

  // Detached panel management
  panel: {
    create: (panelId) => ipcRenderer.invoke('panel:create', panelId),
    close: (panelId) => ipcRenderer.invoke('panel:close', panelId),
    list: () => ipcRenderer.invoke('panel:list'),
    // Subscribe to state broadcasts from the main window
    onState: (callback) => {
      const handler = (_event, stateJson) => callback(stateJson);
      ipcRenderer.on('state:broadcast', handler);
      return () => ipcRenderer.removeListener('state:broadcast', handler);
    },
    // Subscribe to any relayed channel (e.g. 'playhead:changed')
    on: (channel, callback) => {
      const handler = (_event, ...args) => callback(...args);
      ipcRenderer.on(channel, handler);
      return () => ipcRenderer.removeListener(channel, handler);
    },
    // Send a user action back to the main window (broadcast to all windows)
    sendAction: (action, payload) => ipcRenderer.send('panel:relay', action, payload),
  },
});

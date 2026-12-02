const { app, BrowserWindow, ipcMain, shell } = require('electron');
const path = require('path');
const fs = require('fs');

// Persistent media storage so file:// URLs work across all Electron windows
const MEDIA_DIR = path.join(app.getPath('userData'), 'temu-premiere', 'media');
fs.mkdirSync(MEDIA_DIR, { recursive: true });

const panelWindows = new Map();
let mainWindow = null;

function createMainWindow() {
  const win = new BrowserWindow({
    width: 1280,
    height: 800,
    minWidth: 1024,
    minHeight: 640,
    webPreferences: {
      preload: path.join(__dirname, 'preload.js'),
      contextIsolation: true,
      nodeIntegration: false,
    },
    icon: path.join(__dirname, '../src/assets/icon-512.png'),
    show: false,
    title: 'Temu Premiere',
  });
  win.loadFile(path.join(__dirname, '../src/index.html'));
  win.once('ready-to-show', () => win.show());
  win.on('closed', () => { if (win === mainWindow) mainWindow = null; });
  mainWindow = win;
  return win;
}

function createPanelWindow(panelId) {
  if (panelWindows.has(panelId)) {
    const existing = panelWindows.get(panelId);
    if (!existing.isDestroyed()) { existing.focus(); return existing; }
    panelWindows.delete(panelId);
  }
  // Panel-specific default sizes so video panels are usable on a second screen
  let width = 420, height = 520;
  if (panelId === 'panel-program') { width = 960; height = 600; }
  else if (panelId === 'panel-timeline') { width = 800; height = 400; }
  else if (panelId === 'panel-source') { width = 560; height = 420; }
  else if (panelId === 'panel-project') { width = 360; height = 480; }
  const win = new BrowserWindow({
    width,
    height,
    minWidth: 300,
    minHeight: 240,
    webPreferences: {
      preload: path.join(__dirname, 'preload.js'),
      contextIsolation: true,
      nodeIntegration: false,
    },
    icon: path.join(__dirname, '../src/assets/icon-512.png'),
    title: 'Temu Premiere — ' + panelId,
    show: false,
  });
  win.loadFile(path.join(__dirname, '../src/index.html'), { query: { detached: panelId } });
  win.once('ready-to-show', () => win.show());
  win.on('closed', () => {
    panelWindows.delete(panelId);
    if (mainWindow && !mainWindow.isDestroyed()) {
      mainWindow.webContents.send('panel:window-closed', panelId);
    }
  });
  panelWindows.set(panelId, win);
  return win;
}

function closePanelWindow(panelId) {
  const win = panelWindows.get(panelId);
  if (win && !win.isDestroyed()) win.close();
}

function broadcast(channel, ...args) {
  for (const win of BrowserWindow.getAllWindows()) {
    if (!win.isDestroyed() && win.webContents) {
      try { win.webContents.send(channel, ...args); } catch (e) {}
    }
  }
}

app.whenReady().then(() => {
  createMainWindow();
  app.on('activate', () => {
    if (BrowserWindow.getAllWindows().length === 0) createMainWindow();
  });
});

app.on('window-all-closed', () => {
  if (process.platform !== 'darwin') app.quit();
});

ipcMain.handle('panel:create', (_, panelId) => { createPanelWindow(panelId); return { ok: true }; });
ipcMain.handle('panel:close', (_, panelId) => { closePanelWindow(panelId); return { ok: true }; });
ipcMain.handle('panel:list', () => Array.from(panelWindows.keys()));
ipcMain.on('panel:relay', (_, channel, payload) => { broadcast(channel, payload); });
ipcMain.handle('app:get-version', () => app.getVersion());
ipcMain.handle('shell:open', async (_, url) => { await shell.openExternal(url); });

/* ---- Persistent media (file:// URLs work across detached windows) ---- */
ipcMain.handle('media:import', async (_, { name, arrayBuffer }) => {
  const safeName = String(name).replace(/[^a-zA-Z0-9._-]/g, '_') || 'media';
  let destPath = path.join(MEDIA_DIR, safeName);
  let counter = 1;
  while (fs.existsSync(destPath)) {
    destPath = path.join(MEDIA_DIR, `${counter}_${safeName}`);
    counter++;
  }
  fs.writeFileSync(destPath, Buffer.from(arrayBuffer));
  return destPath; // absolute path; renderer turns it into file:// URL
});
ipcMain.handle('media:remove', async (_, filePath) => {
  try { fs.unlinkSync(filePath); } catch (e) { /* already gone */ }
});

const { app, BrowserWindow, ipcMain, shell } = require('electron');
const path = require('path');
const fs = require('fs');

function createWindow() {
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
  });

  win.loadFile(path.join(__dirname, '../src/index.html'));

  win.once('ready-to-show', () => {
    win.show();
  });

  return win;
}

let mainWindow = null;

app.whenReady().then(() => {
  mainWindow = createWindow();

  app.on('activate', () => {
    if (BrowserWindow.getAllWindows().length === 0) {
      mainWindow = createWindow();
    }
  });
});

app.on('window-all-closed', () => {
  if (process.platform !== 'darwin') {
    app.quit();
  }
});

// Expose app version for the About dialog
ipcMain.handle('app:get-version', () => app.getVersion());

// Open external links in default browser
ipcMain.handle('shell:open', async (_, url) => {
  await shell.openExternal(url);
});

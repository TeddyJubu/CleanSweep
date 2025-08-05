const { contextBridge, ipcRenderer } = require('electron');

/**
 * Exposes secure API to the renderer process
 * This acts as a bridge between the main process and React app
 */
contextBridge.exposeInMainWorld('electronAPI', {
  /**
   * Scans for files associated with an application
   * @param {string} appPath - Path to the .app bundle
   * @returns {Promise} Promise resolving to scan results
   */
  scanApp: (appPath) => ipcRenderer.invoke('scan-app', appPath),
  
  /**
   * Deletes specified files
   * @param {Array} filePaths - Array of file paths to delete
   * @returns {Promise} Promise resolving to deletion results
   */
  deleteFiles: (filePaths) => ipcRenderer.invoke('delete-files', filePaths),
  
  /**
   * Shows file selection dialog
   * @returns {Promise} Promise resolving to selected file path
   */
  showFileDialog: () => ipcRenderer.invoke('show-file-dialog'),
  
  /**
   * Tests if the app has proper permissions to delete files
   * @returns {Promise} Promise resolving to test results
   */
  testPermissions: () => ipcRenderer.invoke('test-permissions')
});
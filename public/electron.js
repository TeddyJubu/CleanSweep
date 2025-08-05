const { app, BrowserWindow, ipcMain, dialog } = require('electron');
const path = require('path');
const isDev = require('electron-is-dev');
const fs = require('fs').promises;
const { exec } = require('child_process');
const { promisify } = require('util');
const os = require('os');

const execAsync = promisify(exec);

let mainWindow;

/**
 * Creates the main application window
 */
function createWindow() {
  mainWindow = new BrowserWindow({
    width: 1000,
    height: 700,
    minWidth: 800,
    minHeight: 600,
    webPreferences: {
      nodeIntegration: false,
      contextIsolation: true,
      enableRemoteModule: false,
      preload: path.join(__dirname, 'preload.js')
    },
    titleBarStyle: 'hiddenInset',
    show: false
  });

  mainWindow.loadURL(
    isDev
      ? 'http://localhost:3000'
      : `file://${path.join(__dirname, '../build/index.html')}`
  );

  mainWindow.once('ready-to-show', () => {
    mainWindow.show();
  });

  if (isDev) {
    mainWindow.webContents.openDevTools();
    
    // Install React DevTools extension
    const { default: installExtension, REACT_DEVELOPER_TOOLS } = require('electron-devtools-installer');
    installExtension(REACT_DEVELOPER_TOOLS)
      .then((name) => console.log(`Added Extension: ${name}`))
      .catch((err) => console.log('An error occurred: ', err));
  }
}

app.whenReady().then(createWindow);

app.on('window-all-closed', () => {
  if (process.platform !== 'darwin') {
    app.quit();
  }
});

app.on('activate', () => {
  if (BrowserWindow.getAllWindows().length === 0) {
    createWindow();
  }
});

/**
 * Scans for application-related files in common macOS locations
 * @param {string} appPath - Full path to the .app bundle
 * @param {string} appName - Name of the application to scan for
 * @returns {Promise<Array>} Array of found files and their sizes
 */
async function scanForAppFiles(appPath, appName) {
  const homeDir = os.homedir();
  
  // Create case-insensitive search patterns
  const appNameLower = appName.toLowerCase();
  const appNameUpper = appName.toUpperCase();
  const appNameTitle = appName.charAt(0).toUpperCase() + appName.slice(1).toLowerCase();
  
  const searchDirectories = [
    `"${homeDir}/Library/Preferences"`,
    `"${homeDir}/Library/Application Support"`,
    `"${homeDir}/Library/Caches"`,
    `"${homeDir}/Library/Logs"`,
    `"${homeDir}/Library/Saved Application State"`,
    `"${homeDir}/Library/LaunchAgents"`,
    `"/Library/LaunchDaemons"`,
    `"/Library/Application Support"`,
    `"/Library/Preferences"`,
    `"${homeDir}/Library/Cookies"`,
    `"${homeDir}/Library/WebKit"`
  ];

  const foundFiles = [];

  // First, add the main .app bundle itself
  try {
    const stats = await fs.stat(appPath);
    const appSize = await getDirectorySize(appPath);
    foundFiles.push({
      path: appPath,
      size: appSize,
      type: 'Application Bundle'
    });
    console.log(`Added main app bundle: ${appPath} (${appSize} bytes)`);
  } catch (error) {
    console.error('Error getting app bundle stats:', error);
  }

  // Then scan for associated files and directories
  for (const searchDir of searchDirectories) {
    try {
      // Use find with case-insensitive search for the app name
      const findCommand = `find ${searchDir} -iname "*${appName}*" \\( -type f -o -type d \\) 2>/dev/null || true`;
      console.log(`Searching: ${findCommand}`);
      
      const { stdout } = await execAsync(findCommand);
      if (stdout.trim()) {
        const items = stdout.trim().split('\n');
        console.log(`Found ${items.length} items in ${searchDir}`);
        
        for (const item of items) {
          try {
            const stats = await fs.stat(item);
            let size = stats.size;
            
            // If it's a directory, calculate its total size
            if (stats.isDirectory()) {
              size = await getDirectorySize(item);
            }
            
            foundFiles.push({
              path: item,
              size: size,
              type: getFileType(item)
            });
            console.log(`Added: ${item} (${size} bytes)`);
          } catch (error) {
            // File might have been deleted or inaccessible
            console.log(`Could not access: ${item}`);
          }
        }
      }
    } catch (error) {
      // Path doesn't exist or permission denied
      console.log(`Search directory failed: ${searchDir}`);
    }
  }

  console.log(`Total files found: ${foundFiles.length}`);
  return foundFiles;
}

/**
 * Calculates the total size of a directory recursively
 * @param {string} dirPath - Path to the directory
 * @returns {Promise<number>} Total size in bytes
 */
async function getDirectorySize(dirPath) {
  try {
    const { stdout } = await execAsync(`du -sk "${dirPath}" | cut -f1`);
    return parseInt(stdout.trim()) * 1024; // Convert KB to bytes
  } catch (error) {
    return 0;
  }
}

/**
 * Determines the type of file based on its path
 * @param {string} filePath - Path to the file
 * @returns {string} File type category
 */
function getFileType(filePath) {
  if (filePath.endsWith('.app')) return 'Application Bundle';
  if (filePath.includes('/Preferences/')) return 'Preferences';
  if (filePath.includes('/Caches/')) return 'Cache';
  if (filePath.includes('/Logs/')) return 'Logs';
  if (filePath.includes('/Application Support/')) return 'Application Support';
  if (filePath.includes('/LaunchAgents/') || filePath.includes('/LaunchDaemons/')) return 'Launch Agents';
  if (filePath.includes('/Saved Application State/')) return 'Saved State';
  if (filePath.includes('/Cookies/')) return 'Cookies';
  if (filePath.includes('/WebKit/')) return 'WebKit Data';
  return 'Other';
}

/**
 * Formats file size in human readable format
 * @param {number} bytes - Size in bytes
 * @returns {string} Formatted size string
 */
function formatFileSize(bytes) {
  if (bytes === 0) return '0 Bytes';
  const k = 1024;
  const sizes = ['Bytes', 'KB', 'MB', 'GB'];
  const i = Math.floor(Math.log(bytes) / Math.log(k));
  return parseFloat((bytes / Math.pow(k, i)).toFixed(2)) + ' ' + sizes[i];
}

// IPC handlers
ipcMain.handle('scan-app', async (event, appPath) => {
  try {
    const appName = path.basename(appPath, '.app');
    const files = await scanForAppFiles(appPath, appName);
    return { success: true, files };
  } catch (error) {
    return { success: false, error: error.message };
  }
});

/**
 * Checks if an application is currently running
 * @param {string} appPath - Path to the .app bundle
 * @returns {Promise<boolean>} Whether the app is running
 */
async function isAppRunning(appPath) {
  try {
    const appName = path.basename(appPath, '.app');
    const { stdout } = await execAsync(`pgrep -f "${appName}"`);
    return stdout.trim().length > 0;
  } catch (error) {
    // pgrep returns non-zero exit code when no processes found
    return false;
  }
}

/**
 * Attempts to quit a running application
 * @param {string} appPath - Path to the .app bundle
 * @returns {Promise<boolean>} Whether the app was successfully quit
 */
async function quitApp(appPath) {
  try {
    const appName = path.basename(appPath, '.app');
    console.log(`Attempting to quit ${appName}...`);
    
    // Try to quit gracefully using AppleScript
    const quitCommand = `osascript -e 'tell application "${appName}" to quit'`;
    await execAsync(quitCommand);
    
    // Wait a moment for the app to quit
    await new Promise(resolve => setTimeout(resolve, 2000));
    
    // Check if it's still running
    const stillRunning = await isAppRunning(appPath);
    if (!stillRunning) {
      console.log(`✅ Successfully quit ${appName}`);
      return true;
    }
    
    // If still running, try force quit
    console.log(`${appName} still running, trying force quit...`);
    const forceQuitCommand = `pkill -f "${appName}"`;
    await execAsync(forceQuitCommand);
    
    // Wait and check again
    await new Promise(resolve => setTimeout(resolve, 1000));
    const finalCheck = await isAppRunning(appPath);
    
    if (!finalCheck) {
      console.log(`✅ Successfully force quit ${appName}`);
      return true;
    }
    
    console.log(`❌ Failed to quit ${appName}`);
    return false;
  } catch (error) {
    console.log(`Error quitting app: ${error.message}`);
    return false;
  }
}

/**
 * Test function to check if we can actually delete files
 */
ipcMain.handle('test-permissions', async () => {
  try {
    const testDir = path.join(os.tmpdir(), 'cleansweep-test');
    const testFile = path.join(testDir, 'test.txt');
    
    console.log('Testing permissions...');
    console.log(`Creating test directory: ${testDir}`);
    
    // Create test directory and file
    await fs.mkdir(testDir, { recursive: true });
    await fs.writeFile(testFile, 'test content');
    
    console.log('Test file created successfully');
    
    // Try to delete the test file
    await fs.unlink(testFile);
    console.log('Test file deleted successfully');
    
    // Try to delete the test directory
    await fs.rmdir(testDir);
    console.log('Test directory deleted successfully');
    
    return { success: true, message: 'Permissions test passed' };
  } catch (error) {
    console.error('Permissions test failed:', error);
    return { success: false, error: error.message };
  }
});

/**
 * Requests permission to delete files (for production deployment)
 * @param {Array} filePaths - Array of file paths to delete
 * @returns {Promise<boolean>} Whether permission was granted
 */
async function requestDeletionPermission(filePaths) {
  const { dialog } = require('electron');
  
  const fileCount = filePaths.length;
  const appBundles = filePaths.filter(path => path.endsWith('.app')).length;
  
  let message = `Are you sure you want to permanently delete ${fileCount} item${fileCount > 1 ? 's' : ''}?`;
  
  if (appBundles > 0) {
    message += `\n\nThis includes ${appBundles} application${appBundles > 1 ? 's' : ''} that will be completely removed from your system.`;
  }
  
  message += '\n\nThis action cannot be undone.';
  
  const result = await dialog.showMessageBox(mainWindow, {
    type: 'warning',
    buttons: ['Cancel', 'Delete'],
    defaultId: 0,
    cancelId: 0,
    title: 'Confirm Deletion',
    message: 'Permanent Deletion Warning',
    detail: message,
    icon: null
  });
  
  return result.response === 1; // 1 = Delete button
}

ipcMain.handle('delete-files', async (event, filePaths) => {
  const results = [];
  
  console.log(`Starting deletion process for ${filePaths.length} files/directories`);
  console.log('Files to delete:', filePaths);
  
  // Request permission before proceeding with deletion
  const hasPermission = await requestDeletionPermission(filePaths);
  
  if (!hasPermission) {
    console.log('User cancelled the deletion operation');
    // User cancelled the operation
    return filePaths.map(path => ({
      path,
      success: false,
      error: 'Operation cancelled by user'
    }));
  }
  
  console.log('User granted permission, proceeding with deletion...');
  
  for (const filePath of filePaths) {
    try {
      console.log(`Processing: ${filePath}`);
      
      // Check if file/directory exists first
      const exists = await fs.access(filePath).then(() => true).catch(() => false);
      if (!exists) {
        console.log(`File does not exist: ${filePath}`);
        results.push({ path: filePath, success: false, error: 'File does not exist' });
        continue;
      }

      const stats = await fs.stat(filePath);
      console.log(`File stats - isDirectory: ${stats.isDirectory()}, isFile: ${stats.isFile()}`);
      
      if (stats.isDirectory() || filePath.endsWith('.app')) {
        // For .app bundles, check if it's running and quit it first
        if (filePath.endsWith('.app')) {
          const isRunning = await isAppRunning(filePath);
          if (isRunning) {
            console.log(`App is currently running: ${filePath}`);
            const quitSuccess = await quitApp(filePath);
            if (!quitSuccess) {
              throw new Error('Cannot delete app: Failed to quit the running application. Please quit the app manually and try again.');
            }
          }
        }
        
        // For .app bundles, try multiple deletion strategies
        console.log(`Attempting to delete directory/app bundle: ${filePath}`);
        
        let deleteSuccess = false;
        let lastError = null;
        
        // Strategy 1: Try sudo rm -rf (for system-protected apps)
        if (filePath.startsWith('/Applications/')) {
          try {
            console.log(`Trying sudo rm -rf for system app: ${filePath}`);
            const sudoCommand = `sudo rm -rf "${filePath}"`;
            const { stdout, stderr } = await execAsync(sudoCommand);
            if (stderr && !stderr.includes('Password:')) {
              console.log(`sudo rm stderr: ${stderr}`);
            }
            
            // Check if deletion was successful
            const stillExists = await fs.access(filePath).then(() => true).catch(() => false);
            if (!stillExists) {
              deleteSuccess = true;
              console.log(`✅ Successfully deleted with sudo: ${filePath}`);
            }
          } catch (error) {
            console.log(`sudo rm failed: ${error.message}`);
            lastError = error;
          }
        }
        
        // Strategy 2: Try regular rm -rf if sudo failed or not needed
        if (!deleteSuccess) {
          try {
            console.log(`Trying regular rm -rf: ${filePath}`);
            const deleteCommand = `rm -rf "${filePath}"`;
            const { stdout, stderr } = await execAsync(deleteCommand);
            if (stderr) {
              console.log(`rm stderr: ${stderr}`);
            }
            
            // Check if deletion was successful
            const stillExists = await fs.access(filePath).then(() => true).catch(() => false);
            if (!stillExists) {
              deleteSuccess = true;
              console.log(`✅ Successfully deleted with rm: ${filePath}`);
            }
          } catch (error) {
            console.log(`regular rm failed: ${error.message}`);
            lastError = error;
          }
        }
        
        // Strategy 3: Try moving to trash as fallback
        if (!deleteSuccess) {
          try {
            console.log(`Trying to move to trash: ${filePath}`);
            const trashCommand = `osascript -e 'tell application "Finder" to delete POSIX file "${filePath}"'`;
            await execAsync(trashCommand);
            
            // Check if deletion was successful
            const stillExists = await fs.access(filePath).then(() => true).catch(() => false);
            if (!stillExists) {
              deleteSuccess = true;
              console.log(`✅ Successfully moved to trash: ${filePath}`);
            }
          } catch (error) {
            console.log(`move to trash failed: ${error.message}`);
            lastError = error;
          }
        }
        
        if (!deleteSuccess) {
          throw lastError || new Error('All deletion strategies failed');
        }
        
      } else {
        // Use fs.unlink for regular files
        console.log(`Attempting to delete file with fs.unlink: ${filePath}`);
        await fs.unlink(filePath);
        
        // Verify deletion was successful
        const stillExists = await fs.access(filePath).then(() => true).catch(() => false);
        if (stillExists) {
          throw new Error('File still exists after deletion attempt');
        }
      }
      
      results.push({ path: filePath, success: true });
      console.log(`✅ Successfully deleted: ${filePath}`);
    } catch (error) {
      console.error(`❌ Failed to delete ${filePath}:`, error.message);
      console.error('Full error:', error);
      results.push({ path: filePath, success: false, error: error.message });
    }
  }
  
  console.log(`Deletion process completed. Results:`, results);
  return results;
});

ipcMain.handle('show-file-dialog', async () => {
  const result = await dialog.showOpenDialog(mainWindow, {
    properties: ['openFile'],
    filters: [
      { name: 'Applications', extensions: ['app'] }
    ]
  });
  
  return result;
});
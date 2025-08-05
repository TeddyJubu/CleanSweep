import React, { useState, useCallback } from 'react';
import styled from 'styled-components';
import { motion, AnimatePresence } from 'framer-motion';
import DropZone from './components/DropZone';
import ScanResults from './components/ScanResults';
import ProgressBar from './components/ProgressBar';
import CompletionSummary from './components/CompletionSummary';
import DarkModeToggle from './components/DarkModeToggle';

const AppContainer = styled.div`
  height: 100vh;
  display: flex;
  flex-direction: column;
  background: var(--background);
  color: var(--foreground);
  font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
  overflow: hidden;
  transition: background-color 0.2s ease, color 0.2s ease;
`;

const Header = styled.header`
  text-align: center;
  padding: 40px 30px 30px 30px;
  background: var(--card);
  border-bottom: 1px solid var(--border);
  transition: background-color 0.2s ease, border-color 0.2s ease;
`;

const Title = styled.h1`
  margin: 0;
  font-size: 3.5rem; /* 56px - between 48-64px range */
  font-weight: 600; /* Semibold */
  letter-spacing: -0.025em; /* Tight */
  font-family: 'Open Sans', sans-serif;
  color: var(--primary);
  transition: color 0.2s ease;
`;

const Subtitle = styled.p`
  margin: 8px 0 0 0;
  color: var(--muted-foreground);
  font-size: var(--text-lg);
  font-weight: var(--font-weight-normal);
  transition: color 0.2s ease;
`;

const MainContent = styled.div`
  flex: 1;
  display: flex;
  flex-direction: column;
  padding: 30px;
  overflow: hidden;
`;

/**
 * Main application component that manages the overall state and flow
 */
function App() {
  const [currentStep, setCurrentStep] = useState('drop'); // 'drop', 'scanning', 'results', 'deleting', 'complete'
  const [scanResults, setScanResults] = useState(null);
  const [selectedFiles, setSelectedFiles] = useState([]);
  const [progress, setProgress] = useState(0);
  const [appName, setAppName] = useState('');
  const [deletionSummary, setDeletionSummary] = useState(null);

  /**
   * Handles the app drop event and initiates scanning
   * @param {string} appPath - Path to the dropped .app bundle
   */
  const handleAppDrop = useCallback(async (appPath) => {
    const name = appPath.split('/').pop().replace('.app', '');
    setAppName(name);
    setCurrentStep('scanning');
    setProgress(0);

    try {
      // Simulate progress during scanning
      const progressInterval = setInterval(() => {
        setProgress(prev => Math.min(prev + 10, 90));
      }, 200);

      const result = await window.electronAPI.scanApp(appPath);
      
      clearInterval(progressInterval);
      setProgress(100);

      if (result.success) {
        setScanResults(result.files);
        setSelectedFiles(result.files.map(file => file.path));
        setTimeout(() => setCurrentStep('results'), 500);
      } else {
        console.error('Scan failed:', result.error);
        setCurrentStep('drop');
      }
    } catch (error) {
      console.error('Error scanning app:', error);
      setCurrentStep('drop');
    }
  }, []);

  /**
   * Handles the deletion of selected files
   */
  const handleDeleteFiles = useCallback(async () => {
    setCurrentStep('deleting');
    setProgress(0);

    try {
      // Simulate progress during deletion
      const progressInterval = setInterval(() => {
        setProgress(prev => Math.min(prev + 15, 90));
      }, 100);

      const results = await window.electronAPI.deleteFiles(selectedFiles);
      
      clearInterval(progressInterval);
      setProgress(100);

      // Count successful deletions and calculate total size
      const successfulDeletions = results.filter(result => result.success);
      const failedDeletions = results.filter(result => !result.success);
      const cancelledByUser = failedDeletions.some(result => result.error === 'Operation cancelled by user');
      
      if (cancelledByUser) {
        // User cancelled the operation, return to results view
        console.log('Deletion cancelled by user');
        setCurrentStep('results');
        return;
      }
      
      if (failedDeletions.length > 0) {
        console.warn('Some files failed to delete:', failedDeletions);
      }

      // Calculate total reclaimed space from the successfully deleted files
      const deletedFilePaths = successfulDeletions.map(result => result.path);
      const totalReclaimedSpace = scanResults
        .filter(file => deletedFilePaths.includes(file.path))
        .reduce((total, file) => total + file.size, 0);

      setDeletionSummary({
        deletedFiles: successfulDeletions.length,
        reclaimedSpace: totalReclaimedSpace
      });
      
      setTimeout(() => setCurrentStep('complete'), 500);
    } catch (error) {
      console.error('Error deleting files:', error);
      setCurrentStep('results');
    }
  }, [selectedFiles, scanResults]);

  /**
   * Resets the application to initial state
   */
  const handleReset = useCallback(() => {
    setCurrentStep('drop');
    setScanResults(null);
    setSelectedFiles([]);
    setProgress(0);
    setAppName('');
    setDeletionSummary(null);
  }, []);

  /**
   * Handles file selection changes in the results view
   * @param {Array} files - Array of selected file paths
   */
  const handleFileSelection = useCallback((files) => {
    setSelectedFiles(files);
  }, []);

  return (
    <AppContainer>
      <DarkModeToggle />
      <Header>
        <Title>CleanSweep</Title>
        <Subtitle>Thoroughly uninstall macOS applications</Subtitle>
      </Header>
      
      <MainContent>
        <AnimatePresence mode="wait">
          {currentStep === 'drop' && (
            <motion.div
              key="drop"
              initial={{ opacity: 0, y: 20 }}
              animate={{ opacity: 1, y: 0 }}
              exit={{ opacity: 0, y: -20 }}
              style={{ flex: 1 }}
            >
              <DropZone onAppDrop={handleAppDrop} />
            </motion.div>
          )}

          {(currentStep === 'scanning' || currentStep === 'deleting') && (
            <motion.div
              key="progress"
              initial={{ opacity: 0, y: 20 }}
              animate={{ opacity: 1, y: 0 }}
              exit={{ opacity: 0, y: -20 }}
              style={{ flex: 1 }}
            >
              <ProgressBar 
                progress={progress}
                message={currentStep === 'scanning' ? `Scanning ${appName}...` : 'Deleting files...'}
              />
            </motion.div>
          )}

          {currentStep === 'results' && (
            <motion.div
              key="results"
              initial={{ opacity: 0, y: 20 }}
              animate={{ opacity: 1, y: 0 }}
              exit={{ opacity: 0, y: -20 }}
              style={{ flex: 1 }}
            >
              <ScanResults
                appName={appName}
                files={scanResults}
                selectedFiles={selectedFiles}
                onFileSelection={handleFileSelection}
                onDelete={handleDeleteFiles}
                onCancel={handleReset}
              />
            </motion.div>
          )}

          {currentStep === 'complete' && (
            <motion.div
              key="complete"
              initial={{ opacity: 0, y: 20 }}
              animate={{ opacity: 1, y: 0 }}
              exit={{ opacity: 0, y: -20 }}
              style={{ flex: 1 }}
            >
              <CompletionSummary
                appName={appName}
                summary={deletionSummary}
                onReset={handleReset}
              />
            </motion.div>
          )}
        </AnimatePresence>
      </MainContent>
    </AppContainer>
  );
}

export default App;
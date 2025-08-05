import React, { useState, useCallback } from 'react';
import styled from 'styled-components';
import { motion } from 'framer-motion';

const DropContainer = styled.div`
  flex: 1;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 40px;
`;

const DropArea = styled(motion.div).withConfig({
  shouldForwardProp: (prop) => !['isDragOver'].includes(prop),
})`
  width: 100%;
  max-width: 500px;
  height: 300px;
  border: 2px dashed ${props => props.isDragOver ? 'var(--primary)' : 'var(--border)'};
  border-radius: 12px;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  background: ${props => props.isDragOver ? 'var(--accent)' : 'var(--card)'};
  cursor: pointer;
  transition: all 0.2s ease-in-out;
  position: relative;
  overflow: hidden;

  &:hover {
    border-color: var(--primary);
    background: var(--accent);
  }
`;

const DropIcon = styled.div`
  width: 80px;
  height: 80px;
  margin-bottom: 16px;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 3rem;
  color: var(--primary);
  transition: color 0.2s ease;
`;

const DropText = styled.h2`
  margin: 0 0 8px 0;
  font-size: var(--text-xl);
  font-weight: var(--font-weight-medium);
  text-align: center;
  color: var(--card-foreground);
  font-family: 'Open Sans', sans-serif;
  transition: color 0.2s ease;
`;

const DropSubtext = styled.p`
  margin: 0;
  color: var(--muted-foreground);
  text-align: center;
  font-size: var(--text-sm);
  line-height: 1.4;
  transition: color 0.2s ease;
`;

const BrowseButton = styled(motion.button)`
  margin-top: 20px;
  padding: 12px 24px;
  background: var(--primary);
  border: 1px solid var(--border);
  border-radius: 8px;
  color: var(--primary-foreground);
  font-size: var(--text-sm);
  font-weight: var(--font-weight-medium);
  cursor: pointer;
  transition: all 0.2s ease-in-out;

  &:hover {
    opacity: 0.9;
    transform: translateY(-1px);
  }
`;

/**
 * DropZone component for handling app bundle drops and file selection
 * @param {Function} onAppDrop - Callback function when an app is dropped
 */
function DropZone({ onAppDrop }) {
  const [isDragOver, setIsDragOver] = useState(false);

  /**
   * Handles drag over events
   * @param {Event} e - Drag event
   */
  const handleDragOver = useCallback((e) => {
    e.preventDefault();
    setIsDragOver(true);
  }, []);

  /**
   * Handles drag leave events
   * @param {Event} e - Drag event
   */
  const handleDragLeave = useCallback((e) => {
    e.preventDefault();
    setIsDragOver(false);
  }, []);

  /**
   * Handles file drop events
   * @param {Event} e - Drop event
   */
  const handleDrop = useCallback((e) => {
    e.preventDefault();
    setIsDragOver(false);

    const files = Array.from(e.dataTransfer.files);
    const appFile = files.find(file => file.name.endsWith('.app'));

    if (appFile) {
      onAppDrop(appFile.path);
    }
  }, [onAppDrop]);

  /**
   * Handles browse button click to open file dialog
   */
  const handleBrowseClick = useCallback(async () => {
    try {
      const result = await window.electronAPI.showFileDialog();
      if (!result.canceled && result.filePaths.length > 0) {
        onAppDrop(result.filePaths[0]);
      }
    } catch (error) {
      console.error('Error opening file dialog:', error);
    }
  }, [onAppDrop]);

  /**
   * Tests if the app has proper permissions to delete files
   */
  const handleTestPermissions = useCallback(async (e) => {
    e.stopPropagation(); // Prevent triggering the drop area click
    try {
      console.log('Testing permissions...');
      const result = await window.electronAPI.testPermissions();
      if (result.success) {
        alert('✅ Permissions test passed! The app can delete files.');
      } else {
        alert(`❌ Permissions test failed: ${result.error}`);
      }
    } catch (error) {
      console.error('Error testing permissions:', error);
      alert(`❌ Error testing permissions: ${error.message}`);
    }
  }, []);

  return (
    <DropContainer>
      <DropArea
        isDragOver={isDragOver}
        onDragOver={handleDragOver}
        onDragLeave={handleDragLeave}
        onDrop={handleDrop}
        onClick={handleBrowseClick}
        whileHover={{ scale: 1.02 }}
        whileTap={{ scale: 0.98 }}
      >
        <DropIcon>
          {isDragOver ? '📦' : '➕'}
        </DropIcon>
        <DropText>
          {isDragOver ? 'Drop to scan' : 'Select apps or drag to uninstall'}
        </DropText>

        <BrowseButton
          whileHover={{ scale: 1.05 }}
          whileTap={{ scale: 0.95 }}
        >
          Browse Applications
        </BrowseButton>
        
        <BrowseButton
          onClick={handleTestPermissions}
          style={{ 
            marginTop: '10px', 
            background: 'var(--destructive)',
            color: 'var(--destructive-foreground)'
          }}
          whileHover={{ scale: 1.05 }}
          whileTap={{ scale: 0.95 }}
        >
          Test Permissions
        </BrowseButton>
      </DropArea>
    </DropContainer>
  );
}

export default DropZone;
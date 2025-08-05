import React, { useState, useMemo } from 'react';
import styled from 'styled-components';
import { motion } from 'framer-motion';

const ResultsContainer = styled.div`
  flex: 1;
  display: flex;
  flex-direction: column;
  height: 100%;
  max-height: 80vh;
  overflow: hidden;
`;

const ResultsHeader = styled.div`
  background: #ffffff; /* White */
  border-radius: 12px;
  padding: 24px;
  margin-bottom: 20px;
  border: 1px solid #e7e5e4; /* Stone 200 */
`;

const AppName = styled.h2`
  margin: 0 0 8px 0;
  font-size: 3rem; /* 48px */
  font-weight: 600; /* Semibold */
  letter-spacing: -0.025em; /* Tight */
  color: #18181b; /* Zinc 900 */
  font-family: 'Open Sans', sans-serif;
`;

const SummaryStats = styled.div`
  display: flex;
  gap: 32px;
  margin-top: 16px;
`;

const Stat = styled.div`
  text-align: center;
`;

const StatValue = styled.div`
  font-size: 1.5rem; /* 24px */
  font-weight: 600; /* Semibold */
  margin-bottom: 4px;
  color: #18181b; /* Zinc 900 */
  font-family: 'Open Sans', sans-serif;
`;

const StatLabel = styled.div`
  color: #71717a; /* Zinc 500 */
  font-size: 0.875rem; /* 14px */
  font-family: 'Inter', sans-serif;
`;

const FileListContainer = styled.div`
  flex: 1;
  background: #ffffff; /* White */
  border-radius: 12px;
  border: 1px solid #e7e5e4; /* Stone 200 */
  overflow: hidden;
  display: flex;
  flex-direction: column;
  min-height: 0; /* Important for flex child to shrink */
`;

const FileListHeader = styled.div`
  padding: 20px 24px;
  border-bottom: 1px solid #e7e5e4; /* Stone 200 */
  display: flex;
  justify-content: space-between;
  align-items: center;
`;

const SelectAllButton = styled.button`
  background: #3b82f6; /* Blue 500 */
  border: 1px solid #e7e5e4; /* Stone 200 */
  border-radius: 8px;
  color: white;
  padding: 8px 16px;
  cursor: pointer;
  font-size: 0.875rem; /* 14px */
  font-weight: 500;
  transition: all 0.2s ease-in-out; /* Fast animation */

  &:hover {
    background: #2563eb; /* Blue 600 */
  }
`;

const FileListTitle = styled.h3`
  margin: 0;
  font-size: 1.125rem; /* 18px */
  font-weight: 600; /* Semibold */
  color: #18181b; /* Zinc 900 */
  font-family: 'Open Sans', sans-serif;
`;

const FileList = styled.div`
  flex: 1;
  overflow-y: auto;
  max-height: 400px;
  padding: 0 24px 24px 24px;
  
  /* Custom scrollbar styling for better UX */
  &::-webkit-scrollbar {
    width: 8px;
  }
  
  &::-webkit-scrollbar-track {
    background: #f4f4f5; /* Zinc 100 */
    border-radius: 4px;
  }
  
  &::-webkit-scrollbar-thumb {
    background: #d4d4d8; /* Zinc 300 */
    border-radius: 4px;
  }
  
  &::-webkit-scrollbar-thumb:hover {
    background: #a1a1aa; /* Zinc 400 */
  }
`;

const FileGroup = styled.div`
  margin-bottom: 20px;
`;

const FileGroupHeader = styled.div.withConfig({
  shouldForwardProp: (prop) => !['isAppBundle'].includes(prop),
})`
  font-weight: 600;
  margin-bottom: 12px;
  padding: 12px 0;
  border-bottom: 1px solid #e7e5e4; /* Stone 200 */
  display: flex;
  justify-content: space-between;
  align-items: center;
  color: #18181b; /* Zinc 900 */
  font-family: 'Open Sans', sans-serif;
  
  ${props => props.isAppBundle && `
    background: linear-gradient(135deg, rgba(239, 68, 68, 0.1), rgba(220, 38, 38, 0.1)); /* Red gradient */
    border-radius: 8px;
    padding: 16px;
    border: 1px solid rgba(239, 68, 68, 0.2);
    margin-bottom: 16px;
  `}
`;

const FileItem = styled(motion.div)`
  display: flex;
  align-items: center;
  padding: 8px 0;
  border-bottom: 1px solid #f4f4f5; /* Zinc 100 */
  
  &:last-child {
    border-bottom: none;
  }
`;

const FileCheckbox = styled.input`
  margin-right: 12px;
  transform: scale(1.2);
  accent-color: #3b82f6; /* Blue 500 */
`;

const FileInfo = styled.div`
  flex: 1;
  display: flex;
  justify-content: space-between;
  align-items: center;
`;

const FileName = styled.div`
  font-size: 0.875rem; /* 14px */
  color: #18181b; /* Zinc 900 */
  word-break: break-all;
  font-family: 'Inter', sans-serif;
`;

const FileSize = styled.div`
  font-size: 0.75rem; /* 12px */
  color: #71717a; /* Zinc 500 */
  margin-left: 12px;
  white-space: nowrap;
  font-family: 'Inter', sans-serif;
`;

const ActionButtons = styled.div`
  display: flex;
  gap: 15px;
  margin-top: 20px;
`;

const ActionButton = styled(motion.button)`
  flex: 1;
  padding: 16px;
  border: none;
  border-radius: 8px;
  font-size: 1rem; /* 16px */
  font-weight: 500;
  cursor: pointer;
  transition: all 0.2s ease-in-out; /* Fast animation */
  font-family: 'Inter', sans-serif;
`;

const DeleteButton = styled(ActionButton)`
  background: #ef4444; /* Red 500 */
  color: white;

  &:hover {
    background: #dc2626; /* Red 600 */
  }

  &:disabled {
    opacity: 0.5;
    cursor: not-allowed;
    background: #ef4444; /* Red 500 */
  }
`;

const CancelButton = styled(ActionButton)`
  background: #ffffff; /* White */
  color: #18181b; /* Zinc 900 */
  border: 1px solid #e7e5e4; /* Stone 200 */

  &:hover {
    background: #f8fafc; /* Slate 50 */
  }
`;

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

/**
 * ScanResults component for displaying found files and managing selection
 * @param {string} appName - Name of the scanned application
 * @param {Array} files - Array of found files
 * @param {Array} selectedFiles - Array of selected file paths
 * @param {Function} onFileSelection - Callback for file selection changes
 * @param {Function} onDelete - Callback for delete action
 * @param {Function} onCancel - Callback for cancel action
 */
function ScanResults({ appName, files, selectedFiles, onFileSelection, onDelete, onCancel }) {
  const [selectAll, setSelectAll] = useState(true);

  /**
   * Groups files by their type for better organization
   */
  const groupedFiles = useMemo(() => {
    const groups = {};
    files.forEach(file => {
      if (!groups[file.type]) {
        groups[file.type] = [];
      }
      groups[file.type].push(file);
    });
    return groups;
  }, [files]);

  /**
   * Calculates total size of selected files
   */
  const selectedSize = useMemo(() => {
    return files
      .filter(file => selectedFiles.includes(file.path))
      .reduce((total, file) => total + file.size, 0);
  }, [files, selectedFiles]);

  /**
   * Handles individual file selection toggle
   * @param {string} filePath - Path of the file to toggle
   */
  const handleFileToggle = (filePath) => {
    const newSelection = selectedFiles.includes(filePath)
      ? selectedFiles.filter(path => path !== filePath)
      : [...selectedFiles, filePath];
    
    onFileSelection(newSelection);
    setSelectAll(newSelection.length === files.length);
  };

  /**
   * Handles select all toggle
   */
  const handleSelectAllToggle = () => {
    if (selectAll) {
      onFileSelection([]);
    } else {
      onFileSelection(files.map(file => file.path));
    }
    setSelectAll(!selectAll);
  };

  return (
    <ResultsContainer>
      <ResultsHeader>
        <AppName>{appName}</AppName>
        <SummaryStats>
          <Stat>
            <StatValue>{files.length}</StatValue>
            <StatLabel>Files Found</StatLabel>
          </Stat>
          <Stat>
            <StatValue>{selectedFiles.length}</StatValue>
            <StatLabel>Selected</StatLabel>
          </Stat>
          <Stat>
            <StatValue>{formatFileSize(selectedSize)}</StatValue>
            <StatLabel>To Reclaim</StatLabel>
          </Stat>
        </SummaryStats>
      </ResultsHeader>

      <FileListContainer>
        <FileListHeader>
          <FileListTitle>Associated Files</FileListTitle>
          <SelectAllButton onClick={handleSelectAllToggle}>
            {selectAll ? 'Deselect All' : 'Select All'}
          </SelectAllButton>
        </FileListHeader>

        <FileList>
          {Object.entries(groupedFiles).map(([type, typeFiles]) => (
            <FileGroup key={type}>
              <FileGroupHeader isAppBundle={type === 'Application Bundle'}>
                <span>
                  {type === 'Application Bundle' ? '🗑️ ' : ''}{type}
                  {type === 'Application Bundle' ? ' (Main App)' : ''}
                </span>
                <span>{typeFiles.length} {typeFiles.length === 1 ? 'file' : 'files'}</span>
              </FileGroupHeader>
              {typeFiles.map((file, index) => (
                <FileItem
                  key={file.path}
                  initial={{ opacity: 0, x: -20 }}
                  animate={{ opacity: 1, x: 0 }}
                  transition={{ delay: index * 0.05 }}
                >
                  <FileCheckbox
                    type="checkbox"
                    checked={selectedFiles.includes(file.path)}
                    onChange={() => handleFileToggle(file.path)}
                  />
                  <FileInfo>
                    <FileName>{file.path.split('/').pop()}</FileName>
                    <FileSize>{formatFileSize(file.size)}</FileSize>
                  </FileInfo>
                </FileItem>
              ))}
            </FileGroup>
          ))}
        </FileList>
      </FileListContainer>

      <ActionButtons>
        <CancelButton
          onClick={onCancel}
          whileHover={{ scale: 1.02 }}
          whileTap={{ scale: 0.98 }}
        >
          Cancel
        </CancelButton>
        <DeleteButton
          onClick={onDelete}
          disabled={selectedFiles.length === 0}
          whileHover={{ scale: selectedFiles.length > 0 ? 1.02 : 1 }}
          whileTap={{ scale: selectedFiles.length > 0 ? 0.98 : 1 }}
        >
          Delete Selected ({selectedFiles.length})
        </DeleteButton>
      </ActionButtons>
    </ResultsContainer>
  );
}

export default ScanResults;
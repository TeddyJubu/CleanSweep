import React from 'react';
import styled from 'styled-components';
import { motion } from 'framer-motion';

const SummaryContainer = styled.div`
  flex: 1;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 40px;
`;

const SummaryCard = styled(motion.div)`
  background: #ffffff; /* White */
  border-radius: 12px;
  padding: 48px;
  text-align: center;
  border: 1px solid #e7e5e4; /* Stone 200 */
  max-width: 500px;
  width: 100%;
`;

const SuccessIcon = styled(motion.div)`
  font-size: 4rem;
  margin-bottom: 24px;
`;

const SummaryTitle = styled.h2`
  margin: 0 0 16px 0;
  font-size: 3rem; /* 48px */
  font-weight: 600; /* Semibold */
  letter-spacing: -0.025em; /* Tight */
  color: #18181b; /* Zinc 900 */
  font-family: 'Open Sans', sans-serif;
`;

const AppNameText = styled.div`
  font-size: 1.125rem; /* 18px */
  color: #71717a; /* Zinc 500 */
  margin-bottom: 32px;
  font-family: 'Inter', sans-serif;
`;

const StatsContainer = styled.div`
  display: flex;
  justify-content: space-around;
  margin: 32px 0;
  padding: 24px 0;
  border-top: 1px solid #e7e5e4; /* Stone 200 */
  border-bottom: 1px solid #e7e5e4; /* Stone 200 */
`;

const StatItem = styled.div`
  text-align: center;
`;

const StatValue = styled.div`
  font-size: 2rem; /* 32px */
  font-weight: 600; /* Semibold */
  margin-bottom: 8px;
  color: #3b82f6; /* Blue 500 */
  font-family: 'Open Sans', sans-serif;
`;

const StatLabel = styled.div`
  color: #71717a; /* Zinc 500 */
  font-size: 0.875rem; /* 14px */
  font-family: 'Inter', sans-serif;
`;

const ActionButton = styled(motion.button)`
  background: #3b82f6; /* Blue 500 */
  border: none;
  border-radius: 8px;
  color: white;
  padding: 16px 32px;
  font-size: 1rem; /* 16px */
  font-weight: 500;
  cursor: pointer;
  margin-top: 24px;
  transition: all 0.2s ease-in-out; /* Fast animation */
  font-family: 'Inter', sans-serif;

  &:hover {
    background: #2563eb; /* Blue 600 */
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
 * CompletionSummary component for showing uninstall completion results
 * @param {string} appName - Name of the uninstalled application
 * @param {Object} summary - Summary object containing deletion statistics
 * @param {Function} onReset - Callback to reset the application
 */
function CompletionSummary({ appName, summary, onReset }) {
  return (
    <SummaryContainer>
      <SummaryCard
        initial={{ opacity: 0, scale: 0.8 }}
        animate={{ opacity: 1, scale: 1 }}
        transition={{ duration: 0.5, ease: "easeOut" }}
      >
        <SuccessIcon
          initial={{ scale: 0 }}
          animate={{ scale: 1 }}
          transition={{ delay: 0.2, duration: 0.5, type: "spring" }}
        >
          ✅
        </SuccessIcon>
        
        <SummaryTitle>Uninstall Complete!</SummaryTitle>
        <AppNameText>{appName} has been successfully removed</AppNameText>
        
        <StatsContainer>
          <StatItem>
            <StatValue>{summary.deletedFiles}</StatValue>
            <StatLabel>Files Deleted</StatLabel>
          </StatItem>
          <StatItem>
            <StatValue>{formatFileSize(summary.reclaimedSpace)}</StatValue>
            <StatLabel>Space Reclaimed</StatLabel>
          </StatItem>
        </StatsContainer>
        
        <ActionButton
          onClick={onReset}
          whileHover={{ scale: 1.05 }}
          whileTap={{ scale: 0.95 }}
        >
          Uninstall Another App
        </ActionButton>
      </SummaryCard>
    </SummaryContainer>
  );
}

export default CompletionSummary;
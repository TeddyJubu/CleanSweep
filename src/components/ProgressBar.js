import React from 'react';
import styled, { keyframes } from 'styled-components';
import { motion } from 'framer-motion';

const ProgressContainer = styled.div`
  flex: 1;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  padding: 40px;
`;

const ProgressCard = styled(motion.div)`
  background: #ffffff; /* White */
  border-radius: 12px;
  padding: 40px;
  text-align: center;
  border: 1px solid #e7e5e4; /* Stone 200 */
  min-width: 400px;
`;

const ProgressMessage = styled.h2`
  margin: 0 0 32px 0;
  font-size: 1.25rem; /* 20px */
  font-weight: 600; /* Semibold */
  color: #18181b; /* Zinc 900 */
  font-family: 'Open Sans', sans-serif;
`;

const ProgressBarContainer = styled.div`
  width: 100%;
  height: 8px;
  background: #f4f4f5; /* Zinc 100 */
  border-radius: 4px;
  overflow: hidden;
  margin-bottom: 20px;
`;

const ProgressBarFill = styled(motion.div)`
  height: 100%;
  background: #3b82f6; /* Blue 500 */
  border-radius: 4px;
`;

const ProgressText = styled.div`
  font-size: 1rem; /* 16px */
  color: #71717a; /* Zinc 500 */
  margin-bottom: 24px;
  font-family: 'Inter', sans-serif;
`;

const spin = keyframes`
  0% { transform: rotate(0deg); }
  100% { transform: rotate(360deg); }
`;

const Spinner = styled.div`
  width: 40px;
  height: 40px;
  border: 3px solid #e7e5e4; /* Stone 200 */
  border-top: 3px solid #3b82f6; /* Blue 500 */
  border-radius: 50%;
  animation: ${spin} 1s linear infinite;
  margin: 0 auto;
`;

/**
 * ProgressBar component for showing scanning and deletion progress
 * @param {number} progress - Progress percentage (0-100)
 * @param {string} message - Message to display above progress bar
 */
function ProgressBar({ progress, message }) {
  return (
    <ProgressContainer>
      <ProgressCard
        initial={{ opacity: 0, scale: 0.9 }}
        animate={{ opacity: 1, scale: 1 }}
        transition={{ duration: 0.3 }}
      >
        <ProgressMessage>{message}</ProgressMessage>
        
        <ProgressBarContainer>
          <ProgressBarFill
            initial={{ width: 0 }}
            animate={{ width: `${progress}%` }}
            transition={{ duration: 0.3, ease: "easeOut" }}
          />
        </ProgressBarContainer>
        
        <ProgressText>{progress}% complete</ProgressText>
        
        <Spinner />
      </ProgressCard>
    </ProgressContainer>
  );
}

export default ProgressBar;
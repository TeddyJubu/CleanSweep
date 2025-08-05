import React, { useState, useEffect } from 'react';
import styled from 'styled-components';

const ToggleButton = styled.button`
  position: fixed;
  top: 1rem;
  right: 1rem;
  z-index: 1000;
  background-color: var(--background);
  border: 1px solid var(--border);
  border-radius: 50%;
  padding: 0.75rem;
  width: 44px;
  height: 44px;
  cursor: pointer;
  transition: all 0.2s ease;
  display: flex;
  align-items: center;
  justify-content: center;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);

  &:hover {
    background-color: var(--accent);
    transform: scale(1.05);
  }

  &:focus {
    outline: 2px solid var(--ring);
    outline-offset: 2px;
  }
`;

const IconSvg = styled.svg`
  width: 20px;
  height: 20px;
  fill: var(--foreground);
  transition: fill 0.2s ease;
`;

/**
 * Dark mode toggle component that switches between light and dark themes
 * Uses CSS custom properties defined in the global styles
 */
const DarkModeToggle = () => {
  const [isDark, setIsDark] = useState(false);

  /**
   * Initialize dark mode state from localStorage or system preference
   */
  useEffect(() => {
    const savedTheme = localStorage.getItem('theme');
    const prefersDark = window.matchMedia('(prefers-color-scheme: dark)').matches;
    
    if (savedTheme === 'dark' || (!savedTheme && prefersDark)) {
      setIsDark(true);
      document.documentElement.classList.add('dark');
    }
  }, []);

  /**
   * Toggle dark mode and save preference to localStorage
   */
  const toggleDarkMode = () => {
    const newIsDark = !isDark;
    setIsDark(newIsDark);
    
    if (newIsDark) {
      document.documentElement.classList.add('dark');
      localStorage.setItem('theme', 'dark');
    } else {
      document.documentElement.classList.remove('dark');
      localStorage.setItem('theme', 'light');
    }
  };

  return (
    <ToggleButton onClick={toggleDarkMode} title={`Switch to ${isDark ? 'light' : 'dark'} mode`}>
      {isDark ? (
        // Sun icon for light mode
        <IconSvg viewBox="0 0 24 24">
          <circle cx="12" cy="12" r="5"/>
          <path d="M12 1v2M12 21v2M4.22 4.22l1.42 1.42M18.36 18.36l1.42 1.42M1 12h2M21 12h2M4.22 19.78l1.42-1.42M18.36 5.64l1.42-1.42"/>
        </IconSvg>
      ) : (
        // Moon icon for dark mode
        <IconSvg viewBox="0 0 24 24">
          <path d="M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z"/>
        </IconSvg>
      )}
    </ToggleButton>
  );
};

export default DarkModeToggle;
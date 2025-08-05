# CleanSweep

CleanSweep is a macOS application designed to help you thoroughly uninstall applications, while also showing useful statistics such as file count and reclaimable space.

## Features

- **File Scanning**: Scan applications to locate all related files for complete removal.
- **Selective Deletion**: Choose which files to delete, giving you full control.
- **Progress Indicators**: Intuitive progress bars and loading indicators during file scanning and deletion.
- **Design System**: Consistent and modular design using SwiftUI components.

## Requirements

- macOS 11.0+
- Xcode 12.5+

## Getting Started

### Installation

1. Clone the repository:
   ```sh
   git clone https://github.com/YourUsername/CleanSweep.git
   cd CleanSweep
   ```

2. Open CleanSweep.xcodeproj in Xcode.

3. Build and Run the project using Xcode.

### Usage

1. Drop an application onto the main interface to begin scanning.
2. Review the list of files found.
3. Select the files you wish to remove and click 'Delete Selected'.
4. Use the progress indicators to track the deletion process.

## Getting Started

### Prerequisites

- Node.js 20.18.3 or higher
- npm or pnpm

### Installation

1. Clone the repository:
   ```bash
   git clone <repository-url>
   cd CleanMe
   ```

2. Install dependencies:
   ```bash
   npm install
   ```

3. Start the development server:
   ```bash
   npm run electron-dev
   ```

### Available Scripts

- `npm start` - Runs the React app in development mode
- `npm run electron` - Runs the Electron app (requires built React app)
- `npm run electron-dev` - Runs both React and Electron in development mode
- `npm run build` - Builds the React app for production
- `npm run electron-pack` - Builds the complete Electron app for distribution

## How It Works

### File Scanning

CleanSweep scans common macOS locations for application-related files:

- `~/Library/Preferences/` - Application preferences
- `~/Library/Application Support/` - Application data
- `~/Library/Caches/` - Cache files
- `~/Library/Logs/` - Log files
- `~/Library/Saved Application State/` - Saved application states
- `~/Library/LaunchAgents/` - User launch agents
- `/Library/LaunchDaemons/` - System launch daemons
- `~/Library/Cookies/` - Application cookies
- `~/Library/WebKit/` - WebKit data

### Security

- Uses Electron's context isolation for security
- No direct Node.js access from renderer process
- Secure IPC communication between main and renderer processes

## Project Structure

```
CleanMe/
├── public/
│   ├── electron.js          # Main Electron process
│   ├── preload.js          # Preload script for secure IPC
│   └── index.html          # HTML template
├── src/
│   ├── components/
│   │   ├── DropZone.js     # Drag & drop interface
│   │   ├── ProgressBar.js  # Progress indication
│   │   ├── ScanResults.js  # File listing and selection
│   │   └── CompletionSummary.js # Success summary
│   ├── App.js              # Main React component
│   └── index.js            # React entry point
├── package.json            # Dependencies and scripts
└── README.md              # This file
```

## Development Notes

- The app uses Electron's `contextIsolation` for security
- File operations are handled in the main process
- UI state is managed with React hooks
- Animations are powered by Framer Motion
- Responsive design works on various screen sizes

## Building for Production

To create a distributable version:

```bash
npm run electron-pack
```

This will create a `dist/` folder with the packaged application.

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## License

This project is licensed under the MIT License.

## Acknowledgments

- Built with Create React App
- Uses Electron for cross-platform desktop functionality
- Styled with styled-components
- Animated with Framer Motion
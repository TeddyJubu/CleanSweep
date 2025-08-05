#!/bin/bash

# CleanSweep App Builder
set -e

echo "🧹 Building CleanSweep App..."

# Clean previous builds
rm -rf .build/release 2>/dev/null || true
rm -rf CleanSweep.app 2>/dev/null || true

# Build in release mode
echo "⚡ Building in release mode..."
swift build -c release

# Create app bundle structure
echo "📦 Creating app bundle..."
mkdir -p CleanSweep.app/Contents/MacOS
mkdir -p CleanSweep.app/Contents/Resources

# Copy the executable
cp .build/release/CleanSweepApp CleanSweep.app/Contents/MacOS/

# Copy Info.plist
cp Resources/Info.plist CleanSweep.app/Contents/

# Make executable
chmod +x CleanSweep.app/Contents/MacOS/CleanSweepApp

echo "✅ CleanSweep.app created successfully!"
echo "📍 Location: $(pwd)/CleanSweep.app"
echo ""
echo "🚀 To run: open CleanSweep.app"
echo "📦 To distribute: compress CleanSweep.app into a ZIP file"

#!/bin/bash
set -euo pipefail

PROJECT_DIR="$(dirname "$(realpath "$0")")"
BUILD_DIR="$PROJECT_DIR/dist"
APP_BUNDLE="$BUILD_DIR/DontSleep.app"
CONTENTS="$APP_BUNDLE/Contents"
MACOS_DIR="$CONTENTS/MacOS"
SOURCES="$PROJECT_DIR/DontSleep/Sources"

echo "🔨 Building DontSleep..."

# Clean previous build
rm -rf "$APP_BUNDLE"

# Create app bundle structure
mkdir -p "$MACOS_DIR"

# Compile Swift sources into a single executable
swiftc \
    -O \
    -target arm64-apple-macos13.0 \
    -framework Cocoa \
    -framework IOKit \
    -framework ServiceManagement \
    -o "$MACOS_DIR/DontSleep" \
    "$SOURCES/SleepManager.swift" \
    "$SOURCES/LaunchAtLoginManager.swift" \
    "$SOURCES/AppDelegate.swift" \
    "$SOURCES/main.swift"

# Copy Info.plist and icon
cp "$PROJECT_DIR/DontSleep/Resources/Info.plist" "$CONTENTS/Info.plist"
mkdir -p "$CONTENTS/Resources"
cp "$PROJECT_DIR/DontSleep/Resources/AppIcon.icns" "$CONTENTS/Resources/AppIcon.icns"

echo "✅ Built successfully: $APP_BUNDLE"
echo ""
echo "To run:  open $APP_BUNDLE"
echo "To install: cp -r $APP_BUNDLE /Applications/"

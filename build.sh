#!/bin/bash
set -e

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
APP_BUNDLE="$PROJECT_DIR/build/ClaudeUsage.app"
CONTENTS="$APP_BUNDLE/Contents"
MACOS="$CONTENTS/MacOS"

# Clean
rm -rf "$PROJECT_DIR/build"
mkdir -p "$MACOS"

# Copy Info.plist
cp "$PROJECT_DIR/ClaudeUsage/Info.plist" "$CONTENTS/Info.plist"

# Compile
swiftc \
  -target arm64-apple-macosx15.0 \
  -swift-version 5 \
  -sdk $(xcrun --show-sdk-path) \
  -framework SwiftUI \
  -framework AppKit \
  -framework Charts \
  -o "$MACOS/ClaudeUsage" \
  "$PROJECT_DIR"/ClaudeUsage/Models/*.swift \
  "$PROJECT_DIR"/ClaudeUsage/Utilities/*.swift \
  "$PROJECT_DIR"/ClaudeUsage/Services/*.swift \
  "$PROJECT_DIR"/ClaudeUsage/ViewModels/*.swift \
  "$PROJECT_DIR"/ClaudeUsage/Views/Components/*.swift \
  "$PROJECT_DIR"/ClaudeUsage/Views/*.swift \
  "$PROJECT_DIR"/ClaudeUsage/ClaudeUsageApp.swift

echo "Built: $APP_BUNDLE"
echo "Run with: open $APP_BUNDLE"

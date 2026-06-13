#!/bin/bash

APP_NAME="MouseFixer"
APP_BUNDLE="${APP_NAME}.app"
MACOS_DIR="${APP_BUNDLE}/Contents/MacOS"
INFO_PLIST="${APP_BUNDLE}/Contents/Info.plist"

echo "Building ${APP_NAME}..."

# Create app bundle directories
mkdir -p "${MACOS_DIR}"

# Compile Swift file
swiftc MouseFixer.swift -o "${MACOS_DIR}/${APP_NAME}"

if [ $? -ne 0 ]; then
    echo "Compilation failed!"
    exit 1
fi

# Create Info.plist
cat <<EOF > "${INFO_PLIST}"
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>${APP_NAME}</string>
    <key>CFBundleIdentifier</key>
    <string>com.antigravity.${APP_NAME}</string>
    <key>CFBundleName</key>
    <string>${APP_NAME}</string>
    <key>CFBundleVersion</key>
    <string>1.0</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>LSUIElement</key>
    <true/>
</dict>
</plist>
EOF

echo "Done! Generated ${APP_BUNDLE}"
echo "To test it, run: open ${APP_BUNDLE}"

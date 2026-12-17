#!/bin/sh
# Usage: ./build.sh            build build/Loopwall.app
#        ./build.sh install    build, then copy it to /Applications
#        ./build.sh zip        build, then make build/Loopwall.zip for a release
set -e
cd "$(dirname "$0")"
VERSION=1.0.0
APP=build/Loopwall.app

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
swiftc -O -swift-version 5 -target arm64-apple-macos14 Sources/*.swift -o build/Loopwall-arm64
swiftc -O -swift-version 5 -target x86_64-apple-macos14 Sources/*.swift -o build/Loopwall-x86_64
lipo -create build/Loopwall-arm64 build/Loopwall-x86_64 -output "$APP/Contents/MacOS/Loopwall"
rm build/Loopwall-arm64 build/Loopwall-x86_64
cp Assets/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"
cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>Loopwall</string>
<key>CFBundleIdentifier</key><string>io.github.alexlazarian.loopwall</string>
<key>CFBundleName</key><string>Loopwall</string>
<key>CFBundleDisplayName</key><string>Loopwall</string>
<key>CFBundleIconFile</key><string>AppIcon</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>$VERSION</string>
<key>CFBundleVersion</key><string>$VERSION</string>
<key>LSMinimumSystemVersion</key><string>14.0</string>
<key>LSUIElement</key><true/>
</dict></plist>
PLIST
codesign --force -s - "$APP"

case "$1" in
  install)
    rm -rf /Applications/Loopwall.app
    cp -R "$APP" /Applications/
    echo "Installed /Applications/Loopwall.app" ;;
  zip)
    rm -f build/Loopwall.zip
    ditto -c -k --keepParent "$APP" build/Loopwall.zip
    echo "Made build/Loopwall.zip" ;;
esac

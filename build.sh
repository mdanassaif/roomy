#!/bin/bash
# Builds Roomy.app and installs it to /Applications
set -e
cd "$(dirname "$0")"
swift build -c release
APP=build/Roomy.app
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp .build/release/Roomy "$APP/Contents/MacOS/Roomy"
cp Info.plist "$APP/Contents/Info.plist"
if [ ! -f build/AppIcon.icns ] || [ makeicon.swift -nt build/AppIcon.icns ]; then
  swift makeicon.swift build/AppIcon.iconset
  iconutil -c icns build/AppIcon.iconset -o build/AppIcon.icns
fi
cp build/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"
# Sign with a real identity so macOS remembers Roomy's permissions across rebuilds.
# An ad-hoc signature changes with every build, and macOS then asks for everything again.
IDENTITY=$(security find-identity -v -p codesigning | grep -m1 -oE '"(Developer ID Application|Apple Development)[^"]*"' | tr -d '"')
codesign --force --deep --sign "${IDENTITY:--}" "$APP"
rm -rf /Applications/Roomy.app
ditto "$APP" /Applications/Roomy.app
# Keep only one Roomy on the Mac. A second copy with the same bundle id shows up twice in Spotlight
# and can leave Full Disk Access attached to the wrong one.
LSREGISTER=/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister
"$LSREGISTER" -u "$PWD/build/Roomy.app" 2>/dev/null || true
rm -rf build/Roomy.app
"$LSREGISTER" -f /Applications/Roomy.app
echo "Installed /Applications/Roomy.app"

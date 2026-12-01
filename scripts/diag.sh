#!/bin/bash
set -x
ls /Applications | grep -i xcode || true
xcodebuild -version || true
swift --version || true
SDK=$(xcrun --sdk iphoneos --show-sdk-path); echo "SDK=$SDK"
find "$SDK" -name '*.swiftinterface' 2>/dev/null | grep -E 'DeveloperToolsSupport|Observation|Synchronization' | head -20
find "$SDK" -name '*.tbd' 2>/dev/null | grep -E 'DeveloperToolsSupport|Observation|Synchronization' | head -20
ls "$SDK/usr/lib/swift" | head -80
which swift-demangle swift-demangle || true
xcrun --find swift-demangle || true

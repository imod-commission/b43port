#!/bin/bash
for X in Xcode_16.4 Xcode_26.3; do
  echo "=============== $X"
  export DEVELOPER_DIR=/Applications/$X.app/Contents/Developer
  swift --version 2>&1 | head -1
  SDK=$(xcrun --sdk iphoneos --show-sdk-path); echo "SDK=$SDK"
  echo "--- swift overlay dirs of interest"
  ls "$SDK/usr/lib/swift" | grep -E 'Observation|Synchronization|DeveloperTools|SwiftUI|Symbols|Vision|CryptoKit' || true
  echo "--- find by name"
  find "$SDK" \( -iname '*Observation*' -o -iname '*Synchronization*' -o -iname '*DeveloperToolsSupport*' \) -maxdepth 6 2>/dev/null | head -30
  echo "--- swiftinterface count"; find "$SDK" -name '*.swiftinterface' | wc -l
  find "$SDK" -name '*.swiftinterface' | grep -E 'Observation|Synchronization|DeveloperTools|SwiftUI.swiftmodule' | head
  echo "--- demangle"; xcrun --find swift-demangle || true
done
echo "=============== open source swift"
cd /tmp
git clone -q --depth 1 --branch swift-6.1.2-RELEASE --filter=blob:none --sparse https://github.com/swiftlang/swift.git swift-src
cd swift-src
git sparse-checkout set stdlib/public/Observation stdlib/public/Synchronization
find stdlib/public/Observation stdlib/public/Synchronization -type f | head -80
wc -l $(find stdlib/public/Observation stdlib/public/Synchronization -name '*.swift') | tail -1

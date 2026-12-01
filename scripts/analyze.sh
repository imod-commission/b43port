#!/bin/bash
set -u
export DEVELOPER_DIR=/Applications/Xcode_26.3.app/Contents/Developer
SDK=$(xcrun --sdk iphoneos --show-sdk-path); echo "SDK=$SDK"
mkdir -p out
# 1) demangle the missing symbols: "<mangled>\t<demangled>"
sed 's/^/_/' data/missing.txt | xcrun swift-demangle --compact > out/dem_plain.txt
paste data/missing.txt out/dem_plain.txt > out/demangled.tsv
wc -l out/demangled.tsv
# 2) synthesize module interfaces
command -v swift-synthesize-interface || xcrun --find swift-synthesize-interface || true
for M in SwiftUI UIKit; do
  xcrun swift-synthesize-interface -module-name $M -target arm64-apple-ios26.2 -sdk "$SDK" -o out/$M.swiftinterface 2>out/$M.err \
   || xcrun swift-synthesize-interface -module-name $M -target arm64-apple-ios26.2 -sdk "$SDK" > out/$M.swiftinterface 2>>out/$M.err
  wc -l out/$M.swiftinterface; head -5 out/$M.err
done
# 3) quick excerpt for LazyState
grep -n -A40 'struct LazyState' out/SwiftUI.swiftinterface | head -80
#!/bin/bash
set -eux
export DEVELOPER_DIR=/Applications/Xcode_16.4.app/Contents/Developer
SDK=$(xcrun --sdk iphoneos --show-sdk-path)
mkdir -p out
xcrun swiftc -target arm64-apple-ios16.0 -sdk "$SDK" -emit-library -module-name UIKit \
  -parse-as-library -enable-library-evolution -O \
  -Xlinker -install_name -Xlinker @rpath/libB43UIKitTraits.dylib \
  uikittraits/Traits.swift -o out/libB43UIKitTraits.dylib
brew install ldid >/dev/null 2>&1 || true
ldid -S out/libB43UIKitTraits.dylib
nm -gU out/libB43UIKitTraits.dylib > out/exports.txt
wc -l out/exports.txt
otool -L out/libB43UIKitTraits.dylib
for s in '$s5UIKit17UITraitDefinitionMp' \
  '$s5UIKit19UITraitDisplayScaleVAA0B10DefinitionAAWP' '$s5UIKit19UITraitDisplayScaleVMa' \
  '$s5UIKit24UITraitVerticalSizeClassVAA0B10DefinitionAAWP' '$s5UIKit24UITraitVerticalSizeClassVMa' \
  '$s5UIKit25UITraitUserInterfaceStyleVAA0B10DefinitionAAWP' '$s5UIKit25UITraitUserInterfaceStyleVMa' \
  '$s5UIKit26UITraitHorizontalSizeClassVAA0B10DefinitionAAWP' '$s5UIKit26UITraitHorizontalSizeClassVMa'; do
  if grep -qF " _$s" out/exports.txt; then echo "OK   $s"; else echo "MISS $s"; fi
done
#!/bin/bash
set -eux
export DEVELOPER_DIR=/Applications/Xcode_16.4.app/Contents/Developer
SDK=$(xcrun --sdk iphoneos --show-sdk-path)
mkdir -p out
xcrun swiftc -target arm64-apple-ios16.0 -sdk "$SDK" -emit-library -module-name DeveloperToolsSupport \
  -parse-as-library -enable-library-evolution -O \
  -Xlinker -install_name -Xlinker @rpath/libB43DeveloperToolsSupport.dylib \
  dts/Resources.swift -o out/libB43DeveloperToolsSupport.dylib
nm -gU out/libB43DeveloperToolsSupport.dylib > out/exports.txt
wc -l out/exports.txt
otool -L out/libB43DeveloperToolsSupport.dylib
for s in '$s21DeveloperToolsSupport13ColorResourceV4name6bundleACSS_So8NSBundleCtcfC' '$s21DeveloperToolsSupport13ColorResourceVMa' \
  '$s21DeveloperToolsSupport13ImageResourceV2eeoiySbAC_ACtFZ' '$s21DeveloperToolsSupport13ImageResourceV4name6bundleACSS_So8NSBundleCtcfC' \
  '$s21DeveloperToolsSupport13ImageResourceVMa' '$s21DeveloperToolsSupport13ImageResourceVMn' '$s21DeveloperToolsSupport13ImageResourceVSHAAMc'; do
  if grep -qF " _$s" out/exports.txt; then echo "OK   $s"; else echo "MISS $s"; fi
done
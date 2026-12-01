#!/bin/bash
set -eux
export DEVELOPER_DIR=/Applications/Xcode_16.4.app/Contents/Developer
SDK=$(xcrun --sdk iphoneos --show-sdk-path)
mkdir -p out
xcrun --sdk iphoneos clang -target arm64-apple-ios16.0 -c dts/stubs.s -o out/dts_stubs.o
xcrun swiftc -target arm64-apple-ios16.0 -sdk "$SDK" -emit-library -module-name DeveloperToolsSupport \
  -parse-as-library -enable-library-evolution -O \
  -Xlinker -install_name -Xlinker @rpath/libB43DeveloperToolsSupport.dylib \
  dts/Resources.swift out/dts_stubs.o -o out/libB43DeveloperToolsSupport.dylib
brew install ldid >/dev/null 2>&1 || true
ldid -S out/libB43DeveloperToolsSupport.dylib
nm -gU out/libB43DeveloperToolsSupport.dylib > out/exports.txt
wc -l out/exports.txt
for s in '$s21DeveloperToolsSupport13ColorResourceV4name6bundleACSS_So8NSBundleCtcfC' '$s21DeveloperToolsSupport13ColorResourceVMa' \
  '$s21DeveloperToolsSupport13ImageResourceV2eeoiySbAC_ACtFZ' '$s21DeveloperToolsSupport13ImageResourceV4name6bundleACSS_So8NSBundleCtcfC' \
  '$s21DeveloperToolsSupport13ImageResourceVMa' '$s21DeveloperToolsSupport13ImageResourceVMn' '$s21DeveloperToolsSupport13ImageResourceVSHAAMc' \
  '$sSo7UIColorC5UIKitE8resourceAB21DeveloperToolsSupport13ColorResourceV_tcfC' '$sSo7UIImageC5UIKitE8resourceAB21DeveloperToolsSupport13ImageResourceV_tcfC'; do
  if grep -qF " _$s" out/exports.txt; then echo "OK   $s"; else echo "MISS $s"; fi
done
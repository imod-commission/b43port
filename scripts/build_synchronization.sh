#!/bin/bash
set -eux
export DEVELOPER_DIR=/Applications/Xcode_16.4.app/Contents/Developer
SDK=$(xcrun --sdk iphoneos --show-sdk-path)
rm -rf /tmp/swift-src out && mkdir -p out/gen
git clone -q --depth 1 --branch swift-6.1.2-RELEASE --filter=blob:none --sparse https://github.com/swiftlang/swift.git /tmp/swift-src
(cd /tmp/swift-src && git sparse-checkout set stdlib/public/Synchronization utils)
S=/tmp/swift-src/stdlib/public/Synchronization
ls /tmp/swift-src/utils | grep -i gyb || true
for f in AtomicIntegers AtomicStorage; do
  python3 /tmp/swift-src/utils/gyb --line-directive '' -o out/gen/$f.swift $S/Atomics/$f.swift.gyb
done
AVAIL=()
for v in 5.9 5.10 6.0 6.1 6.2; do
  AVAIL+=(-Xfrontend -define-availability -Xfrontend "SwiftStdlib $v:macOS 10.15, iOS 13.0, watchOS 6.0, tvOS 13.0, visionOS 1.0")
done
xcrun swiftc -target arm64-apple-ios16.0 -sdk "$SDK" -emit-library -module-name Synchronization \
  -parse-as-library -enable-library-evolution -O \
  -Xfrontend -disable-implicit-string-processing-module-import \
  -enable-builtin-module \
  -enable-experimental-feature RawLayout -enable-experimental-feature StaticExclusiveOnly -enable-experimental-feature Extern -enable-experimental-feature AllowUnsafeAttribute \
  "${AVAIL[@]}" \
  -Xlinker -install_name -Xlinker @rpath/libswiftSynchronization.dylib \
  $S/Atomics/Atomic.swift $S/Atomics/AtomicBool.swift $S/Atomics/AtomicFloats.swift $S/Atomics/AtomicLazyReference.swift \
  $S/Atomics/AtomicMemoryOrderings.swift $S/Atomics/AtomicOptional.swift $S/Atomics/AtomicPointers.swift \
  $S/Atomics/AtomicRepresentable.swift $S/Atomics/WordPair.swift $S/Cell.swift \
  $S/Mutex/DarwinImpl.swift $S/Mutex/Mutex.swift \
  out/gen/AtomicIntegers.swift out/gen/AtomicStorage.swift \
  -o out/libswiftSynchronization.dylib

nm -gU out/libswiftSynchronization.dylib > out/exports.txt
wc -l out/exports.txt
otool -L out/libswiftSynchronization.dylib
for s in '$s15Synchronization5_CellVMn' '$s15Synchronization5MutexVMa' '$s15Synchronization5MutexVMn'; do
  if grep -qF " _$s" out/exports.txt; then echo "OK   $s"; else echo "MISS $s"; fi
done
grep -E 'Mutex|_Cell' out/exports.txt | head -20
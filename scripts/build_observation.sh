#!/bin/bash
set -eux
export DEVELOPER_DIR=/Applications/Xcode_16.4.app/Contents/Developer
SDK=$(xcrun --sdk iphoneos --show-sdk-path)
rm -rf /tmp/swift-src out && mkdir -p out
git clone -q --depth 1 --branch swift-6.1.2-RELEASE --filter=blob:none --sparse https://github.com/swiftlang/swift.git /tmp/swift-src
(cd /tmp/swift-src && git sparse-checkout set stdlib/public/Observation)
SRC=/tmp/swift-src/stdlib/public/Observation/Sources/Observation

cat > out/obs_support.c <<'EOF'
#include <os/lock.h>
#include <pthread.h>
#include <stddef.h>
#include <new>
EOF
# plain C implementation (the upstream C++ uses internal runtime headers)
cat > out/obs_support.c <<'EOF'
#include <os/lock.h>
#include <pthread.h>
#include <stddef.h>
__attribute__((visibility("hidden"))) size_t _swift_observation_lock_size(void) { return sizeof(os_unfair_lock); }
__attribute__((visibility("hidden"))) void _swift_observation_lock_init(os_unfair_lock *l) { *l = OS_UNFAIR_LOCK_INIT; }
__attribute__((visibility("hidden"))) void _swift_observation_lock_lock(os_unfair_lock *l) { os_unfair_lock_lock(l); }
__attribute__((visibility("hidden"))) void _swift_observation_lock_unlock(os_unfair_lock *l) { os_unfair_lock_unlock(l); }
static pthread_key_t key; static pthread_once_t once = PTHREAD_ONCE_INIT;
static void mk(void) { pthread_key_create(&key, 0); }
__attribute__((visibility("hidden"))) void *_swift_observation_tls_get(void) { pthread_once(&once, mk); return pthread_getspecific(key); }
__attribute__((visibility("hidden"))) void _swift_observation_tls_set(void *v) { pthread_once(&once, mk); pthread_setspecific(key, v); }
EOF
xcrun --sdk iphoneos clang -target arm64-apple-ios16.0 -isysroot "$SDK" -c -O2 out/obs_support.c -o out/obs_support.o

xcrun swiftc -target arm64-apple-ios16.0 -sdk "$SDK" -emit-library -module-name Observation \
  -parse-as-library -enable-library-evolution -O \
  -Xfrontend -disable-implicit-string-processing-module-import \
  -enable-experimental-feature Macros -enable-experimental-feature ExtensionMacros \
  -Xfrontend -define-availability -Xfrontend "SwiftStdlib 5.9:macOS 10.15, iOS 13.0, watchOS 6.0, tvOS 13.0, visionOS 1.0" \
  -Xfrontend -define-availability -Xfrontend "SwiftStdlib 6.0:macOS 10.15, iOS 13.0, watchOS 6.0, tvOS 13.0, visionOS 1.0" \
  -Xfrontend -define-availability -Xfrontend "SwiftStdlib 6.1:macOS 10.15, iOS 13.0, watchOS 6.0, tvOS 13.0, visionOS 1.0" \
  -Xfrontend -define-availability -Xfrontend "SwiftStdlib 6.2:macOS 10.15, iOS 13.0, watchOS 6.0, tvOS 13.0, visionOS 1.0" \
  -Xlinker -install_name -Xlinker @rpath/libswiftObservation.dylib \
  "$SRC/Locking.swift" "$SRC/Observable.swift" "$SRC/ObservationRegistrar.swift" "$SRC/ObservationTracking.swift" "$SRC/ThreadLocal.swift" out/obs_support.o \
  -o out/libswiftObservation.dylib

nm -gU out/libswiftObservation.dylib | sed 's/^[0-9a-f]* //' > out/exports.txt
wc -l out/exports.txt
otool -L out/libswiftObservation.dylib
otool -l out/libswiftObservation.dylib | grep -A3 LC_BUILD_VERSION
echo "--- required symbols present?"
for s in \
 '$s11Observation0A9RegistrarV12withMutation2of7keyPath_q0_x_s03KeyG0Cyxq_Gq0_yKXEtKAA10ObservableRzr1_lF' \
 '$s11Observation0A9RegistrarV6access_7keyPathyx_s03KeyE0Cyxq_GtAA10ObservableRzr0_lF' \
 '$s11Observation0A9RegistrarV6didSet_7keyPathyx_s03KeyF0Cyxq_GtAA10ObservableRzr0_lF' \
 '$s11Observation0A9RegistrarV7willSet_7keyPathyx_s03KeyF0Cyxq_GtAA10ObservableRzr0_lF' \
 '$s11Observation0A9RegistrarVACycfC' '$s11Observation0A9RegistrarVMa' '$s11Observation0A9RegistrarVMn' '$s11Observation10ObservableMp'; do
  if grep -qxF "_$s" out/exports.txt; then echo "OK   $s"; else echo "MISS $s"; fi
done
echo "--- exports that look like Registrar"; grep Registrar out/exports.txt | head -40
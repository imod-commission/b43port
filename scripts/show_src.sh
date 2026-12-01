#!/bin/bash
cd /tmp
git clone -q --depth 1 --branch swift-6.1.2-RELEASE --filter=blob:none --sparse https://github.com/swiftlang/swift.git swift-src
cd swift-src
git sparse-checkout set stdlib/public/Observation stdlib/public/Synchronization
for f in stdlib/public/Observation/CMakeLists.txt stdlib/public/Observation/Sources/Observation/CMakeLists.txt stdlib/public/Observation/Sources/Observation/Locking.swift stdlib/public/Observation/Sources/Observation/Locking.cpp stdlib/public/Observation/Sources/Observation/ThreadLocal.swift stdlib/public/Observation/Sources/Observation/ThreadLocal.cpp stdlib/public/Synchronization/CMakeLists.txt stdlib/public/Synchronization/Mutex/DarwinImpl.swift; do
  echo "=================== $f"; cat "$f"
done

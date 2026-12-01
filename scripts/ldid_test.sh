#!/bin/bash
set -x
brew install ldid >/dev/null 2>&1 || true
mkdir -p signed
cd ldidtest
for f in libswiftObservation.dylib libswiftSynchronization.dylib libB43DeveloperToolsSupport.dylib; do
  cp "$f" "../signed/$f"
  ldid -S "../signed/$f"; echo "ldid -S $f exit=$?"
  codesign -dv "../signed/$f" 2>&1 | head -2
done
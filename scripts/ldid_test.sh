#!/bin/bash
set -x
brew install ldid >/dev/null 2>&1 || true
ldid --version 2>&1 | head -2 || true
cd ldidtest
for f in *.dylib; do
  cp "$f" "t_$f"
  ldid -S "t_$f"; echo "ldid -S $f exit=$?"
  codesign -dv "t_$f" 2>&1 | head -3
done
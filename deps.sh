#!/bin/bash
set -e
B=/bundle
mkdir -p $B/lib
export LD_LIBRARY_PATH=/opt/rocm/lib:$LD_LIBRARY_PATH
echo "=== find all needed libs recursively ==="
# 用 ldd 反复解析，直到没有 not found
for round in 1 2 3 4 5; do
  missing=$(LD_LIBRARY_PATH=$B/lib:/opt/rocm/lib ldd $B/strata 2>/dev/null | grep 'not found' | awk '{print $1}' | sort -u)
  [ -z "$missing" ] && break
  echo "round $round missing: $missing"
  for lib in $missing; do
    found=$(find /opt/rocm /usr/lib -name "$lib" -type f 2>/dev/null | head -1)
    if [ -n "$found" ]; then
      cp -L "$found" $B/lib/ 2>/dev/null && echo "  copied $lib"
    fi
  done
done
echo "=== final check ==="
LD_LIBRARY_PATH=$B/lib:/opt/rocm/lib ldd $B/strata 2>/dev/null | grep 'not found' || echo ALL_RESOLVED
ls -lh $B/lib | tail -20

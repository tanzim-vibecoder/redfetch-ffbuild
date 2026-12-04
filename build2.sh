#!/bin/bash
export PATH="/e/recode/emsdk/upstream/emscripten:/c/Program Files/nodejs:/c/Users/mdtan/AppData/Local/Microsoft/WindowsApps:$PATH"
cd /e/recode/libav.js-src
make build-redfetch -j4 2>build_err2.txt
echo "exit: $?"
grep -iE "error|no rule|cannot|failed|undefined|No such|CreateProcess" build_err2.txt | head -20
echo "=== dist ==="
ls -la dist/ 2>/dev/null | grep redfetch
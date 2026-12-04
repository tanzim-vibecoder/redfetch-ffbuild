#!/bin/bash
export PATH="/e/recode/emsdk/upstream/emscripten:/c/Program Files/nodejs:/c/Users/mdtan/AppData/Local/Microsoft/WindowsApps:$PATH"
cd /e/recode/libav.js-src
make SHELL=/usr/bin/bash build-redfetch -j4 2>build_err3.txt
echo "exit: $?"
grep -iE "error|no rule|cannot|failed|WinError|CreateProcess|No such" build_err3.txt | head -15
echo "=== dist ==="
ls -la dist/ 2>/dev/null | grep redfetch
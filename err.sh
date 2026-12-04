#!/bin/bash
export PATH="/e/recode/emsdk/upstream/emscripten:/c/Program Files/nodejs:$PATH"
cd /e/recode/libav.js-src
make build-redfetch 2>build_err.txt
echo "exit: $?"
grep -iE "error|no rule|cannot|failed|undefined|No such" build_err.txt | head -20
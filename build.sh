#!/bin/bash
set -e
export PATH="/e/recode/emsdk/upstream/emscripten:$PATH"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR/configs"
node mkconfigs.js
cd "$SCRIPT_DIR"
LIBAVJS_VER="$(make print-version)"
make -j4 \
  "dist/libav-${LIBAVJS_VER}-redfetch.mjs" \
  "dist/libav-redfetch.mjs" \
  "dist/libav-${LIBAVJS_VER}-redfetch.wasm.mjs" \
  "dist/libav.types.d.ts"
ls -lh dist/*redfetch*

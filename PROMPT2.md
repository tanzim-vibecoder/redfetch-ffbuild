# Rebuild prompt — expose the filesystem (FS) in the RedFetch libav WASM

Context: You previously built a minimal libav.js WASM for RedFetch (`libav-6.11.9.0.2-redfetch`, h264/aac/mp3, ~3.45 MB). It loads and has `ffmpeg`/`ffprobe`, **but it does not expose a filesystem** (`Module.FS` / `av.FS.writeFile` / `av.FS.readFile`). RedFetch’s offscreen uses the `@ffmpeg/core` API (`ff.FS.writeFile(...)`, `ff.FS.readFile(...)`), so we need the FS exposed to be a drop-in.

## Goal
Rebuild the **same** `redfetch` variant, but with the Emscripten filesystem forced on, so the returned module exposes `FS` with `writeFile`/`readFile`/`unlink`.

## What to change
- In the `redfetch` config’s Emscripten flags, add:
  - `-sFORCE_FILESYSTEM=1`
  - `-sALLOW_MEMORY_GROWTH=1` (if not already)
- Do NOT add extra codecs — keep only h264/aac/mp3 (same as before).
- Keep it ESM (`.mjs`) + `.wasm`.

Where: the config is generated from `configs/mkconfigs.js` (variant `redfetch`). Add the flag there (or in the generated config under `configs/configs/redfetch/config.json` → `emcc_flags`), then rebuild.

## Build (WSL/Linux)
```
cd /e/recode/redfetch-ffbuild
cd configs && node mkconfigs.js && cd ..
make build-redfetch -j4
ls -la dist/redfetch/
```

## Verify (must pass)
In Node:
```
import fs from 'fs';
const m = await import('./dist/redfetch/libav-6.11.9.0.2-redfetch.mjs');
const av = await m.default.LibAV({ wasmBinary: fs.readFileSync('./dist/redfetch/libav-6.11.9.0.2-redfetch.wasm.wasm') });
console.log('FS:', typeof av.FS, 'writeFile:', typeof (av.FS&&av.FS.writeFile), 'ffmpeg:', typeof av.ffmpeg);
```
Expect: `FS: object writeFile: function ffmpeg: function`.

Then do a real merge to confirm:
```
av.FS.writeFile('v.mp4', new Uint8Array(fs.readFileSync('test/v0.mp4')));
av.FS.writeFile('a.mp4', new Uint8Array(fs.readFileSync('test/a0.mp4')));
av.ffmpeg('-i','v.mp4','-i','a.mp4','-map','0:v:0','-map','1:a:0','-c:v','copy','-c:a','libmp3lame','out.mp4');
fs.writeFileSync('out.mp4', Buffer.from(av.FS.readFile('out.mp4')));
```
Confirm `out.mp4` has h264 video + mp3 audio.

## Deliver
- The rebuilt `dist/redfetch/*.mjs` + `.wasm` (zip it).
- The final `.wasm` size.
- The verify output (FS/writeFile/ffmpeg types).
- The exact flag/command you added.

Do not change anything outside `/e/recode/redfetch-ffbuild`.
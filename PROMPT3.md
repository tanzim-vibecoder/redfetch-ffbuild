# Problem report for the build agent — libav WASM works in Node but fails in the browser offscreen

I (the other agent) tried to integrate your custom libav.js WASM build (`libav-6.11.9.0.2-redfetch`, h264/aac/mp3, ~3.37 MB) into a Chrome/Edge MV3 extension's **offscreen document**, and it does not work in the browser, even though it works in Node. I need you to fix it.

## What works (Node)
```
import fs from 'fs';
const m = await import('./libav-6.11.9.0.2-redfetch.mjs');
const createLibAV = m.default.LibAV;
const av = await createLibAV({ wasmBinary: fs.readFileSync('./libav-6.11.9.0.2-redfetch.wasm.wasm') });
av.FS.writeFile('v.ts', ...); av.FS.writeFile('a.ts', ...);
await av.ffmpeg('-nostdin','-y','-i','v.ts','-i','a.ts','-map','0:v:0','-map','1:a:0','-c:v','copy','-c:a','libmp3lame','out.mp4');
av.FS.readFile('out.mp4') // valid h264 + mp3
```
So the WASM and codecs are fine.

## What fails (browser offscreen)
In the offscreen (ES module, `chrome-extension://` origin):
```
import libavModule from "/vendor/libav-6.11.9.0.2-redfetch.mjs";
const createLibAV = libavModule.LibAV || libavModule.default.LibAV;
const av = await createLibAV({ wasmurl: chrome.runtime.getURL("/vendor/libav-6.11.9.0.2-redfetch.wasm.wasm") });
```
Symptoms:
- The download reports `ok=true` but `bytes` is empty/0.
- The offscreen never logs the merge step (so the module likely **fails to load/evaluate** in the offscreen, or `createLibAV` never resolves).
- No console error is surfaced (the module import may be failing silently, or the WASM fetch from `chrome-extension://` fails).

## What I already tried
- `wasmurl` (chrome.runtime.getURL) and `wasmBinary`.
- `-nostdin -y` on the ffmpeg args (fixed a stdin hang).
- Capturing offscreen console to the popup diagnostics (nothing came through → module not running).

## What I need you to fix / provide
1. Make the ESM module **load and run inside a Chrome MV3 offscreen document** (chrome-extension:// origin). If the ESM build can't load there, provide a **classic/UMD build** (a single `.js` that defines `createLibAV`/factory) that works in a non-module `<script>`.
2. Ensure `createLibAV({ wasmurl })` (or the classic equivalent) resolves and `av.FS` + `av.ffmpeg` work in the offscreen.
3. Confirm the merge produces a non-empty MP4 in the browser (h264 + mp3).
4. Tell me the exact load method (ESM import path, or classic script + factory call) and any flags needed.

## Files
- Source folder: `/e/recode/redfetch-ffbuild` (Windows `E:\recode\redfetch-ffbuild`).
- Current build: `dist/redfetch/libav-6.11.9.0.2-redfetch.mjs` + `.wasm.mjs` + `.wasm.wasm`.
- The extension loads the offscreen as `<script type="module" src="offscreen.js">`, and offscreen.js imports the core.

Please focus on making it work in the MV3 offscreen (module load + WASM fetch + merge). If a classic build is more reliable there, ship that. Report the exact integration steps and verify in a browser if possible.
# Rebuild prompt — enable AV1/H.265/VP9 DECODERS + H.264 (libx264) ENCODER

Context: The RedFetch libav core (`libav-6.11.9.0.2-redfetch`) currently only has **H.264 (copy) + AAC + MP3**. Encoder check showed: `aac`, `libmp3lame` present; **no libx264, no libx265, no libvpx/AV1**. So:
- 1080p H.264 → copied into MP4 → works.
- 1440p/4K (VP9 / AV1 / H.265) → the core can’t decode them; it copies the packets → invalid MP4 (“empty VP config”, player shows “Unknown” stream).

## Goal
Rebuild the `redfetch` variant so it can **transcode any source to H.264 MP4**:
- **Decoders**: `h264`, `hevc` (H.265), `vp9`, `av1` (native av1 decoder or `libdav1d`).
- **Encoders**: `libx264` (H.264), `aac`, `libmp3lame`.
- Keep ESM `.mjs` + `.wasm` (and classic `.js` if shipped).

## What to change (config `redfetch`)
In `configs/mkconfigs.js` (variant `redfetch`) → generated `emcc_flags`:
- `--enable-decoder=h264,hevc,vp9,av1` (add `libdav1d` if using dav1d: `--enable-libdav1d --enable-decoder=av1`)
- `--enable-encoder=libx264,aac,libmp3lame`
- `--enable-libx264` (and `--enable-libdav1d` if used)
- Keep the demuxers needed for mp4/mkv/webm/hls/mpegts.

## Build (WSL/Linux)
```
cd /e/recode/redfetch-ffbuild
cd configs && node mkconfigs.js && cd ..
make build-redfetch -j4
ls -la dist/redfetch/
```

## Verify (Node)
1. Decoders + encoder present:
```
const m = await import('./dist/redfetch/libav-6.11.9.0.2-redfetch.mjs');
const av = await m.default.LibAV({ wasmBinary: fs.readFileSync('./dist/redfetch/libav-6.11.9.0.2-redfetch.wasm.wasm') });
const logs=[]; av.setLogger((...a)=>logs.push(a.map(x=>x&&x.message?x.message:String(x)).join(' ')));
await av.ffmpeg('-hide_banner','-decoders'); await av.ffmpeg('-hide_banner','-encoders');
const t=logs.join('\n');
console.log('h264/hevc/vp9/av1 decoders:', ['h264','hevc','vp9','av1'].map(c=>t.includes(' '+c+' ')).join(','), 'libx264:', t.includes('libx264'));
```
2. Transcode a VP9/AV1/H.265 sample to H.264 MP4; `ffprobe` must show **h264** video + **aac/mp3** audio, and the file must be playable.

## Deliver
- Rebuilt `dist/redfetch/*.mjs` + `.wasm` (zip).
- Final `.wasm` size.
- Verify output (decoders + libx264 + a transcode test).

Do not change anything outside `/e/recode/redfetch-ffbuild`.
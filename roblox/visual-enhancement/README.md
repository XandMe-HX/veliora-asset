# XandMe Visual Enhancement v2.7 (experimental)
Offline companion to the Roblox Luau Visual Suite v2.6.1. This does not change the in-game script or implement DLSS, realtime shader injection or runtime texture replacement.

## Requirements (Windows)
- Node.js 18+ from https://nodejs.org/
- FFmpeg with libx264 on PATH from https://ffmpeg.org/download.html
- Optional: the official Real-ESRGAN ncnn-vulkan release from https://github.com/xinntao/Real-ESRGAN-ncnn-vulkan/releases . Extract the executable and models together. GPU Vulkan support is required for this backend. Check the upstream license before redistributing. No binaries or model weights are bundled.

## Examples
```powershell
node enhance.mjs image "screenshot.png" "enhanced.png" --scale 2 --preset natural
node enhance.mjs image "screenshot.png" "ai.png" --scale 2 --ai "C:\Tools\RealESRGAN\realesrgan-ncnn-vulkan.exe"
node enhance.mjs video "recording.mp4" "enhanced.mp4" --scale 1 --preset clean --crf 17
node enhance.mjs video "recording.mp4" "smooth.mp4" --scale 1 --fps 60
node enhance.mjs video "recording.mp4" "ai-preview.mp4" --ai "C:\Tools\RealESRGAN\realesrgan-ncnn-vulkan.exe" --seconds 3 --source-fps 30 --scale 2
node --test enhance.test.mjs
```

- Modes: natural (gentle correction), clean (stronger denoise), detail (more sharpening).
- Scale 1–4; AI requires 2–4. General AI uses the x4 model, then resizes to requested output. Anime uses realesr-animevideov3.
- AI video is an experimental constant-frame-rate preview of 1–15 seconds from the beginning of the clip. Match --source-fps to the source. Start with 3 seconds: PNG frame extraction and x4 inference can use significant temporary disk space and VRAM. The default source FPS is 30.
- --fps uses FFmpeg motion-compensated interpolation, not RIFE or a neural frame generator. Only use it if needed. Scene cuts and fast movement can introduce artifacts.
- Video is encoded as H.264/yuv420p and first audio stream AAC; not lossless. Image output PNG. Metadata, transparency, HDR, and other audio streams are not guaranteed preserved. AI upscaling may hallucinate texture detail and flicker between frames; no temporal AI stabilization yet.
- No real deblurring model, live capture, or direct Roblox integration. Sharpening is not true deblurring.
- Existing files are not overwritten. Temporary frames are removed in finally on normal exit or handled errors; a forced termination may leave temp files. All processing is local, no uploading or automatic binary download.
- Test status: option parser and filter composition were checked in isolation. End-to-end FFmpeg and model execution must be validated with actual local binaries; do not treat this as production-tested.

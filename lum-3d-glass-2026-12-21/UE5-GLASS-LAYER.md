# UE5 embedded player — glass CSS layer, sanest route

## Verdict
Two-tier, one character asset:
1. **Default door (fm./radio, phone-first): GLB + WebGL** (three.js/model-viewer
   class) inside the CSS glass layer. Instant, no GPU server, works in
   Secure Folder WebView, idle animation from the GLB. This is the sanest
   always-on Lum.
2. **Hero door (UE5): Pixel Streaming** from a GPU host (Oracle/RTX box):
   UE5 renders Lumen scene, browser receives WebRTC video in an iframe/canvas
   seated in the same glass layer; input/signalling via the NPM mini agent.
   Cost/latency/ops are real: one GPU stream per viewer class, TURN, session
   TTL/key-pass (≤15 min law already built), fallback to GLB when stream down.
   Never make Pixel Streaming the only door.

## Asset routes into UE5
- FBX: skeletal mesh + seated idle (workhorse), materials rebuilt UE5-side
  under Lumen. MetaHuman skeleton naming is the retarget target later.
- USD Stage: layout/lighting iteration, reload on file change, no plugin
  version trap (send2ue tops Blender 4.2 vs pin 4.3.2 — skip).
- GLB: web fallback only; UE5 glTF import is not the character pipeline.

## Glass layer stack (radio page)
L0 static YouTube embed (RSS current) → L1/L2 pirate parallax 25% lag →
L3 minimal GUI (Spotify/YouTube harness) → L4 WebGPU mutation →
L5 forward parallax → **L6 glass Lum**: `backdrop-filter` panel, percent
anchored bottom-right, GLB canvas or Pixel Streaming iframe inside,
NPM mini agent seat beside her (station state, queue, likes, chat).
Cookie = preference/session only; it cannot launch apps — PWA install does.

## Build order
1. Geoffrey approves draft proof (this packet) → Drive upload + LFS.
2. Hair fall graft + tiger-trim texture + fangs/ears geometry pass.
3. GLB glass layer live on fm. (WebGL tier).
4. UE5 import FBX/USD, Lumen look, Pixel Streaming hero door when GPU host
   exists. No purchase until budget/Crown.

# Post-Processing Chain + ReShade Plan — PROPOSED

Status: **PROPOSED** studio default. Nothing here is installed or tested on
the GPU host yet — this is the authored chain, staged so the first UE5
sitting starts from canon instead of from scratch.

## The one rule that shapes everything
**The grade that ships lives in the engine.** ReShade is a runtime overlay:
it hooks the presented frame of a running game window. It does **not** pass
through Unreal's Movie Render Queue (MRQ renders offscreen), it does not
exist inside the editor viewport, and it must never be the only place a look
lives. So: UE5 post-process is the master chain; ReShade mirrors it for
live preview, previs captures, and playblast-style review.

## 1) UE5 master chain (Post Process Volume, unbound)
- **Renderer:** Lumen global illumination (High), Lumen reflections
  (hardware ray tracing where the host GPU allows; software fallback noted
  per scene). Nanite on for set geometry.
- **Exposure:** Manual metering, EV100 set per scene family —
  Demon Bar ≈ EV 6–8 (dim warm), street night ≈ EV 5–7, day exterior ≈
  EV 12–13. Auto-exposure OFF for cutscenes (it pumps during camera moves).
- **Bloom:** threshold ≈ 1.0, intensity 0.5–0.8 — neon/practicals bloom,
  faces don't. (House law from the Aka work: neon tracing must read as real
  LED glow with spill — bloom + emissive intensity together, never bloom alone.)
- **Tone mapping:** ACES (engine default filmic), slope/toe per engine
  defaults; saturation 1.02–1.06, slight warm bias for bar scenes, neutral
  for day.
- **Vignette:** 0.35–0.45 for bar/night; 0.2 day.
- **Depth of field:** camera-driven (CineCamera aperture), NOT the post
  volume — FOV/aperture presets in `cameras/CAMERA-STANDARD.md`.
- **Film grain:** 0.15–0.25 intensity for night/bar registers; 0 for clean
  day/product shots. (PS1-era versions get their own dither/quantise chain —
  separate lane, not this doc.)
- **Chromatic aberration:** ≤ 0.2, edges only; off for dialogue close-ups.
- MRQ: render with anti-aliasing override (TSR, 8–16 spatial samples for
  finals) — finals always come from MRQ, never from a ReShade capture.

## 2) ReShade lane (preview/capture only)
- **Role:** mirror the master look on a live standalone/PIE window or
  packaged TESTING build so framing and grade can be judged in motion
  without an MRQ render; also the fast route for quick social captures
  where MRQ is overkill (label those captures TESTING, never FINAL).
- **Install route (documented, NOT done):** ReShade (reshade.me) standard
  build, added to the packaged build's executable (DX12). The standard
  signed build is the one to use; the full-add-on build is anti-cheat
  blocked and unnecessary here.
- **UE5-specific settings (from ReShade's own docs/forum):**
  - UE5 uses a **reversed depth buffer** → preprocessor definition
    `RESHADE_DEPTH_INPUT_IS_REVERSED=1` (already set in the starter preset).
  - Depth-based effects (MXAO, ADOF) need the Generic Depth add-on and the
    correct depth buffer selected; MSAA can break depth access (UE5's
    default TSR/TAA path is fine).
  - Depth access auto-disables on network activity in the standard build —
    irrelevant for our offline cutscene work, noted so nobody "fixes" it.
- **Starter preset:** `lighting/reshade/PirateDaddy-UE5-Starter.ini`
  (authored, untested) — colour/clarity/sharpen/vignette mirror of the
  master chain using only shaders from the standard ReShade shader pack
  (SweetFX + qUINT-free core set), so it loads without extra downloads.
  Tune on the host, save per-scene variants beside it.
- **Honesty line:** no ReShade install exists on any studio machine yet;
  the preset is a starting point to be verified on the GPU host, and any
  shot that matters ships from the UE5 chain via MRQ regardless.

## 3) Blender lane equivalent
- Compositor chain mirroring the master: Glare (bloom, streaks/fog glow for
  neon) → Color Balance (warm bar grade) → Lens Distortion (dispersion ≤0.02
  when CA is wanted) → vignette via a radial gradient multiply → film grain
  from the render settings (Cycles) or a noise overlay in the compositor.
- EEVEE scenes take the same node order; exposure in Render Properties
  (Filmic/AgX) matched by eye to the UE5 reference frame per scene.
- Blender finals render from Blender itself — ReShade never enters this lane.

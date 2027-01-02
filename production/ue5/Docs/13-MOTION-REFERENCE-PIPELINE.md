# 13 — Motion Reference Pipeline — Dec 11, 2026

Ordered by Geoffrey (UE5 Cast Dev chat, Dec 11, 06:01 EST): align the Mai line to Fatal Fury / KoF PS1-era sources — sprite sheets, demuxed Shorts, fan crossover sheets — and route a 3D goth Lum dance study through the same pipeline, all as canon workflow. Executed the same morning; this doc is the packet's record.

## The law (unchanged, restated for this lane)
**Pipeline inputs only.** Downloaded/ripped material (SNK sprites, fan sheets, videos) is reference and motion grammar — it is downloaded, demuxed/segmented, analyzed, and then **regenerated in our canon**. Nothing ripped ever ships, posts, or sells. Closed-loop ethics: shipped art derives from Geoffrey's own canon refs. FFmpeg is the demux layer: video is demuxed to frames BEFORE any generation or rebuild step.

## Assets in place (workspace, reference-only)
- `cast-agents/mai-demux-2026-12-11/` — Mai "30 Years" video demuxed: 2,784 frames, 29-segment index (the sprite-motion source); plus the 31s Short demux (930 frames — face/presentation reference only, per its honest verdict).
- `cast-agents/mai-sprite-sheets-2026-12-11/mai-kof97-fighters-sheet.png` — the complete Mai Fighters sheet, KoF '97 (the sprite family the PS1 KoF ports use). Fetched Dec 11 via Geoffrey's local browser after Cloudflare rejected every automated route and his own taps in the cloud browser (verify-then-reset loop); chat transfer recompressed it to 1111×2047 (site original 1917×3531, verified) — complete in content, sufficient for reference; pristine copy would need a non-recompressing transfer.
- Same folder: `SEGMENT-INDEX.md` + `segments/` — the sheet machine-sliced into 17 horizontal bands with coordinates (`segment-index.json`); content labeled per band (idle = band 00, fan grammar = 04/08/09, fire effects = 13). Packed-sheet per-cell extraction is editor work and is NOT claimed.
- Source-located, not fetched: KoF '95 sheet, KoF: Kyo (PS1) portraits, KoF ALLSTAR Mai 3D models (FBX — rig/proportion reference only), MUGEN "Classic VS" KoF-vs-Street-Fighter fan project, DeviantArt fan sheets (incl. CvS-style Mai). Fetch route for all: his local browser, same as the '97 sheet.

## The pipeline (per source type)
1. **Sprite sheets** → band/cell segmentation + segment index → pose/timing reference for Aka's Live2D and UE5 stylized work (idle bounce timing, fan moves, win pose). Freyja c031 remains Aka's Live2D rigging donor; the sheets inform motion, they do not replace the donor curves.
2. **Video (Shorts, tutorials, performances)** → download on the VM where entitlement allows → **FFmpeg demux first** → segment index (beats, holds, transitions) → keyframe stills as pose reference.
3. **Screen recording** → fallback capture ONLY when a video cannot be downloaded (e.g. Facebook tutorials): record on his device, transfer the file, demux like any other source.
4. **3D goth Lum dance study** → a MOTION study, not a model source: pole/stripper-dance tutorial or performance video → demux → key poses → hand-keyed Blender animation on Lum's own rig. Music first (his standing method: the song is chosen and heard before story or motion is built). Lum's 3D body is built from her canon design; off-the-shelf dance Actions (Mixamo / Blender Moveset) may serve as re-choreography starting points, never as final shipped motion and never on a ripped body.

## Fetch doctrine learned (Dec 11)
Cloudflare-walled reference sites (Spriters Resource class): automated browsers and the cloud browser are rejected at the network level — do not burn attempts there. The working route is the Professor's local browser on his own network; he saves the file and hands it in, Lum files and indexes it. Recorded so no desk re-learns this the hard way.

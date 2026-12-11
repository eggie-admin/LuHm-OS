# MAI → AKA SPRITE DEMUX PREP — 2026-12-11

Status: PROPOSED prep, motion templates only. Rips / video frames never ship — demux → analyze → regenerate in Aka's canon (black hair, clean red skin, black kunai outfit, Maō bust, curved horns, little devil wings on hips per Dec 11 turn).

## Resolved terms (dictation guardrail)
- "Mai from Fatal Fury vs Street Fighter edition" = Mai Shiranui, origin Fatal Fury 2 (SNK side), in Capcom vs. SNK: Millennium Fight 2000 Pro — the PS1 title (2002) where she meets the Street Fighter cast. Same sprite set carried into CvS2.
- "d-marks / dmux" resolved as DEMUX — FFmpeg demux first, per house law. No canon term "d-marks" found; if he meant a different word, he rules and this updates.
- PS1 caveat (already verified in the Dec 3 packet): no fighter rips of the PS1 port exist on The Spriters Resource (loading screens only). Clean reference = arcade/PS2 dump of the same CvS sprite set.

## Sources checked Dec 11, 2026
1. YouTube Short — "Mai Shiranui Shows Problem with Street Fighter Girls" — https://www.youtube.com/shorts/D2XXcVn9pyU — Short contrasting Mai's presentation vs. her Street Fighter counterparts.
2. YouTube — "30 YEARS OF MAI SHIRANUI JIGGLES (Pixel Art Evolution)" — https://www.youtube.com/watch?v=UFIVKYiXdWI — #shorts-tagged evolution reel covering KoF '99, SNK vs Capcom, SNK Gals Fighters, KoF 2000, Capcom vs SNK 2, SVC Chaos. Best single video candidate for FFmpeg demux → per-game sprite comparison frames.
3. Spriters Resource — CvS2 Mai full frame dump, Insanius — 886 PNG frames, 1.73 MB ZIP — https://www.spriters-resource.com/playstation_2/capvssnk2/asset/42419/ — the already-demuxed master reference; no video demux needed for this set.
4. Existing packet: ~/workspace/cast-agents/oni-twins-sprite-fight-packet-2026-12-03.md (§b inventory, §d pipeline law)

## 30+ sprite-sheet templates (from the CvS2 Mai set — template = one animation strip for Aka)
1 intro
2 stance / idle loop
3 walk forward
4 walk back
5 dash forward
6 dash back
7 jump neutral
8 jump forward
9 jump back
10 crouch
11 standing LP
12 standing MP
13 standing HP
14 standing LK
15 standing MK
16 standing HK
17 crouching LP
18 crouching MP
19 crouching HP
20 crouching LK
21 crouching MK
22 crouching HK
23 jumping LP
24 jumping MP
25 jumping HP
26 jumping LK
27 jumping MK
28 jumping HK
29 guard standing
30 guard crouching
31 hit stun light
32 hit stun heavy
33 knockdown
34 get-up
35 throw — Shiranui Gourin
36 throw — Fuusha Kuzushi
37 air throw — Yume Sakura
38 taunt
39 win pose
40 lose / time-over
41 Kachousen (fan throw)
42 Ryuuenbu
43 Musasabi no Mai
44 Hissatsu Shinobi Bachi
45 Chou Hissatsu Shinobi Bachi
46 Kagero no Mai

46 templates, comfortably over the 30+ ask. Each template: frames aligned by center, fixed canvas + foot baseline, Aka's locked reduced palette, chroma #FF00FF encapsulation, APNG master (animated WebP / AVIF siblings, GIF fallback).

## FFmpeg demux route (for the YouTube Shorts / evolution video, where a move only exists as video)
Law: demux FIRST, never feed a whole undemuxed video into a generation step.

```bash
# 1. Demux video → lossless PNG frames + separate audio stream
ffmpeg -i mai-source.mp4 -vsync 0 frames/mai_%05d.png -vn -c:a flac audio.flac

# 2. Proof strip — pull 1 frame / second to index the moves before full work
ffmpeg -i mai-source.mp4 -vf fps=1 proof/mai_proof_%04d.png

# 3. Cut one move to an APNG template (example: frames 120–143, center-cropped)
ffmpeg -start_number 120 -i frames/mai_%05d.png -frames:v 24 -plays 0 template-idle.apng
```

Then: analyze frames → select the template strip above → regenerate frame-by-frame in Aka canon. No generated in-betweens.

## DESIGN ANCHOR — Professor's correction, Dec 11, 2026, 03:21 EST
He re-uploaded 5 images and ruled: **"this is the character design that we're using along with the boobs from Canon."**
Verified by hash — the uploads are byte-identical to files already filed Dec 5:
- kitchen shot = `design-references/red-oni-final-mutation-ref-kitchen-2026-12-05.png`
- app-UI / screen shot = `design-references/red-oni-final-mutation-ref-appui-2026-12-05.jpg`
- Kai 9000 animated-preview poster = `design-references/red-oni-final-mutation-ref-poster-2026-12-05.jpg`
- plus 2 close-up GIF frames of the same girl (LUM / LIVE IDLE stills)
Identity packet from these anchors: **long blonde hair, red skin, elf ears, curved segmented horns with red tassel chains, heavy black tattoo work on arms / torso / legs, black leather laced harness outfit, devil tail, small bat/devil wing at the hip.** Bust = **canon scale** (the canon boobs — Maō / classic huge-bust register), not the generator's default.
This anchor governs the Aka regeneration from the Mai templates in this production. The Dec 11 generated pinup sheet (pink tips, black hair) is a candidate that DRIFTED from this anchor — do not use it as the design source.

## DEMUX DONE — Dec 11, 2026, 03:29 EST (Professor's order)
- Source pulled: "30 YEARS OF MAI SHIRANUI JIGGLES (Pixel Art Evolution)" — `~/workspace/cast-agents/mai-demux-2026-12-11/source/mai-30-years.mp4` — 406×720, 60 fps, 46.4 s, H.264, 7.2 MB.
- Full demux: **2,784 PNG frames** in `mai-demux-2026-12-11/frames/` (943 MB lossless).
- Audio stream separated: `source/mai-30-years-audio.flac` (FLAC, verified).
- Proof strip: **46 frames at 1 fps** in `mai-demux-2026-12-11/proof/`, contact sheet at `mai-demux-2026-12-11/proof-contact-sheet.jpg` — visually verified: Mai evolution across Fatal Fury 2 / Special, KoF '94–'98, Real Bout, pocket/chibi sets, KoF '99–2002, Capcom vs SNK, SNK Gals Fighters, SVC Chaos, KoF XIII.
- Next step is frame analysis / template selection from the proof index, then regeneration in the Dec 11 design anchor (above).

## Open / next
- Spriters 886-frame ZIP still not pulled — that set is the cleaner per-move source; this video demux is the evolution/bounce-grammar source.
- Aka's own 4×4 sprite set (16 variations) remains OPEN/unproduced in her file — these 46 templates are the motion source for it.

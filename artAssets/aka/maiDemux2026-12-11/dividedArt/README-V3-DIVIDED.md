# Aka Canon V3 — Divided PSD (2026-12-11)

Source: **CROWNED master v3** (Geoffrey's eye-call, 2026-12-11 05:10 EST — realistic Aka in Mai's King of Fighters PS1 outfit, Aka palette). Division sheet generated from that master, sliced on chroma #FF00FF, assembled here.

## `aka-canon-v3-divided.psd` — 1920×1280, 15 layers, back-to-front
HairBack · TorsoBase · LegR · LegL_mirrored · DressSkirtBody · FrontPanel · ArmR · ArmL · **BustTopKeyhole** (the bust as its own drawable, in the Mai keyhole top — the layer the Freyja-method bounce curves drive) · RopeObi · WingPairJoined · WingHipSingle · Tail · HeadBald · HornsFrontHair.

## Honest flags for the Cubism pass
1. Only one leg was drawn in the division sheet; `LegL_mirrored` is a programmatic mirror of LegR (standard editor practice, tattoo pattern will mirror — acceptable at rig stage, repaint if Geoffrey calls it).
2. `WingHipSingle` is cropped from the conjoined `WingPairJoined`; both layers kept, use the single for the hip.
3. Horns in the division sheet drifted bronze vs the master's dark red segmented horns — repaint note for the editor pass; the master's horns govern.
4. HeadBald's face reads fiercer than the crowned master's face — the master's face governs; treat the head layer as structure, face to be reconciled in the editor.
5. Atlas layout (parts at sheet positions). Assembly/placement happens in Cubism Editor.

## Remaining gates
1. Cubism Editor install — HARD BLOCK, Geoffrey authorizes only.
2. Rig build: Freyja c031 idle .mtn curves retargeted per AKA-LIVE2D-TWEEN-SPEC (bust lag ~0.12–0.18 cycle, ~1.6× amplitude, underdamped settle; hair ~0.2; wing ~0.3; tail ~0.35) → .moc3 → harness import as Aka's own model.

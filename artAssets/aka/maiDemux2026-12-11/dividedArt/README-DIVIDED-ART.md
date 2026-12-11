# Aka Divided Art — Gate 1 Package (2026-12-11)

## ⚠ CORRECTION (Geoffrey, 2026-12-11 04:57 EST)
The v1/v2 anime-style sheets and PSDs below are **NOT canon** — Geoffrey ruled they read as a generalized mod pack, not as Aka. They are scaffolding only (they proved the slicing/PSD pipeline and the bust-separation requirement), never a design source.
**Canon route (current):** the anchor design is the REALISTIC Cathedral render. Cubism source art is now `canon-route/` — a neutral front full-body master generated FROM the canon refs (closed loop): v1 (long gown — outfit drift), v2 (canon short laced corset dress, bare tattooed arms/legs — the working candidate). Division into layers proceeds from that master. Master is a CANDIDATE for Geoffrey's eye-call crown; nothing here is crowned.

---

Status (superseded section): CANDIDATE art for Geoffrey's eye-call crown. Not crowned, not merged to canon.
Design source: locked Dec 11 anchor (Cathedral set — blonde hair, red skin, elf ears, segmented horns + red tassels, heavy black tattoos, black leather laced outfit, devil tail, hip wing, canon bust scale).

## Files
- `aka-divided-art-v1.psd` — 1920×1280, 12 named layers (atlas layout): HairBack, HeadWithHair, HornsFrontHair, TorsoTattooMannequin, ArmR, ArmL, ShortsHips, LegSideSpare, LegFrontSpare, WingPairJoined, Tail, Corset_withLegMerged_FLAG.
- `aka-divided-art-v2-supplement.psd` — 1920×1280, 6 named layers: HeadBaldHorns, TorsoBaseFlatWithArms, BustCorsetSeparate, WingHipSingle, LegR, LegL.
- `layers-named/` — every layer also as a standalone transparent PNG.
- `LAYER-MANIFEST.json` — bboxes/areas per part, per sheet.
- Source sheets: the two generated layer sheets the parts were sliced from (chroma #FF00FF, connected-component slice, scripts `slice_layers.py` / `build_psd.py` kept alongside).

## Why v2 exists
The bounce spec (AKA-LIVE2D-TWEEN-SPEC) requires the bust as its OWN drawable — the exact thing Freyja c031 lacks (single-drawable torso). V1's torso repeated that mistake, so v2 supplies: flat torso base (TorsoBaseFlatWithArms) + separate bust in corset at canon scale (BustCorsetSeparate), a bald head base, a single hip wing, and a clean front leg pair.

## Known flags for the editor pass (honest, not hidden)
1. `Corset_withLegMerged_FLAG` (v1): the corset component touched a leg component via tassel pixels during slicing — needs a manual split in the editor before rigging. The clean front legs in v2 cover the rig need meanwhile.
2. `WingPairJoined` (v1) is a conjoined pair; use `WingHipSingle` (v2) for the hip wing.
3. `HeadBaldHorns` (v2): horns ride on the head layer; split horns/tassels off in the editor if independent horn sway is wanted (spec only requires hair/wing/tail secondary lags).
4. Atlas layout: parts sit at sheet positions, not assembled body positions. Placement/assembly happens in Cubism Editor — that is the next gate, and Cubism install is Geoffrey's authorize-only step.

## Gates
1. Divided PSD art — THIS PACKAGE (candidate, awaiting eye-call crown).
2. Cubism Editor install — HARD BLOCK, Geoffrey authorizes.
3. Rig build + .moc3 + harness import as Aka's own model, Freyja idle .mtn curves retargeted per the tween spec.

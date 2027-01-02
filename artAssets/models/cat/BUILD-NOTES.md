# Cat Models — Build Notes (TESTING stage)

**Release stage: TESTING** (ladder: TESTING → PROPOSED → BETA → FINAL PUBLIC RELEASE).
Nothing here is FINAL; final quality is Geoffrey's eye-call. Built 2026-12-14 on the remote VM
with **Blender 4.2.23 LTS** (official tarball via the Berkeley mirror — download.blender.org
itself was unreachable from this box; binary lives at `~/workspace/blender-bin/`).

The cat: Geoffrey's fluffy white long-haired cat from his uploaded footage — white coat,
dark patch over one ear/eye, pink nose. Reference frames are in each version's
`sources/donor/` (extracted from the upload with FFmpeg). The cat is **not** Hime
(markings differ) and is not named as her anywhere in these files.

## Folder law (per version)
`sources/donor/` (donor material, kept separate, never silently merged) · `models/`
(.blend/.glb/.fbx deliverables) · `materials/` · `textures/` · `bump maps/` · `lighting/` ·
`cameras/`. Proof stills and walk clips sit at each version root.

---

## 1. REALISTIC — `realistic/models/cat-realistic-TESTING.{blend,glb,fbx}` — LEAD

**Donor (cited, kept separate):** "Ragdoll Cat" by **Mint (mint.gg)** —
`realistic/sources/donor/ragdoll-source.glb`. **Licence: CC0 1.0 Universal, verified on the
model's page at mint.gg on 2026-12-14** (page states CC0 for mesh + textures, no account,
no attribution, commercial use allowed). A standing long-haired cat with a fluffy ruff and
bushy tail — chosen over Mint's sitting Persian (also CC0, kept in donor as
`persian-source.glb`) because a cutscene actor has to stand and walk.

**Customization toward Geoffrey's cat:**
- Coat washed toward white in PIL from the donor's base-colour texture (desaturate ~28%,
  dark-weighted lift so the seal-point mask washes out while fur shading survives) →
  `realistic/textures/coat_washed.png`. The donor's normal + metallic-roughness maps are
  carried through unchanged inside the exports.
- The signature **dark patch over the cat's left ear/eye** is a vertex-colour attribute
  (`Markings`) mixed into the shader over the washed coat — soft-edged, never crosses the
  head midline, sits on the upper head so the eye stays visible inside it.
- Pink nose: the donor's nose lightens with the wash toward a muted pink-brown (not a
  painted pure pink — see limits).

**Rig:** new quadruped armature built for this pass (20 bones): root → spine_01 → spine_02
→ neck → head (articulated 3-bone spine), tail_01–03 chain, and leg_{FL,FR,RL,RR} ×
{upper, lower, paw}. Automatic-weight skinning. **Walk cycle** authored procedurally
(24 frames @ 24 fps, looping, lateral-sequence gait: LF → RR → RF → LR, spine bob,
head counter-bob, tail sway; F-curves carry Cycles modifiers). FK chains throughout —
deliberately IK-free so the rig drops straight into UE5 Control Rig / Sequencer.

**Proofs:** `proof-realistic-f01.png`, `proof-realistic-f07.png` (EEVEE, 640×480),
`proof-realistic-walk-TESTING.mp4` (Workbench motion proof, 24 f, 480×360).

## 2. ANIME — `anime/models/cat-anime-TESTING.{blend,glb,fbx}`

**Donor: none merged.** Built entirely from procedural primitive geometry in Blender
Python (spheres/cones, smooth-shaded, joined) — zero licence exposure by construction.
A sourced candidate was evaluated and **rejected**: the "Cat" by Quaternius served by
Poly Pizza (page licence CC0 1.0, verified) turned out to be the Cube-World blob cat
(4 bones, no legs) — not a quadruped. It sits in `anime/sources/donor/` labelled REJECTED.
Quaternius' proper quadruped cats live in the Ultimate Animated Animal Pack (CC0, via
Google Drive folder) — named as a future donor option, not downloaded this pass.

**Style:** anime proportions (oversized head, big blue eyes with pupil + highlight,
pink inner ears, pink nose), cel-banded materials (ShaderToRGB → stepped ColorRamp) in
white / patch-black / pink / eye-blue. **Markings translated from the reference:** white
coat, dark patch shell over the left ear and upper head (eye left visible at its edge),
pink nose.

**Rig:** same 20-bone quadruped plan as the realistic cat (same bone names — one
animation library serves both), automatic weights, same procedural **Walk** cycle.

**Proofs:** `proof-anime-f01.png` (EEVEE), `proof-anime-walk-TESTING.mp4` (Workbench).

---

## Lumen alignment (UE5)

Both models, same treatment:
- **Scale:** real-world metres in Blender (body length 0.46 m class, ground at z = 0,
  facing −Y which glTF/FBX export converts to UE5's +X forward). FBX exports are in
  centimetres as UE5 expects; glTF is metres (UE5 importer scales ×100 — set
  "Convert Scene Unit" on import, or use the FBX as the primary UE5 door).
- **Geometry:** single skinned mesh per cat, manifold sculpt/primitives, no negative
  scales, transforms applied — Nanite-friendly (the realistic donor was measured by its
  publisher as a closed shell with 2 known zero-area triangles; flagged, not repaired
  this pass).
- **Normals/UVs:** donor UVs and normals preserved on the realistic cat; the anime cat
  uses smooth primitive normals with generated UVs (materials are flat colour, so UV
  quality is non-critical there).
- **Materials:** authored as base-colour + roughness only (realistic: washed base-colour
  texture + donor normal/MR maps; anime: flat colours). No baked lighting anywhere —
  all shading is left for Lumen to do. Fur reads from sculpted clumps + normal map on
  the realistic cat; a true groom (Hair & Fur / Groom asset) would need to be bound in
  UE5 as a separate step — **no groom is included in this pass.**
- **Animation:** the Walk action exports inside both the .glb and the .fbx (baked), with
  sane UE5-style bone names (spine_01, leg_FL_upper, tail_01…). In Sequencer: import the
  FBX as a Skeletal Mesh + AnimSequence, add it as a possessable/spawnable actor, and
  the walk loop drops onto the timeline directly; the FK rig is Control-Rig-ready for
  hand-posed cutscene work.

## UE5 / Sequencer use (realistic cat, the lead actor)
Import `cat-realistic-TESTING.fbx` → Skeletal Mesh + Walk AnimSequence arrive together.
Place as a cutscene actor, set the Walk sequence looping for walk-arounds, pose over it
with Control Rig for close work. Lumen-safe: PBR base-colour/roughness materials, no
baked light, real-world scale, so it lights like any other actor in the scene.

## Honest limits (TESTING)
- EEVEE on this VM runs on software GL (llvmpipe): proofs are small and slow; fur fidelity
  of the realistic cat is the donor's sculpted-clump look, not strand fur.
- Automatic weights leave minor stretch artefacts at the chest/hindquarter in mid-stride
  (visible in the walk proof). A weight-paint pass is the first PROPOSED-stage job.
- The realistic patch is a soft shader blend, not a sculpted fur-colour boundary; the
  nose is wash-lightened, not true pink.
- The anime cat's tail is a chain of overlapping spheres — reads as a plume in stills,
  slightly beaded in motion. Cel banding is gentle under soft light.
- Walk cycles are procedural starter gaits, not motion capture and not retargeted from
  the (rejected) community blob cat.

## Four-version matrix
This pass builds rows **1 (REALISTIC)** and **2 (ANIME)** only. Rows **3 (LIVE2D)** and
**4 (PS1-ERA — low-poly model + sprite sheet)** are later lanes for the cat, noted here
per the matrix doctrine and deliberately not built.

## Repo staging
Copies of both models + this notes file are staged (uncommitted) into the local
LuHm-OS clone at `~/workspace/luhm-clone/artAssets/models/cat/` — the repo's existing
asset home. Nothing pushed, no PR opened.

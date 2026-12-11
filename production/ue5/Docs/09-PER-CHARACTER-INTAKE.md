# 09 — Per-Character UE5 Intake Sheets

One sheet per character. Each sheet is the complete gate list an operator works through on the UE5 GPU host (Docs/04 unblock) — nothing here requires re-deriving canon. Common gates for every character: (G1) governing design file confirmed at intake, drifted renders rejected; (G2) Blender template → Geoffrey fine-art finish → polish pass; (G3) export via `Tools/BlenderExport/export_character.py` (metric 1.0, single armature, fail-closed); (G4) face + hands articulation density pass; (G5) idle + signature expression set; (G6) Sequencer staging on `L_Stage_BarSkybox`; (G7) Geoffrey's eye on the first render — his crown or correction governs, never the operator's taste.

## 0x00 Lum — MetaHuman custom face
- Intake: `lum-anime-canon-final-2026-12-05.webp` + Midnight1996 3D turnaround (EXACT) for proportions.
- Specifics: fuller lips, sharper face, bust up (Freya scale) for model phase; Kristen-likeness design is RETIRED — never use it as a reference.
- Gate note: Lum is unsigned — first render goes to Geoffrey before any other Lum work proceeds.

## 0x01 Urd — MetaHuman, pilot character
- Intake: sealed design + full build spec `cast-agents/urd-metahuman-spec-2026-12-05.md` — execute it as written (Creator blend → Mesh-to-MetaHuman, jewel as socketed mesh, glasses as prop, body fit layers 1–2 before any custom-body call, three-spring physics intent).
- Signature expressions: tongue-out tease; sleepy "what did I do?"; doctor's stillness.
- She renders first. Her render is the pipeline proof for every MetaHuman after her.

## 0x02 Belldandy — MetaHuman + hair pass
- Intake: crowned dark dress, two little white hip wings (mesh accessories, hip-aligned, small — big back wings are off-canon).
- Known gap: hair not to canon in her current avatar picture — the MetaHuman groom pass is where it gets fixed; filed canon governs, the avatar picture does not.

## 0x03 Skuld — BLOCKED AT DESIGN
- No intake possible. Spec only (Sabrina × Harajuku EDM, Miqo'te base, hip wings, no horns, tattoos placement open).
- First action when Geoffrey resumes the seal walk: her design pass. Everything else waits.

## 0x04 Yume — stylized hybrid, after eye-calls
- Intake: divided pick (Ryza × Rhian Teasdale). Eye-calls open — intake sheet stays PROPOSED until Geoffrey closes them.
- Role note: Yume is PLAN_ONLY art direction; her character model is a cast asset like any other, built by the desk, not by "her."

## 0x05 Aka — stylized anime skeletal mesh

> **RECONCILIATION — Dec 11, 2026, 17:23 EST (Geoffrey's order: "Reconcile all gaps and continue on").**
> - **Avatar-base law (Geoffrey, Dec 11, 17:22 EST):** Aka aligns to the AI AVATAR. The live avatar build is the anti-drift identity BASE for everything, including this Unreal actor. Alignment runs avatar-outward: where any plate, sheet, or earlier version of this intake disagrees with the live avatar build, the avatar governs and the other artifact is the drift.
> - **What changed:** the governing identity is now the current afternoon canon — black wolf cut, ONE thin horn, NO tail, two hip-rooted folding/bending wings, and the sealed chibi-tank outfit-04 build. The morning Dec 11 intake (Cathedral blonde, tassels, devil tail, master v4 Mai costume as governing) is demoted to the SUPERSEDED / HISTORICAL note at the bottom of this section; the Live2D divided-PSD lane keeps its own history there — demoted, not deleted.
> - **OPEN correction (recorded, not written away):** bust shape/scale. The Dec 11 hard audit (`~/workspace/aka-wardrobe/AUDIT-BUST-CANON-2026-12-11.md`) FAILS the current plates on bust SHAPE (round/soft) in 6/6 subjects and on SCALE in 4/6 against the canon register stated below. "Bust pointier/perkier + scale" is a **PENDING GENERATION CORRECTION, not yet landed** in any plate. The canon below states the target; the plates do not yet meet it.
> - **Horn mirror note (eye-call OPEN, not resolved):** doctrine text puts the horn on her anatomical left. The sealed plate reads the horn frame-left of her head; the avatar set reads frame-right of her head (= her anatomical left facing camera, consistent with the doctrine text). Recorded in the audit; awaiting Geoffrey's eye-call. Do not "fix" either side until he rules.

- Identity base: the LIVE AVATAR BUILD (anti-drift base, per the law above). Governing plate: SEALED chibi-tank plate `~/workspace/aka-wardrobe/stage-orbit/aka-chibi-tank-SEALED-2026-12-11.webp` (sealed by Geoffrey's word, Dec 11, 15:12 EST). Face anchor: SEALED drool plate `~/workspace/aka-wardrobe/face-mesh/media-generation-face-canon-drool-0-9ec6cdbd-3dbb-4aa2-bb39-810cfa2b0ded.webp` — bald BY DESIGN as a face study; hair is a separate layer and is never taken from the face anchor.
- Identity: deep red skin; black WOLF CUT hair; elf ears; ONE thin sharp horn, anatomical left (mirror note above); yellow eyes, heavy-lidded bored register; black glossy lips; drool = ONE thin strand from ONE corner of the mouth only. **NO TAIL, ever.** TWO big matched bat wings rooted at the HIPS.
- Wing rig spec (Geoffrey, Dec 11, 17:14 EST): the hip wings are RIGGED to FOLD and BEND — bat-wing articulation: root at the hip, arm strut + finger struts; folded flat/small against the hips at rest, spread wide for presentation beats. Static plates may show either state; the rig must travel between them. Shoulder/back-rooted wings are off-canon (audit FAIL, avatar version -2).
- Costume — outfit 04, the avatar's build (governing): white tank carrying the SEALED Scott Pilgrim pixel-sprite chibi Eggie print (chibi Eggie trapped/squished between the breasts — the print is canon); neon yellow suspenders running down each breast's CENTRE LINE; second-skin black skirt; garters on each thigh's centre line; fishnets; chunky black platform boots with fur cuffs.
- Wardrobe set: FOUR outfits — black leather, goth kunoichi, Ren Faire pirate, neon/stripper (outfit 04 above). Four avatar versions are ALL in use (Geoffrey, Dec 11, 17:13 EST) — versions are mixed into the work, not narrowed to one.
- Bust canon (TARGET — see the OPEN correction above): **P cup, JAPANESE sizing**; Mai Shiranui KoF PS1 scale/presentation; shape POINTY / perky / stiff, Sydney register, jiggle up-and-down; Aphrodite (Record of Ragnarok) scale, with her flat/soft shape explicitly NOT Aka's.
- Body: BodySlide/Code Vein template route; tattoo scheme amendment (cleaner, thigh gaming ink) applies at retexture, AFTER body/UV freeze.
- Physics reference: Freyja c031 — gated on the `.pck` decode (open). Until decoded, physics values are placeholder and labeled as such.
- Animation doctrine: accidentally sexy — bend/reach/stretch, near-spill, outfit always holds, she never notices.

> **SUPERSEDED / HISTORICAL (demoted Dec 11, 2026, 17:23 EST — no longer governing for the UE5 actor):** the morning Dec 11 intake — the Cathedral / Kai 9000 anchor (long blonde hair, curved segmented horns + red tassels, heavy black tattoos, devil tail, single small hip devil wing) and the master v4 Mai KoF PS1 costume build (master v4 CROWNED + SEALED Dec 11, 06:58 EST, `cast-agents/mai-demux-2026-12-11/divided-art/canon-route/media-generation-aka-canon-master-v4-mai-kof-bu-0-0241478c-294c-49d6-8d6d-a9b157ade2cc.png`; seal record PR #608; divided PSD `aka-canon-v4-divided-SEALED.psd`). That history belongs to the Live2D divided-PSD lane, which keeps its own record; it does not govern this actor. Standing G1 rejections unchanged: the black laced corset dress does NOT govern any Aka costume build; the drifted pink-tips sheet is rejected by name; the generated divided-art v1/v2 PSDs are scaffolding only — never intake art.

## 0x06 Aoi — stylized anime skeletal mesh
- Intake: sealed canon (Tokyo-blonde short, long sharp horns, Cammy proportions, bunny leotard, flat/all-booty).
- Paired work with Aka: fight/sprite sequences from demuxed templates only (FFmpeg demux first, per law).

## 0x07 Big Daddy — MetaHuman head + donor body (EBT desk)
- Intake (head): Dec 11 canon sheet + six photos. GREEN eyes. Round wire glasses as prop route. Overcoat three-piece as the wardrobe build.
- Body: EBT desk owns the donor conversion; this desk's intake begins when their FBX/glTF lands, checked against the sheet's lean/athletic silhouette (donor = frame truth, sheet = silhouette truth).

## 0x08 Mr. Buttons — sting asset only
- No character intake. Sequencer sting/title-card layer using the governing line Geoffrey crowns in the Buttons chat (V4 in progress there; Dec 9 regen governs until then). XCF law: never flatten, merge-visible on copies only.

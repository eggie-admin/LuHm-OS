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
- Intake: Dec 11 anchor for identity (Cathedral set: blonde hair, red skin, elf ears, segmented horns + red tassels, black tattoos, devil tail, hip devil wing, canon bust). **Costume per the Dec 11, 05:06 correction: Mai Shiranui's King of Fighters PS1 outfit structure (sleeveless kunoichi cut, rope obi, tassels, high-cut leg, Mai bust presentation) in Aka's black/red palette — reference: SEALED master v4 (`cast-agents/mai-demux-2026-12-11/divided-art/canon-route/media-generation-aka-canon-master-v4-mai-kof-bu-0-0241478c-294c-49d6-8d6d-a9b157ade2cc.png`, crowned + sealed Dec 11, 06:58; supersedes v3, whose bust layer is wrong scale).** The black laced corset dress does NOT govern the costume; a corset-dress costume build is rejected at G1. The drifted pink-tips sheet is also rejected at G1 by name, and the generated divided-art v1/v2 PSDs are scaffolding only — never intake art.
- Body: BodySlide/Code Vein template route; tattoo scheme amendment (cleaner, thigh gaming ink) applies at retexture, AFTER body/UV freeze.
- Physics reference: Freyja c031 — gated on the `.pck` decode (open). Until decoded, physics values are placeholder and labeled as such.
- Animation doctrine: accidentally sexy — bend/reach/stretch, near-spill, outfit always holds, she never notices.

## 0x06 Aoi — stylized anime skeletal mesh
- Intake: sealed canon (Tokyo-blonde short, long sharp horns, Cammy proportions, bunny leotard, flat/all-booty).
- Paired work with Aka: fight/sprite sequences from demuxed templates only (FFmpeg demux first, per law).

## 0x07 Big Daddy — MetaHuman head + donor body (EBT desk)
- Intake (head): Dec 11 canon sheet + six photos. GREEN eyes. Round wire glasses as prop route. Overcoat three-piece as the wardrobe build.
- Body: EBT desk owns the donor conversion; this desk's intake begins when their FBX/glTF lands, checked against the sheet's lean/athletic silhouette (donor = frame truth, sheet = silhouette truth).

## 0x08 Mr. Buttons — sting asset only
- No character intake. Sequencer sting/title-card layer using the governing line Geoffrey crowns in the Buttons chat (V4 in progress there; Dec 9 regen governs until then). XCF law: never flatten, merge-visible on copies only.

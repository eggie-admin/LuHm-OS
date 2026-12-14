# UE5 Cast Dev — Starter Packet (CROWNED / Merged — see status)

**Status (reconciled Dec 11, 2026):** this packet was crowned and merged to `main` in eggie-admin/LuHm-OS via PRs #609 (merge `128e2049`), #611 (merge `026fe181`), and #612 (merge `b6e5ecbb`). The PROPOSED/staging wording in the original docs below is the packet's pre-crown state, preserved as written; Docs/08 is the crown record and Docs/11 is the current reconciliation layer.

**Desk:** This chat (fb0ca755) — the GitHub + Unreal Engine 5 cast desk named Dec 11, 2026 ~04:00 EST, closing the orphaned lane flagged in `~/workspace/canon-snapshot-mask-gallery-2026-12-11.md` §6 and `~/workspace/current-milestone-dive-2026-12-11.md` §6/§1.
**Authority:** Geoffrey's order: "Fix the gaps. Full green professor approval to crowned cathedral cast goal."
**Lane:** PROPOSED / staging only. Nothing here is promoted, merged, or Crowned in `eggie-admin/LuHm-OS`. Promotion path is in `Docs/05-GITHUB-CROWN-PATH.md`.
**Doctrine:** Blender = kitchen, Unreal = stage. UE5 owns everything visual in production — Sequencer cutscenes, MetaHuman in place, Lumen / Nanite / Vulkan, Chaos physics, C++ + Blueprint shipped backend, Python editor-only glue. Godot 4 = donor stock / legacy only.
**Source law:** AI proposes. Policy authorizes. CI proves. Human promotes.

## Contents
- `Docs/01-CAST-ROSTER.md` — 9 characters, canon design source file for each, seal status, UE5 route, open gaps
- `Docs/02-UE5-PROJECT-STRUCTURE.md` — project layout, naming, import pipeline Blender→UE5, Sequencer / MetaHuman plan
- `Docs/03-LICENSING-OPEN-SOURCE.md` — GPL/CC alignment, Epic EULA boundary, donor-asset rights ladder
- `Docs/04-ENGINE-ACCESS-HARD-BLOCK.md` — **honest block: no UE5 on this VM, verified Dec 11**
- `Docs/05-GITHUB-CROWN-PATH.md` — how this packet reaches the repo without duplicating the snapshot desk's Blender promotion
- `Docs/06-SEQUENCER-STAGING-FIRST-MAP.md` — first map (bar skybox stage), Urd pilot sequence, music-first timing law, Aimin' Steady fork left unresolved on purpose
- `Docs/07-FOUR-SOURCES-AND-4X4-ALIGNMENT.md` — four sources of truth audit trail, 4×4 matrix / harness / naming / lane alignment
- `Tools/validate_roster.py` — fail-closed roster checker (run Dec 11: **8/9 sources present, Skuld blocked-at-design**)
- `Tools/BlenderExport/export_character.py` — Blender→FBX export tool, **smoke-tested headless Dec 11** on Blender 4.3.2 (test armature+mesh → `SK_SmokeTest.fbx`, 14 KB, in /tmp — a pipeline test, not a character)
- `cast-roster.json` — machine-readable roster (camelHump keys, hex-aligned IDs from zero per machine-layer law)
- `Kai9000/` — skeleton project tree (folders + `.uproject` stub only — **not a build, not cooked, never opened in UE5**)

## Coordination — do not duplicate
- **EBT chat (825e3f9e)** owns the Big Daddy Blender donor conversion (RE5 Chris Redfield donor). This desk consumes its output; it does not redo it.
- **Snapshot desk (42ad16f0)** owns canon reconciliation and is already executing the Blender workspace GitHub promotion tonight. This desk does not re-run that promotion — see Docs/05.
- **Mr. Buttons chat (55d3de57)** owns Buttons V4 and the governing-line eye-call. Buttons is rostered here as a branding/sting asset, not rebuilt here.

## Verified VM stack (Dec 11, this desk)
Blender 4.3.2 pinned (`~/workspace/bin/blender`), Python 3.12.3, FFmpeg 8.1.2, GIMP 3.2.8, NGINX 1.24, MariaDB 10.11 — all present. **Unreal Engine: absent. See Docs/04.**

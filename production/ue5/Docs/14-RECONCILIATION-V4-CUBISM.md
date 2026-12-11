# 14 — Reconciliation II — Master v4 Seal + Cubism Authorization — Dec 11, 2026

Events in the Aka lane (animated pinup sprite desk) after PR #615 merged; this doc reconciles the UE5 packet to them.

## 1. Master v4 — CROWNED and SEALED (Dec 11, 06:58 EST), supersedes v3
Geoffrey's eye-call: master v4 = v3 + bust enlarged to Mai Shiranui's King of Fighters proportions/presentation — "That's perfect," then the seal order. Sealed artifacts: canon master v4 PNG + `aka-canon-v4-divided-SEALED.psd` (14 layers verified; seal record on PR #608, commit dc93e8b7). All earlier masters/sheets in that lane are superseded. **Packet corrections in this PR:** Docs/01, Docs/09, `cast-roster.json` (v3 — Aka `extraSources` now points at the v4 master file, still test-checked), and `harness-view.html` (per Docs/12's update rule) now read v4 SEALED wherever they read v3.

## 2. Cubism block — authorization LIFTED, host fact remains (Dec 11, 07:02 EST)
Docs/11 listed "Cubism Editor install (his authorization)" as a hard red block. **Geoffrey authorized it** with full Professor approval. The authorization was spent on everything buildable off-Editor — the final rig package (PR #608, commit 3aeccfcc): sealed v4 PSD + `aka_idle.motion3.json` (Freyja c031's real .mtn curves parsed and retargeted, 13 tracks + authored bust spring at the spec's 1.6× gain + wing flutter; 16 curves, validated) + `aka.physics3.json` (6 settings) + `aka.model3.json` + parameter map.
**What remains is a host fact, not an authorization:** Cubism Editor is Windows/macOS-only, behind Live2D's account/agreement download flow; it cannot install or run on this Linux VM (no Wine, ~7 GB RAM). The `.moc3` export is therefore a one-sitting job on a Win/Mac cockpit host with everything already prepared. The block is reclassified: AUTHORIZATION = GRANTED · EXPORT HOST = PENDING (his cockpit).

## 3. Live2D runtime alignment — C# (Dec 11, 07:05 EST)
Live2D in this stack is aligned to **C#**: Aka's exported package (moc3 + model3/physics3/motion3) targets the **Cubism SDK for Unity** runtime. Recorded here because the UE5 packet references her Live2D lane: the Live2D model serves the Unity/C# surface, while her UE5 route (stylized skeletal mesh, Docs/09) is unchanged and separate.

## Block list after this reconciliation
1. UE5 engine — Epic sign-in/EULA on a GPU host. (Unchanged.)
2. Skuld design — his eye-call. (Unchanged.)
3. Doctrine seal promotion + CAST token — his literal acts. (Unchanged.)
4. Cubism `.moc3` export — authorization granted; needs a Win/Mac host sitting. (Changed by this doc.)
5. Freyja/Aoi `.pck` decode — partially advanced: Freyja's idle .mtn parsed as plain text and retargeted for Aka's package (sprite desk); the `.pck` decode for the remaining rig data stays open. (Narrowed by this doc.)

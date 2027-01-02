# 11 — Reconciliation — Dec 11, 2026 (post-crown, AMBER rectification run)

Ordered by Geoffrey, Dec 11, 05:36 EST: "Keep reconciling all amber and green milestones. Fix anything that hasn't been done yet. Only stop automatically on absolute hard red blocks."

## Fixed in this reconciliation
1. **Aka costume drift (the big one).** The merged packet (Docs/01, Docs/09, roster v1) carried the Cathedral black laced corset dress as Aka's costume. Geoffrey's later rulings supersede it:
   - Dec 11, 05:06 EST — costume design source is **Mai Shiranui's outfit, King of Fighters PS1**; the corset dress does NOT govern the costume; bust presentation follows Mai PS1 canon.
   - Dec 11, 05:10 EST — **master v3 CROWNED** (realistic Aka in the Mai outfit, black/red palette, rope obi, front panel) as the Cubism source master; filed at `cast-agents/mai-demux-2026-12-11/divided-art/canon-route/media-generation-aka-canon-master-v3-mai-outfit-0-bc86a83f-14ea-4049-bcd3-93a4ee19a8a5.png`.
   - Dec 11, 04:57 EST — the generated divided-art v1/v2 PSDs are NOT canon (scaffolding only).
   Docs/01, Docs/09, and `cast-roster.json` (now v2, with the master v3 path under Aka's `extraSources`, checked by the test suite) are corrected to match. Her UE5 route stays stylized/anime — the realistic master governs costume/identity reference, not the render line.
2. **Packet status wording.** README now carries the crowned/merged status (PRs #609/#611/#612, main head `b6e5ecbb` at reconciliation time) with the original PROPOSED wording preserved as pre-crown history. Roster `status` updated to match.
3. **Buttons animation doctrine (cross-desk note, recorded not actioned here).** Geoffrey's Dec 11, 04:29 critique in the Buttons lane: only the mouth animates; banner text, GLORIA line, and emblem plate stay static — whole-frame automated animation is not canon. Docs/09's Buttons sheet already routes all Buttons work to the Buttons chat; this note is recorded so the UE5 Sequencer sting plan (Docs/06) inherits the mouth-only rule when a sting is staged: sting plates static, mouth/viseme layer only.

## Verified unchanged (checked, not assumed)
- All other roster entries: no later ruling supersedes them. Big Daddy (Dec 11 sheet, GREEN eyes), Urd (sealed + MetaHuman spec), Belldandy (crowned), Aoi (sealed), Lum (face crowned, unsigned), Yume (eye-calls open), Skuld (no design).
- CI pattern on #612 matched #609/#611: 6/7 green, Workers Builds (Cloudflare) the known non-required failure.

## Absolute hard red blocks (the only stops, per the order)
1. **UE5 engine** — no engine on this VM; needs Geoffrey's Epic account/EULA on a GPU host. (His authorization/install class.)
2. **Skuld design** — his eye-call; no design exists to reconcile toward.
3. **Doctrine seal promotion + CAST token** — Crown acts requiring his literal acts (seal promotion; CAST line verbatim + toolchain pin).
4. **Cubism Editor install** (Aka Live2D lane) — his authorization, per the sprite desk's gate; noted here because it gates the Freyja rig work this packet references.
5. **Freyja/Aoi `.pck` decode** — not red, but open work in another lane; physics values stay labeled placeholder until it lands.

Everything not on that list in this lane has been fixed or is in this PR.

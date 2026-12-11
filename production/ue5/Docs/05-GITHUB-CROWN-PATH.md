# 05 — GitHub Alignment & Crown Path

## Current repo state (verified Dec 11 by this desk)
- Repo: `eggie-admin/LuHm-OS`, origin `https://github.com/eggie-admin/LuHm-OS.git`, local clone `~/workspace/luhm-clone/`.
- At this desk's first check, the clone was **no longer dirty-detached**: it sat on branch `reconcile/detached-head-mutations-2026-12-11` at `60ee5430` with a clean status. At the second check (~04:02 EST) it had already moved again — now on `production/blender-workspace-2026-12-11` at `93c5b762` ("production/blender: add Blender workspace README") — i.e. **the snapshot desk's reconciliation/promotion work is actively moving the clone tonight.** This desk verifies state read-only and does not touch the clone while that work is in flight.
- Note from another desk's completed package (MEMORY.md, Dec 11 03:58): the Aka/Mai demux package already went through this exact path — Drive folder verified + branch `lum/mai-demux-aka-2026-12-11` (`bf2804cf`) + draft PR #608, with email used only as one-time confirmation proof. That is the working template for this packet's promotion when its turn comes.
- Live `main` HEAD on record: Dec 1 PR #606 merge (`29831fe`). Doctrine seal remains `AMBER_PROPOSED_SEAL_OF_TRUTH`, promotion: false, Crown STOP — nothing in this packet changes that.

## Proposed destination for this packet (PROPOSED lane)
`production/ue5/` in LuHm-OS, containing:
- `Docs/` (this packet, Docs/01–05)
- `cast-roster.json`
- `Kai9000/Kai9000.uproject` stub + Content folder index (text pointers only)
- Blender export scripts when written

Binaries (`.blend`, textures, MetaHuman sources, cooked assets) do **not** go in the repo — Drive per canon hierarchy, repo carries the index. See Docs/03 §2/§4.

## Crown path (the only promotion route — no shortcuts)
1. This staging folder is reviewed by Geoffrey.
2. A named branch is cut in the clone (e.g. `proposed/ue5-cast-dev-starter`) — never a force-push, never a silent overwrite of `main`.
3. Packet files are copied in as one scoped commit set; nothing else in the clone is touched.
4. Draft PR opened → live verification (file list, roster JSON parses, no binaries, no secrets — secrets-never-in-SQL / secrets-never-in-repo law applies here too).
5. **Geoffrey merges.** AI proposes, human promotes. Until he merges, this packet is PROPOSED, and every doc in it says so.

## Coordination locks
- Do not run step 2–4 while the snapshot desk's Blender workspace promotion is in flight on the same clone — one promotion at a time per clone, to avoid branch/commit collisions. This desk's packet is staged *outside* the clone (`~/workspace/ue5-cast-dev-staging-2026-12-11/`) precisely so it can wait its turn without going stale in a dirty tree.
- EBT desk's Big Daddy donor output, when it lands, enters through this same path as a follow-up PR — not bundled into this starter PR.

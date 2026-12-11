# 04 — Engine Access — HARD BLOCK (named, not faked)

**Verified Dec 11, 2026, ~04:00 EST, by this desk on this VM:**

- `which UnrealEditor / unreal / UE5` — nothing. No binary on PATH.
- `/opt/*Unreal*`, `/usr/local/*Unreal*`, `~/Unreal*` — nothing exists.
- **There is no Unreal Engine on this VM, and there never has been.** This matches Main chat's Dec 10 plain statement of the same fact.
- VM resources measured: 4 vCPU (AMD EPYC), 7.8 GiB RAM total, no `nvidia-smi` / no GPU tooling present, 221 GiB free disk on `/home/hatch`.

## Why this is a hard block, not an install-it-now item
1. **Licensing/account:** UE5 installs through Epic Games Launcher or a GitHub-linked source build — both require Geoffrey's Epic account and EULA acceptance *by the account holder*. Lum does not accept Epic's EULA on his behalf, and no Epic credential is in the Secure Vault list.
2. **Footprint:** A usable UE5 editor install is on the order of 60–120 GB with prerequisites and derived data, and MetaHuman/Sequencer work wants a real GPU and substantially more RAM than this VM's 7.8 GiB. Installing it here would produce, at best, an editor that cannot do the cast work — a fake build.
3. **Canon host doctrine:** the Dec 4 architecture packet already settled this — the Raspberry Pi is kiosk/display only, *never* the Blender/Unreal host; UE5 belongs on a Linux GPU host (Geoffrey's basement cockpit / remote GPU machine), streamed via Pixel Streaming 2 / Weylus / Xpra. That streaming layer is research-only to date — never installed or test-streamed (snapshot §6).

## What this desk therefore did NOT do
- No `.uproject` was opened, cooked, or compiled. The `Kai9000.uproject` in this packet is a text descriptor stub marking the intended engine association — it proves nothing ran.
- No character was "built in UE5." All roster routes in Docs/01 are plans against verified canon files.
- No install was attempted, no Epic account was created, nothing was downloaded.

## Unblock path (Geoffrey's calls, in order)
1. Geoffrey signs in to Epic (his account, his EULA acceptance) on the intended GPU host — his basement cockpit machine or a rented GPU workstation, not this VM.
2. Install UE5 there (launcher binary or source build via his GitHub-linked Epic account); record the exact engine version in this packet — version pinning is canon law, same as Blender 4.3.2.
3. One supervised streaming test (Pixel Streaming 2 for the stage; Weylus/Xpra for the Blender cockpit) from that host to his tablet, result recorded — until it passes, "remote UE5" is described as *planned*, never *in place*.
4. Only then: this packet's skeleton becomes a real project on that host, and imports begin with Urd (most complete MetaHuman spec) as the pilot character.

**Status: HARD BLOCK — engine access. Everything else in this packet is unblocked and done.**

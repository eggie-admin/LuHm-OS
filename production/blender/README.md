# Blender Workspace — Pirate Daddy Film Studio (production/blender)
Prepared Dec 11, 2026 under Geoffrey's order to restore the canon stack. Promotion runs the Crown path (branch -> PR -> live verify -> Geoffrey merges). The local clone was reconciled Dec 11 (detached-HEAD mutation set preserved on `reconcile/detached-head-mutations-2026-12-11`); local main fast-forwarded to live main Dec 13.

## Hardening record — Dec 13, 2026 (to current doctrine & source of truth)
- Live main at hardening: `5c6c42a4` (PR #617 merged, Dec 11). This file's PR (#610) was rebased onto current main the same sitting.
- Execute trigger is **CAST** (Dec 13 law) — prepared work launches on "Cast," never "Go."
- Mr. Buttons FINAL crowned Dec 13, 22:17 EST on the cannoon-XCF line (ST. MISTER BUTTONS / ET GLORIA IIS, anchor in place, only the maw moves). A 3D Buttons rig (eyes/hat/maw/anchor, shape keys per audio track) was delivered Dec 13, 23:44 EST as a **candidate only — not crowned**; on Dec 14, 01:18 EST Geoffrey redirected that desk to a layer-by-layer rebuild from cat-skull/profile references. Blender work in this workspace serves that rebuild.
- UE5 cast packet is merged on main under `production/ue5/` (PRs #609–#617) — this workspace is its Blender-side companion: models are built/finished here, staged in Unreal.
- Streaming: Xpra verified working at localhost scope Dec 11 (Blender 4.3.2 GUI in-session); Weylus stylus blocked on this VM (no /dev/uinput); tablet end-to-end still pending one supervised attach. Do not describe remote Blender as fully in place.
- Dictation/typo guardrail (Dec 11): dictated garbles resolve against canon and are stated out loud; eye-calls (lettering/design crowns) are never auto-corrected.
- Email rule (Dec 11): email is confirmation proof only — one email per package that is both on Drive and in line with GitHub.

## Doctrine
- Blender = kitchen, Unreal = stage. Lum builds the TEMPLATE, Geoffrey finishes the fine art, Lum returns for commercial polish/branding. FFmpeg is the demux layer under the hood. GIMP used like Photoshop.
- Pinned Blender version: 4.3.2 (newest on record; ends the 4.2.3/4.2.9/4.3.2 drift)
- Binaries (.blend) ride Google Drive per canon hierarchy; this repo path carries scripts, indexes, and pointers.

## Canon stack (Dec 10 exam)
Linux, NGINX, MariaDB, Python, SQL, PowerDNS, Ubuntu Minimal Server target; FFmpeg; GIMP.

## Reconciliation — Dec 14, 2026 (canon loop to final green, Geoffrey's order)
- PR #610 (this workspace) merged Dec 13 as `0e97b880`. The render-stack package (provisioning script + measured findings) follows on the same Crown path.
- The Dec 11 verification below is a **dated historical record, not current state**: the apt-installed NGINX/MariaDB did not survive a later VM replacement (re-verified Dec 13, 23:36 EST — `nginx: command not found`). Workspace-persisted tooling (Blender 4.3.2, GIMP, FFmpeg) survived. Services are provisioned per host by `provision-ubuntu26.sh`, which is fail-closed on Ubuntu 26.04 LTS and on the Blender 4.3.2 pin, and now includes the PowerDNS the Dec 10 stack always named.
- Render law measured Dec 13: this VM is Blender prep (modeling, rigging, export), not a video render box — Cycles ≈7+ min/frame extrapolated, EEVEE headless blocked without a GPU. Production rendering belongs on the GPU host. Detail: `RENDER-STACK-2026-12-13.md`.

## VM stack verification — Dec 11, 2026, 03:16 EST (this VM) — HISTORICAL, see Dec 14 note above
- OS: Ubuntu 24.04.5 LTS (26 LTS is the target machine — this VM's OS is runtime-provided, hard block named to Geoffrey)
- Blender 4.3.2 — pinned, on workspace path (~/workspace/bin/blender)
- NGINX 1.24.0 — installed, running, HTTP 200 on localhost
- MariaDB 10.11.14 — installed, running, answers queries
- Python 3.12.3 / SQLite3 / FFmpeg 8.1.2 / GIMP 3.2.8 (AppImage, tools) / Git — present

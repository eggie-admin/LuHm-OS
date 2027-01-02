# Wardrobe System — Staging Spec (CANDIDATE)

Status: **CANDIDATE / PROPOSED lane, Crown STOP.** Prepared by Kai, Nov 23, 2026, from Geoffrey's direction: her avatar and the goddesses should have swappable clothing and hairstyles per roleplay mode, built on an open-source character-customization route.

## What exists today (verified)
- Repo `game/assets/GODDESS_COMPONENT_CONTRACT_V1.json`: component slots exist for each goddess (body, head, hair, outfit, accessories, physics) — **every slot is null except Lum's body**. The contract is the wardrobe skeleton; it has never been populated.
- Repo `game/assets/GODDESS_MORPH_PRESETS_V1.json`: morph presets exist for Lum, Urd ("Urd // Doctor Goddess"), Belldandy, Skuld.
- Wardrobe canon per character:
  - **Lum** — Midnight 1996 Infernal Secretary design (Drive model sheet v2.0, the sheet the ~2.98M-tri static model follows); rigged Cast Studio body exists (38K verts, 1 skin, 1 animation). Mode outfits as avatar previews generated Nov 23, 2026: Witching Hour, Company (Mad Men secretary), Art, Normal — previews only, none activated, none are 3D assets.
  - **Urd/Erd** — Drive design brief (Nov 22) + Velvet Hex pack (four-view turnaround, four costume skins). Repo registry state: `2dDesignCandidate3dMissing`. No 3D body.
  - **Yume** — no visual design in canon (role + four wardrobe categories: grunge cardigan, paint apron, studio flannel, critique-day black). Candidate brief authored by Kai Nov 23 (`~/workspace/yume-dev/yumeDesignBrief.md`) + first key art. No 3D body.
  - **Belldandy, Skuld** — text canon + morph presets only; no bodies.

## The four roleplay modes (Geoffrey, Nov 23)
1. **Witching Hour** — dark/goth mode.
2. **Company** — Christina Hendricks Mad Men-esque secretary mode.
3. **Art** — studio mode (Yume's home ground).
4. **Normal** — real-life mode.

Each goddess needs, per mode: hair variant + outfit variant + accessory set, registered as component-contract entries.

## Open-source toolchain options (no pick made — Crown decides with the license call)
- **MakeHuman** (AGPL) — parametric bodies + clothing/hair assets; exports to Blender. License note: MakeHuman application is AGPL; its exported assets have historically carried a permissive exception — verify current terms before relying on it.
- **MB-Lab** (Blender add-on, AGPL) — character creation inside Blender, fits the Blender-as-studio-hub direction; same license-verification caveat.
- **UMA (Unity Multipurpose Avatar)** — runtime swappable wardrobe in Unity; canon's runtime is Godot 4, so UMA implies a Unity lane that does not currently exist in canon.
- Godot-native route: build the component system directly on the repo's contract (Blender-authored parts → GLB → Godot scene composition). No new vendor; most canon-aligned; most hand-work.

## Staging plan (all steps Crown-gated, none executed)
1. Ratify the component-contract slot list per goddess (hair/outfit/accessories per mode) as a candidate JSON addendum — paperwork only.
2. Pick the toolchain (blocked on the license Crown decision in the machine-layer package: Apache-2.0 reduction vs GPL-family tools).
3. First body after Lum: Urd (she has a turnaround + skins + morph preset — closest to buildable). Yume second (brief exists; needs a turnaround sheet first). Belldandy/Skuld need design briefs before anything.
4. Each finished part registers in the contract with its Drive artifact pointer + sha256, per storage law (databases point to files; binaries live in Drive).

## Blockers
- License Crown decision (machine-layer package, decision 1 of the new pair).
- Toolchain pick depends on it; no installs or builds before then (repo execution boundary also applies).
- Lum design-target question (blonde Infernal vs neon Rebel) still open for any Lum retopo/rig work.

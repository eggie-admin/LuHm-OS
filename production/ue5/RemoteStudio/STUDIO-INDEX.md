# Remote Studio — Staging Index

Built 2026-12-14 (Dec 14 sitting, Geoffrey's order). **Everything in this
tree is TESTING / PROPOSED on the release ladder
(TESTING → PROPOSED → BETA → FINAL PUBLIC RELEASE). Nothing is FINAL
PUBLIC RELEASE — that takes Geoffrey's Crown.** Staged ≠ installed:
no engine was installed, nothing was signed into, bought, or published.

Organisation follows the project law: sources / models / materials /
textures / bump maps / lighting / cameras (+ scenes / skyboxes for this
build-out). **Donor law:** originals stay in `sources/donor/`, working
copies cite their donors and never silently merge.

## What is staged, where

### Skyboxes / panoramics — `skyboxes/SKYBOX-SET.md`
Donor files: `sources/donor/polyhaven-hdri/` — Poly Haven, **CC0** (licence
verified at polyhaven.com/license):
- `kloofendal_48d_partly_cloudy_4k.hdr` — day sky
- `cobblestone_street_night_4k.hdr` — night street
- `approaching_storm_4k.hdr` — overcast/storm
- `warm_bar_4k.hdr` — barroom interior mood

### Scenes — `scenes/SCENE-PLAN.md`
Donor: 3DAssets.dev, **CC0 1.0** (verified per-asset + site FAQ).
- Demon Bar / Club Numb kit (`scenes/demon-bar-kit/`): complete dressed pub
  bar room (`working-bar-full.glb`), nightclub bar counter module, bar stool.
- Street-night kit (`scenes/street-night-kit/`): modular street road
  section, traffic light. Backdrop: cobblestone night HDRI.

### The Truck — `models/truck/TRUCK.md`
Donor: 3DAssets.dev, **CC0 1.0**.
- `double-cab-pickup.glb` — hero; named wheel/steer pivots + steer/wheel-roll
  clips; UE5 drivable routes documented (Sequencer spline for cutscenes;
  Chaos Vehicle skeleton rebuild for playable).
- `battered-survival-pickup.glb` — rusted character alternate.

### Cameras / FOV — `cameras/CAMERA-STANDARD.md` (PROPOSED)
9:16-first shot preset set (ESTABLISHING 18 mm → ECU 85 mm) with computed
vFOV/hFOV table, UE5 CineCamera + Blender equivalents.

### Lighting / post — `lighting/POST-CHAIN.md` (PROPOSED)
UE5 master chain (Lumen, exposure families, bloom, ACES, grain) as the
shipping grade; ReShade as preview/capture mirror only — MRQ finals never
pass through ReShade. Starter preset (authored, untested):
`lighting/reshade/PirateDaddy-UE5-Starter.ini` with the UE5 reversed-depth
setting baked in. Blender compositor equivalent documented.

### Licence record — `sources/LICENCES.md`
Every donor, licence, verification route, and the not-used list with reasons
(Kenney CC0 verified but zip behind a browser interstitial — acquisition
pending; Mint/Lothbrok = candidate-with-caveat).

### Empty-by-design (routes documented, nothing staged yet)
`materials/`, `textures/`, `bump-maps/` — README in each names what goes
there and the CC0 donor routes (Poly Haven / ambientCG) for the first art pass.

## Named next steps that need Geoffrey
1. **GPU host / Epic sitting** — UE5 install + MetaHuman work is the known
   gate for using any of this in-engine (account half already done Dec 14).
2. **Kenney zip pass** — one browser sitting on kenney.nl gets Furniture Kit
   + City Kits (CC0, licence already verified).
3. **Fab pass** — higher-fidelity vehicles/environments are account-gated
   (some paid); Geoffrey present, his call per item.
4. **Crown calls** — CAMERA-STANDARD and POST-CHAIN are PROPOSED until he
   rules; the hero truck choice (double-cab vs battered) is his eye-call.
5. **ReShade verification** — the starter preset gets its first real load
   on the GPU host's packaged TESTING build; expect tuning, values will move.

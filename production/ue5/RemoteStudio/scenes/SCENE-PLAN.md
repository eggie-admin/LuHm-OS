# Starter Scenes — Plan & Kit Manifest — TESTING/PROPOSED

Two starter environments, kit-built from CC0 donors (3DAssets.dev; licence
record in `sources/LICENCES.md`). Working copies live in the kit folders
below and **cite their donors** — donor originals stay in `sources/donor/`.
Style note: the donor kits are clean stylised-realistic low-poly. They are
blocking/dressing stand-ins at PROPOSED stage, not the final art direction;
the realistic MetaHuman cast carries the realism, sets get art-passed later.

## Scene 1 — Demon Bar / Club Numb interior (`scenes/demon-bar-kit/`)
The house's recurring set (Lum's bar; the Wingman Cruise / Demon Bar beats).
- `working-bar-full.glb` — a complete dressed pub bar room (7.4 × 2.5 × 6.0 m):
  panelled counter run with return leg, four-bay back bar with bottle steps,
  mirror, glazed fridge, optic rail, lightbox, three tap fonts + hand pulls,
  under-bar steel, overhead glass rack, stools, booth + pedestal tables,
  pendant lights. This is the hero set piece — one import dresses the room.
- `bar-counter-module-nightclub.glb` — 1.5 m modular nightclub bar counter
  (ports both ends, builds any run length). The Club Numb variant piece:
  darker register, swap the pub counter for this when the scene is Numb.
- `backless-bar-stool.glb` — turned-leg bar stool, ×N instances along the bar.
- Lighting: `warm_bar_4k.hdr` (see skyboxes) for ambience; practicals from the
  pendant/lightbox positions; camera presets STAGE-WIDE and TWO-SHOT
  (see `cameras/CAMERA-STANDARD.md`).
- Still to source (next steps): stage/performance corner (riser + mic stand)
  for Aka's Demon Bar beats; neon signage is a house-made item (Buttons /
  Club Numb lettering is Geoffrey's art — never donor-substituted).

## Scene 2 — Street night exterior (`scenes/street-night-kit/`)
For Big Daddy arriving / driving beats and night exteriors.
- `street-road-section.glb` — 4 m modular street section (5 m carriageway,
  kerbs, 1.34 m pavements, 8 m kerb-to-kerb). Tile ×N for a block.
- `traffic-light.glb` — 3.35 m signal on cast base (aspects are painted, not
  emissive in the donor file — add emissive in-engine at build time).
- Backdrop + reflections: `cobblestone_street_night_4k.hdr`.
- The truck (see `models/truck/TRUCK.md`) is the hero vehicle on this street.
- Still to source: building facades for the street wall (Kenney City Kit
  Commercial/Roads are the clean CC0 route once the Kenney zip acquisition
  happens — see `sources/LICENCES.md`); sodium street lamp with emissive head
  exists in the same donor catalogue (Halloween Slasher Street set) as a
  named candidate for the next download pass.

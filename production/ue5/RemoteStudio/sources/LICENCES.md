# Licence Record — Remote Studio Donor Assets

Stage label for everything in this tree: **TESTING / PROPOSED** (release ladder:
TESTING → PROPOSED → BETA → FINAL PUBLIC RELEASE). Nothing here is FINAL.
Donor law: originals live under `sources/donor/` and are never silently merged
into studio builds; working copies elsewhere in the tree cite their donor here.

Verified 2026-12-14 by reading the licence at each source.

## Poly Haven — CC0 (verified at source)
- Licence page read directly: https://polyhaven.com/license — "Our assets are
  all licensed as CC0… You can use our assets for any purpose, including
  commercial work. You do not need to give credit… You can redistribute them."
- Caveat from the same page: CC0 covers the downloadable assets only, NOT
  Poly Haven logos, example renders, avatars, or site text. We hold assets only.
- Downloaded via the official public API (api.polyhaven.com) with an
  identifying User-Agent, per their API terms.
- Files (4K HDR): kloofendal_48d_partly_cloudy, cobblestone_street_night,
  approaching_storm, warm_bar → `sources/donor/polyhaven-hdri/`

## 3DAssets.dev — CC0 1.0 Universal (verified at source)
- Asset pages state per-asset "Licence: CC0 1.0 Universal" and the site FAQ
  (read on the double-cab pickup page): "Every model on 3DAssets.dev is
  released under CC0 1.0 Universal… use it in a paid game, an app, a film or a
  client project, modify it, redistribute it, and put nothing in the credits."
- Files → `sources/donor/3dassets-dev/`:
  double-cab-pickup.glb, battered-survival-pickup.glb, working-bar-full.glb,
  bar-counter-module-nightclub.glb, backless-bar-stool.glb,
  street-road-section.glb, traffic-light.glb

## Kenney (kenney.nl) — CC0, verified at source, NOT downloaded
- Furniture Kit page (kenney.nl/assets/furniture-kit) carries the CC0 badge,
  140 assets. The zip itself sits behind Kenney's donation/download
  interstitial, which does not resolve to a direct file from this bench.
- Status: **candidate, clean licence, acquisition pending** — a human pass
  through kenney.nl (or the itch.io page) in a browser gets the zips in one
  sitting. Kits wanted: Furniture Kit, City Kit (Roads), City Kit (Commercial).

## Not used (licence/routing reasons)
- Mint.gg pickup library — claims CC0, but models are AI-generated in-browser
  with sign-in to keep/download; unverified per-file licence text on this pass.
  Candidate-with-caveat only; the 3DAssets.dev trucks cover the need.
- Lothbrok Labs "Low Poly Vehicles" (itch.io) — free, but terms say "do not
  resell or redistribute the assets themselves"; usable in projects, not a
  clean donor for a redistributable studio tree. Candidate-with-caveat.

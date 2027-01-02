# Big Daddy's Truck — TESTING/PROPOSED

Donor: 3DAssets.dev (CC0 1.0, verified — `sources/LICENCES.md`).
Working copies in this folder; donor originals in `sources/donor/3dassets-dev/`.
Canon: the Aimin' Steady composition is 3 characters + the truck; Big Daddy
drives. Both trucks are unbranded original designs, blank plates, metre scale.

## The two staged trucks
1. **`double-cab-pickup.glb` — the hero (PROPOSED lead).**
   Double cab, 5 seats, drop tailgate. 2.08 × 1.81 × 5.39 m, 30.4k tris,
   realistic road palette, tinted glazing, emissive lamp surfaces.
   **Why this one:** it ships with named wheel/door pivots and rigid
   node-transform clips (steer, wheel-roll, door-open/close, bonnet,
   tailgate) — the wheels and steering are separate nodes on their own
   pivots, which is exactly what a UE5 vehicle setup wants.
   Pivots (donor spec, metres, +Z forward): wheel-fl (-0.80, 0.37, 1.61),
   wheel-fr (0.80, 0.37, 1.61), wheel-rl (-0.80, 0.37, -1.61),
   wheel-rr (0.80, 0.37, -1.61); steering pivot (0.40, 0.84, 0.52).
2. **`battered-survival-pickup.glb` — the character alternate.**
   Rusted survival pickup, 5.12 m, planked bed with spare wheel + fuel drum,
   roof floodlight bar, whip aerial. Doors hinge, wheels roll. The
   seen-some-things truck; right for Miserable-adjacent or flashback beats.

## Making it drivable in UE5 (build route, not yet built)
- Import the GLB via UE5's built-in glTF importer (converts to UE axes/scale).
- **Cutscene driving (the house's main use):** no physics needed — animate the
  vehicle along a spline/Sequencer track, spin wheels with the donor's
  wheel-roll clip or a simple rotation curve matched to ground speed
  (v = ω × r, r = 0.37 m), steer clip on the front wheels for corners.
  This covers Aimin' Steady-style shots.
- **Playable driving (if/when a scene needs it):** rebuild as a Chaos Vehicle:
  the donor has no skeleton, so either (a) create a minimal vehicle skeleton
  in Blender (root + 4 wheel bones at the pivot coordinates above) and skin
  the wheel meshes to it, then a Chaos Wheeled Vehicle Movement Component
  with 4 wheel setups (front axle steered/driven per the bit's needs); or
  (b) keep the body as a static-mesh hierarchy (body + 4 wheel meshes as
  child components) and drive it with the Simple Wheeled Vehicle / manual
  transform + procedural wheel spin/steer — lighter, fine for on-rails work.
  Route (a) is the canon-grade one; route (b) is the TESTING shortcut.
- Collision: donor ships none. Add a simple box collision on the body in UE5;
  wheel collision comes with the Chaos setup in route (a).

## Named next steps (need Geoffrey / a browser pass)
- **Fab (UE marketplace)** carries higher-fidelity drivable vehicles, but
  downloads there are account-gated and often paid — nothing touched.
  A Fab pass is a Geoffrey-present step.
- Sketchfab vehicle models with real rigs are mostly restricted-licence or
  account-gated downloads — candidates only, none taken.

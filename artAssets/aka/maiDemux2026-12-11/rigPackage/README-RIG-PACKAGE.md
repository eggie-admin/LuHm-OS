# AKA RIG PACKAGE — Final Build Package (2026-12-11)

Authorization: Geoffrey, full Professor approval, 2026-12-11 07:02 EST ("authorized full professor approval get the final").

## What is IN this package (all built and verified)
1. `aka-canon-v4-divided-SEALED.psd` — the sealed divided art (14 layers), Cubism source.
2. `motions/aka_idle.motion3.json` — **real Freyja c031 idle curves, retargeted.** Parsed from the actual text .mtn (180 frames @30fps, 6.0 s loop): 13 Freyja tracks mapped to Aka parameters (AngleX from FACE_ROTATE_X, Breath from BODY_UPPER_Y 14–20 band, eye blink cycles, hair/tail/dress lag tracks), PLUS 3 authored tracks Freyja never had: `ParamBustY` / `ParamBustX` (spring-simulated on Freyja's CENTER_Y driver — measured result: bust peak 0.587 vs driver peak 0.367 = the spec's 1.6× gain, underdamped ζ≈0.22 settle) and `ParamWingFlutter` (spec lag ~0.3 cycle). 16 curves total, JSON validated.
3. `aka.physics3.json` — 6 physics settings authored per the tween spec: Bust (heavy, slow settle), HairFront, HairBack, Wing (fluttery), Tail (lazy), Tassels. JSON validated.
4. `aka.model3.json` — runtime manifest wiring moc/textures/physics/idle motion + blink/lipsync groups. JSON validated.
5. `PARAMETER-MAP.md` — every parameter: ID, range, source (Freyja track or authored), and which sealed PSD layer it drives.
6. Converter scripts (`convert_freyja_idle.py`, `build_physics_model.py`) — the retarget is reproducible, not hand-waved.

## The one step that does not exist yet — stated plainly
`aka.moc3` (the compiled mesh/deformer binary) can only be exported by **Live2D Cubism Editor**, which is **Windows/macOS only**. This bench is a Linux VM (no Wine, 7 GB RAM): the Editor physically cannot install or run here, authorization or not — Geoffrey's authorization is accepted and spent on everything above. The Editor download itself also sits behind Live2D's own site agreement/account flow, so there is no clean direct installer file to stage from here.

## The final session (one sitting, on any Windows/Mac host — e.g. the basement cockpit)
1. Install Cubism Editor (free version suffices) from live2d.com, sign in with Geoffrey's account.
2. Open `aka-canon-v4-divided-SEALED.psd` → auto-assign ArtMeshes → apply PARAMETER-MAP deformers.
3. Import `aka.physics3.json` and `motions/aka_idle.motion3.json` (both drop-in Cubism formats).
4. Export `aka.moc3` + texture atlas → drop beside `aka.model3.json` → the model is live and importable to the harness as Aka's own model.

Everything after step 1 is prepared; nothing else needs inventing.

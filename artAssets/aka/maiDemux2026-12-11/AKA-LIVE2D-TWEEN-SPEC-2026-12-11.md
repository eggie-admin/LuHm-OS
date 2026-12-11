# AKA — LIVE2D TWEEN / PHYSICS SPEC (for System Harness avatar editor)
Status: SPEC ONLY, Dec 11, 2026 — no Aka .moc3 rig exists yet. Harness Live2D tab (Nov 25) runs treatments over the single Lum rig; per-character rigs wait on actual model files.

## Why the current clips have no bust bounce (honest mechanism)
- The chat avatar video is a system-generated motion variant from a still — no choreography / parameter control (Dec 7 harness limit, on record).
- The sprite loop is 6 discrete generated frames, sliced and assembled — no separated bust drawable exists to move independently, so the bust can only move with the whole torso.
- Freyja c031 (rigging donor) has NO bust parameter and NO physics file — inventory Dec 5: both packs decoded, 3 motions at 30fps (idle 180f/6s, attack 60f, hit 46f), 33 parameters, torso a single drawable. Her soft feel is hand-keyed secondary motion in the .mtn curves, body/hair/skirt on OFFSET PHASES.

## Authored-new bust physics (Freyja offset-phase method, applied to Aka)
Separate the bust as its own drawable group at rig build, then:
- ParamBreath (0..1, ~0.25 Hz sine) — torso base motion, amplitude small
- ParamBustBounceY — bust follows ParamBreath + body motion with a PHASE LAG (~0.12–0.18 of cycle behind torso) and amplitude ~1.6x torso, with a soft overshoot/settle (spring: underdamped, 2 visible oscillations max, outfit always holds — near-spill doctrine)
- ParamBustBounceX — half amplitude of Y, opposite phase sign for the sway component
- ParamHairSway — follows head/body, lag ~0.2 cycle, larger amplitude at tips
- ParamWingHipL/R — flutter, lag ~0.3 cycle, small amplitude, alternating
- ParamTailSway — slowest lag ~0.35 cycle
- ParamAngleX/Y, ParamBodyAngleX — pointer/head tracking per harness contract
Idle motion source: Freyja idle .mtn curves (180f, 6s, 33 params) re-targeted, with the bust curves authored new on the offset-phase pattern above.

## Gates to a real rig (in order)
1. Divided PSD art for Aka in the Dec 11 anchor design (bust, torso, hair front/back, wings, tail as separate drawables) — NOT yet produced; current art is flat composites.
2. Cubism Editor — not installed on this bench (on record Dec 5).
3. Rig build + .moc3 export, then harness import as her own model (not a Lum-rig treatment).
Bridge until then: ffmpeg minterpolate tweened loops (v2 done) — interpolation, NOT a rig, never presented as one.

# Studio Camera Standard — FOV & Shot Presets — PROPOSED

Status: studio default, **PROPOSED** until Geoffrey rules otherwise.
Format law (house): **9:16 first** (1080×1920); YouTube is the 16:9 exception
(1920×1080). Focal lengths are 35 mm full-frame equivalents; vertical FOV is
the controlling number in 9:16, horizontal in 16:9.

## FOV reference (computed, full-frame)
| Focal | vFOV | hFOV @ 9:16 | hFOV @ 16:9 |
|---|---|---|---|
| 18 mm | 67.4° | 41.1° | 99.7° |
| 24 mm | 53.1° | 31.4° | 83.3° |
| 35 mm | 37.8° | 21.8° | 62.7° |
| 50 mm | 27.0° | 15.4° | 46.2° |
| 85 mm | 16.1° | 9.1° | 28.2° |

## Shot presets (the studio set)
| Preset | Focal | Use |
|---|---|---|
| ESTABLISHING | 18 mm | Street/block reveals, full stage geography, truck arrivals |
| STAGE-WIDE | 24 mm | Full bar/stage, group compositions, Aimin' Steady 3-character + truck frame |
| TWO-SHOT | 35 mm | Dialogue pairs, bar-counter conversations, wingman setups |
| DRIVING-EXT | 24 mm | Chase/lead tracking on the truck, road pieces |
| DRIVING-INT | 35 mm | In-cab two-shot (Big Daddy + passenger), dash framing |
| CLOSE-UP | 50 mm | Single-face dialogue, reaction beats |
| ECU | 85 mm | Eyes/hands/props, Buttons emblem details, inserts |

## UE5 CineCamera setup
- Filmback: for 9:16 work set the camera's filmback/aspect to the vertical
  frame (or shoot 16:9 and crop in Sequencer render settings — the standard
  protects the vertical: **frame for 9:16 in camera**, use the focal table's
  vFOV as the check).
- Set Focal Length per preset; aperture f/2.8 default for dialogue
  (f/4 stage-wide), focus distance pulled to the speaking actor.
- Sequencer: one CineCamera per preset name (Cam_STAGE-WIDE etc.) in the
  level's camera rig folder so Call-the-Actor scenes inherit the set.

## Blender equivalents
- Same focal lengths (Blender camera, sensor fit AUTO, 36 mm sensor width;
  set render resolution 1080×1920 for 9:16 — Blender derives vFOV from the
  frame, matching the table).
- Clip start 0.1 m / end 100 m for interiors; 1000 m for street exteriors.
- Preset cameras are staged as named camera objects when a scene is built;
  this doc is the source of truth for their values.

## Rules
- Never stretch FOV to "make it fit" — move the camera or change preset.
- Driving shots: keep the horizon level; FOV changes mid-shot only as a
  deliberate dolly-zoom (Geoffrey's eye-call).

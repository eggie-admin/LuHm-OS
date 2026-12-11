# Aka — Cubism Parameter Map

| Parameter ID | Range | Source | Drives (sealed PSD layer) |
|---|---|---|---|
| ParamAngleX | −30…30 | Freyja PARAM_FACE_ROTATE_X (direct) | HeadBald + HornsFrontHair (head turn) |
| ParamAngleY | −30…30 | authored in Editor (head nod) | HeadBald |
| ParamBodyAngleY | −10…10 | Freyja PARAM_CENTER_Y ÷3 | TorsoBase, BustTopKeyhole (ride) |
| ParamBodyAngleZ | −10…10 | Freyja PARAM_BODY_ROLL_X ÷3 | whole body roll |
| ParamBodyAngleX | −10…10 | authored in Editor | TorsoBase |
| ParamBreath | 0…1 | Freyja PARAM_BODY_UPPER_Y (14…20 → 0…1) | TorsoBase, BustTopKeyhole |
| ParamBustY | −1…1 | AUTHORED — spring on Freyja CENTER_Y driver, 1.6× gain, ζ≈0.22 | **BustTopKeyhole** (the bounce) |
| ParamBustX | −1…1 | AUTHORED — spring on Freyja BODY_ROLL_X, 0.5 gain | **BustTopKeyhole** (side sway) |
| ParamEyeOpenL/R | 0…1 | Freyja PARAM_EYE_OPEN_L/R (−30…0 → 0…1) | HeadBald (lids — split in Editor) |
| ParamMouthForm | −1…1 | Freyja PARAM_MOUTH ÷30 | HeadBald (mouth — split in Editor) |
| ParamMouthOpenY | 0…1 | authored in Editor (jaw hinge doctrine) | HeadBald |
| ParamHairFront | −1…1 | Freyja PARAM_HAIR_FRONT | HornsFrontHair (fringe) |
| ParamHairBack | −1…1 | Freyja PARAM_HAIR_BACK | HairBack |
| ParamHairSide | −1…1 | Freyja PARAM_HAIR_SIDE_L | HornsFrontHair (side locks) |
| ParamTailSwayX | −1…1 | Freyja PARAM_TAIL_X | Tail |
| ParamTailSwayY | −1…1 | Freyja PARAM_TAIL_Y | Tail |
| ParamWingFlutter | −1…1 | AUTHORED — breath-rate sine, 0.3-cycle lag + Freyja TAIL_Y blend | WingHipSingle |
| ParamDressSway | −1…1 | Freyja PARAM_SKIRT_X | DressSkirtBody + FrontPanel |
| ParamTasselSway | −1…1 | physics output only | RopeObi tassels, horn tassels |

Physics (aka.physics3.json): Bust ← ParamBodyAngleY · HairFront/HairBack ← ParamAngleX · Wing ← ParamBodyAngleY · Tail ← ParamBodyAngleX · Tassels ← ParamAngleX.
Motion (aka_idle.motion3.json): Freyja idle retarget (13 tracks) + authored BustY/BustX/WingFlutter.

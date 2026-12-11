# 02 — UE5 Project Structure Plan

Project name: **Kai9000** (working title Project Premonition for the game direction). One project, one cast — no per-character projects.

## Target engine configuration (canon, Dec 3–10)
- Unreal Engine 5, Vulkan renderer, Lumen global illumination, Nanite virtualized geometry
- Sequencer = cutscene tool; MetaHuman in place for the realistic-line humans/goddesses + Big Daddy
- Electra = video inside the streamed stage; Pixel Streaming 2, LAN-only, for the stage view
- Shipped backend: C++ with Blueprint. Python = editor-only glue (import, rig checks, batch tools). Verse is Fortnite-only — not used. C# is not native to UE5 — not used.
- Physics: Chaos (not PhysX)
- Blender 4.3.2 (pinned) = kitchen: modeling, rig finishing, masking/commercial polish prep. FFmpeg demuxes all video sources to frames before generation/rebuild steps.

## Tree (skeleton created in this packet under `Kai9000/`)
```
Kai9000/
  Kai9000.uproject            # stub descriptor only — see Docs/04
  Config/                     # (created on first real editor launch, on a UE5 machine)
  Content/
    Characters/
      Lum/  Urd/  Belldandy/  Skuld/  Yume/  Aka/  Aoi/  BigDaddy/  MrButtons/
        Mesh/        # SK_ skeletal mesh, SM_ static
        Materials/   # MI_ instances off one master per surface family
        Textures/    # T_ diffuse/normal/roughness, 600 PPI master law degrades DOWN, never upscale
        Animations/  # A_ / ABP_ animation blueprints
        Rig/         # Control Rig assets, IK
    Sequences/       # LS_ Level Sequences — one per production piece, music-first timing
    Maps/            # L_ staging maps; first map = 3D stage skybox bar scene (Aimin' Steady desk canon)
    Materials/       # shared masters
    Audio/           # stems only for timing reference; commercial tracks are NEVER baked/committed — married in-app / licensed at publish per house law
  Source/Kai9000/    # C++ module (created by editor on a UE5 machine)
Tools/
  BlenderExport/     # Python export scripts: .blend -> FBX/glTF with canon naming, unit/scale check
Docs/                # this packet, promoted alongside
```

## Naming (machine-layer law)
- Files/assets on disk and in transport: kebab-case. Code identifiers: camelHump. States: DRAGONTAIL.
- Character folders use the canonical names above exactly (Aka/Aoi, not RedOni/BlueOni — colors are identity in dialogue, names are identity in files).

## Import pipeline (per character, in order)
1. Canon sheet check — design source from Docs/01 must be the governing file; drifted renders are rejected at intake.
2. Blender template build (Lum) → Geoffrey fine-art finish → polish pass.
3. Export via `Tools/BlenderExport` — FBX for skeletal, glTF where it serves; scale/axis verified against a 185 cm Big Daddy reference (6′1″ canon height).
4. Import to `Content/Characters/<Name>/` on a UE5 machine; MetaHuman characters instead start from MetaHuman Creator and receive the custom face/head from the Blender pass.
5. Control Rig + face/hand articulation density pass (canon focus: face and hands break models, not texture/lighting).
6. Sequencer staging: static pre-rendered plates / skybox where canon calls for them; models as the live layer.
7. Music-first timing: tempo/beat grid locked before cuts; title cards last.

## Lanes
- TESTING (private): all new character work starts here.
- PROPOSED (invite-only, Geoffrey approves every commit): this packet's destination in the repo.
- BETA (locked, data collection): Aka's lane affinity.
- LTS (public, "the lane we don't fuck with"): nothing lands here without a full Crown promotion.

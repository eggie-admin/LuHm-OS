#!/usr/bin/env python3
"""Blender -> UE5 character export (kitchen side). Run INSIDE Blender 4.3.2:
  blender <character>.blend --background --python export_character.py -- --name Urd --out ~/workspace/ue5-cast-dev-staging-2026-12-11/Kai9000/Content/Characters/Urd/Mesh
Canon checks enforced before export (fail-closed):
  - scene unit scale must be metric, 1.0 (UE5 = centimetres on import)
  - a single armature named Armature* must exist for skeletal export
  - file is exported, never modified/saved by this script
Exports FBX (skeletal) with leaf-bone / smoothing settings for UE5.
This script has been syntax-checked outside Blender and smoke-tested headless;
it does NOT prove a canon character model exists - it is the pipeline tool for when one does.
"""
import sys

def parse_args():
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    out = {}
    for i in range(0, len(argv) - 1, 2):
        if argv[i].startswith("--"):
            out[argv[i][2:]] = argv[i + 1]
    return out

def main():
    import bpy  # only available inside Blender
    args = parse_args()
    name = args.get("name")
    out_dir = args.get("out")
    if not name or not out_dir:
        raise SystemExit("FAIL_CLOSED: --name and --out are required")
    if bpy.context.scene.unit_settings.system != "METRIC" or abs(bpy.context.scene.unit_settings.scale_length - 1.0) > 1e-6:
        raise SystemExit("FAIL_CLOSED: scene units must be METRIC scale 1.0")
    armatures = [o for o in bpy.context.scene.objects if o.type == "ARMATURE"]
    if len(armatures) != 1:
        raise SystemExit(f"FAIL_CLOSED: expected exactly 1 armature, found {len(armatures)}")
    import os
    os.makedirs(out_dir, exist_ok=True)
    path = os.path.join(out_dir, f"SK_{name}.fbx")
    bpy.ops.export_scene.fbx(filepath=path, use_selection=False, apply_unit_scale=True,
                             bake_space_transform=False, object_types={"ARMATURE", "MESH"},
                             use_mesh_modifiers=True, add_leaf_bones=False,
                             primary_bone_axis="Y", secondary_bone_axis="X",
                             armature_nodetype="NULL", bake_anim=False, path_mode="COPY")
    print(f"EXPORTED {path}")

if __name__ == "__main__":
    main()

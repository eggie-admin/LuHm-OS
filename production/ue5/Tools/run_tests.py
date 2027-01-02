#!/usr/bin/env python3
"""UE5 cast packet test suite. Fail-closed: any FAIL exits 1.
Tests:
  T1 roster JSON parses; hexIds are sequential from 0x00; 9 characters.
  T2 every non-null designSource exists on disk; Skuld is the ONLY null (blocked-at-design by canon).
  T3 Kai9000.uproject parses and carries the stub warning (never opened in UE5).
  T4 Blender export script, headless on Blender 4.3.2:
     T4a happy path (metric 1.0, 1 armature, 1 mesh) -> FBX exported
     T4b no armature -> FAIL_CLOSED, no FBX
     T4c two armatures -> FAIL_CLOSED, no FBX
     T4d wrong unit scale -> FAIL_CLOSED, no FBX
Usage: python3 Tools/run_tests.py [--workspace ~/workspace] [--blender ~/workspace/bin/blender]
"""
import json, subprocess, sys, tempfile
from pathlib import Path

WS = Path.home() / "workspace"
BLENDER = WS / "bin" / "blender"
if "--workspace" in sys.argv:
    WS = Path(sys.argv[sys.argv.index("--workspace") + 1]).expanduser()
    BLENDER = WS / "bin" / "blender"
if "--blender" in sys.argv:
    BLENDER = Path(sys.argv[sys.argv.index("--blender") + 1]).expanduser()
PACKET = Path(__file__).resolve().parent.parent
EXPORT = PACKET / "Tools" / "BlenderExport" / "export_character.py"
results = []

def report(tid, ok, detail=""):
    results.append((tid, ok))
    print(f"{'PASS' if ok else 'FAIL'}  {tid}  {detail}")

GEN = """
import bpy, sys
mode = sys.argv[sys.argv.index('--')+1] if '--' in sys.argv else 'happy'
out = sys.argv[sys.argv.index('--')+2]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.scene.unit_settings.system = 'METRIC'
bpy.context.scene.unit_settings.scale_length = 0.01 if mode == 'badunits' else 1.0
bpy.ops.mesh.primitive_cube_add(size=1.8, location=(0,0,0.9))
mesh = bpy.context.active_object
if mode != 'noarm':
    bpy.ops.object.armature_add(location=(0,0,0))
    arm = bpy.context.active_object
    bpy.context.view_layer.objects.active = mesh
    mesh.select_set(True); arm.select_set(True)
    bpy.ops.object.parent_set(type='ARMATURE')
if mode == 'twoarm':
    bpy.ops.object.armature_add(location=(1,0,0))
bpy.ops.wm.save_as_mainfile(filepath=out)
"""

def run_case(tmp, mode, expect_ok):
    blend = tmp / f"{mode}.blend"
    gen = subprocess.run([str(BLENDER), "--background", "--python-expr", GEN, "--", mode, str(blend)],
                         capture_output=True, text=True, timeout=300)
    if not blend.exists():
        return False, f"generator failed: {gen.stdout[-200:]} {gen.stderr[-200:]}"
    outdir = tmp / f"out_{mode}"
    r = subprocess.run([str(BLENDER), str(blend), "--background", "--python", str(EXPORT),
                        "--", "--name", "Test", "--out", str(outdir)],
                       capture_output=True, text=True, timeout=300)
    fbx = outdir / "SK_Test.fbx"
    if expect_ok:
        return fbx.exists(), "FBX exported" if fbx.exists() else f"no FBX: {r.stdout[-200:]}"
    ok = (not fbx.exists()) and ("FAIL_CLOSED" in r.stdout + r.stderr)
    return ok, "rejected fail-closed" if ok else f"NOT rejected: fbx={fbx.exists()} out={r.stdout[-200:]}"

def main():
    roster = json.loads((PACKET / "cast-roster.json").read_text())
    chars = roster["characters"]
    ids_ok = len(chars) == 9 and all(c["hexId"] == f"0x{i:02x}" for i, c in enumerate(chars))
    report("T1 roster structure", ids_ok, f"{len(chars)} characters, hexIds 0x00-0x08")

    missing, nulls = [], []
    for c in chars:
        if c.get("designSource") is None:
            nulls.append(c["name"])
        elif not (WS / c["designSource"]).exists():
            missing.append(c["name"])
        for extra in c.get("extraSources", []):
            if not (WS / extra).exists():
                missing.append(f"{c['name']}:extra:{extra}")
    report("T2 design sources", not missing and nulls == ["Skuld"],
           f"missing={missing or 'none'}, design-blocked={nulls}")

    up = json.loads((PACKET / "Kai9000" / "Kai9000.uproject").read_text())
    report("T3 uproject stub honesty", "STUB" in up.get("EngineAssociation", "") and "never been opened" in up.get("Description", ""),
           "stub warning present")

    if not BLENDER.exists():
        report("T4 blender export", False, f"blender not found at {BLENDER}")
    else:
        with tempfile.TemporaryDirectory() as td:
            tmp = Path(td)
            for mode, exp, tid in [("happy", True, "T4a happy path"), ("noarm", False, "T4b no armature"),
                                   ("twoarm", False, "T4c two armatures"), ("badunits", False, "T4d bad units")]:
                ok, detail = run_case(tmp, mode, exp)
                report(tid, ok, detail)

    failed = [t for t, ok in results if not ok]
    print(f"\n{len(results) - len(failed)}/{len(results)} passed" + (f"  FAILED: {failed}" if failed else ""))
    return 1 if failed else 0

if __name__ == "__main__":
    raise SystemExit(main())

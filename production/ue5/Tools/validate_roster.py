#!/usr/bin/env python3
"""Validate cast-roster.json against the workspace on disk.
Fail-closed: unknown / missing = reported, never silently GREEN.
Usage: python3 Tools/validate_roster.py [--workspace ~/workspace]
"""
import json, sys
from pathlib import Path

def main():
    ws = Path.home() / "workspace"
    if "--workspace" in sys.argv:
        ws = Path(sys.argv[sys.argv.index("--workspace") + 1]).expanduser()
    packet = Path(__file__).resolve().parent.parent
    roster = json.loads((packet / "cast-roster.json").read_text())
    print(f"rosterVersion {roster['rosterVersion']}  status {roster['status']}  engineAccess {roster['engineAccess']}")
    blocked = ready = 0
    for c in roster["characters"]:
        src = c.get("designSource")
        if not src:
            print(f"{c['hexId']} {c['name']:10s} BLOCKED-AT-DESIGN  seal={c['sealStatus']}")
            blocked += 1
            continue
        exists = (ws / src).exists()
        print(f"{c['hexId']} {c['name']:10s} {'SOURCE-OK ' if exists else 'SOURCE-MISSING'}  {src}  seal={c['sealStatus']}")
        ready += 1 if exists else 0
    print(f"\nSources present: {ready}/{len(roster['characters'])}  design-blocked: {blocked}")
    print("Overall: AMBER_PROPOSED - engine hard block stands (Docs/04); no character is UE5-built.")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())

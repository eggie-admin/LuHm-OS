# Render Stack — measured findings (Dec 13, 2026, snapshot desk)

## Target spec (Geoffrey's law)
Ubuntu 26 LTS Minimal Server + NGINX + MariaDB + Python + SQL + PowerDNS + Blender + GIMP + FFmpeg.
Provisioning script: `provision-ubuntu26.sh` (this folder).

## Reconciliation — Dec 14, 2026 (canon loop, Geoffrey's order)
Gaps found in the Dec 13 draft of this package and closed:
1. **PowerDNS was named in the spec but missing from the script.** Now installed (`pdns-server` + SQLite backend) and enabled with the other services.
2. **Blender pin was ambiguous** — the script installed the distro package while calling 4.3.2 "pinned." Now fail-closed: Blender 4.3.2 installs only from a staged tarball (`/srv/luhm-installers/` or `BLENDER_TARBALL`), symlinked as the system `blender`, and the script exits unless the version readback is exactly 4.3.2.
3. **Wrong-OS provisioning could have passed silently.** The script now hard-stops on anything that is not Ubuntu 26.04 LTS — unknown never becomes green.
4. **The workspace README's Dec 11 stack section read as current.** It is a dated verification record; the Dec 14 note in the README states plainly that those apt services did not survive the later VM replacement.
5. **The README's Buttons line was stale** — the 3D rig is a delivered *candidate*, not crowned, and Geoffrey redirected that desk (Dec 14, 01:18 EST) to a layer-by-layer rebuild from cat-skull/profile references. README corrected.

What is NOT closed by this package, by design: physically provisioning a real Ubuntu 26.04 GPU host and rendering production video on it. Those are host steps, not documentation gaps — the script above is the exact instrument for the first, and the render measurements below govern the second.

## This VM — honest state, re-verified Dec 13, 23:36 EST
- OS: Ubuntu 24.04.5 LTS. **26 LTS cannot be installed from inside** — the OS is runtime-provided (hard block, named Dec 11, still standing). 26 LTS Minimal Server is the spec for the real host (cockpit / cloud box).
- Persisting tools (under ~/workspace, survive VM replacement): Blender 4.3.2 (pinned), GIMP 3.2.8 AppImage, FFmpeg 8.1.2, Python 3.12.3, Git.
- **Gone since Dec 11:** NGINX and MariaDB were apt-installed Dec 11 and did not survive a VM replacement (verified tonight: `nginx: command not found`). Lesson recorded: services must be re-provisioned per host via the script above; only ~/workspace tooling is durable here.

## Blender video render — measured on this VM (Dec 13, 23:29–23:36 EST)
Test: factory default scene, frame 1, headless.
- Cycles (CPU, 64 samples): reached sample 25/64 at ~2:55 elapsed; killed at the 240 s timeout with no frame written. Extrapolated ≈ 7+ min/frame at default settings → a 10 s / 30 fps clip ≈ 300 frames ≈ 35+ hours. **This VM is not a video render box.**
- EEVEE Next: EGL_BAD_MATCH errors (no GL surface on this headless, GPU-less VM); fell back to the same slow path, no frame in 120 s.
- Doctrine that follows: this VM does Blender *prep* (modeling, rigging, FBX export, scripts — the kitchen's paperwork). Rendered video belongs on a GPU host. EEVEE is Blender's real-time engine (the Lumen-role in this stack) and needs a GPU to be real-time; Cycles finals likewise. FFmpeg remains the demux/encode layer under both.

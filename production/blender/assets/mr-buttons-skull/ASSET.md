# Mr. Buttons — Cat Skull Base Asset (pointer)

The binary model files do **not** live in this repo. Per the storage law
(databases and repos point to files; Google Drive is the durable binary file
server), the STLs ride Google Drive and this file is the pointer.

## The files — Google Drive

Folder: **Mr Buttons — Skull Base (3D)** (inside Drive → Brand Assets)
https://drive.google.com/drive/folders/11TIXYfoqwlZNyibr64vU0W5s-4qKywHa

| File | Size (bytes) | MD5 | Drive link |
|---|---|---|---|
| `Cat_Cranium_and_Jaws.stl` | 12,500,084 | `272f695ab01df0ce2d00d6b0f1b20446` | https://drive.google.com/file/d/1PSbva52cFm-2ePkngoeuoqTdxHIx5GR_/view?usp=drivesdk |
| `Cat_Cranium_Composite_250K.stl` | 12,498,584 | `f9121922811511bcf53ae7002f4558d4` | https://drive.google.com/file/d/1QARf-7A6cPCjG6zPfzB7YLMiRNhhde68/view?usp=drivesdk |
| `Cat_Jaw_250K.stl` | 12,500,084 | `40097e0434d79360e919a741500ca072` | https://drive.google.com/file/d/1PWjcBAu4g91EPgWQUOuuAfGbVFh4wG2S/view?usp=drivesdk |
| `LICENSE.txt` | 200 | `a3f5893498765e65a9ca623cd2f220c7` | https://drive.google.com/file/d/1zuZYwP0YMxa_SS3AZ-VkZOaBOQs6Rg64/view?usp=drivesdk |

Upload verified 2026-12-14: Drive-reported sizes and MD5 checksums match the
local source files exactly. `LICENSE.txt` is also kept in this repo folder.

- `Cat_Cranium_and_Jaws.stl` — cranium + mandible in true scan registration (the Layer 1 mandible was separated from this file).
- `Cat_Cranium_Composite_250K.stl` — cranium composite.
- `Cat_Jaw_250K.stl` — standalone jaw scan in its own frame (does not rigidly register to the composite; L2 high-fidelity candidate, would need re-posing onto the hinge).

## Provenance

- **Model:** "Domestic Cat Skull" by **Ian Browne (DocCopemys)** — photogrammetric scan of a real *Felis catus* skull.
- **Source:** Thingiverse thing **2845427**, obtained via the Internet Archive mirror of the Thingiverse zip (Thingiverse direct is unreachable from the build VM).
- **License:** **CC BY-SA 3.0** — see `LICENSE.txt` in this folder. Attribution: Ian Browne (DocCopemys).
- **Archive zip MD5:** `86127a8feec59bf35c2a21e2d8f547ab`

## Purpose

Anatomical base for the **layer-by-layer Mr. Buttons 3D rebuild** — this folder is the mutation workspace. Layer stack: L1 skull → L2 teeth + jaw mechanics on the true mandibular-condyle hinge → L3 face mass → L4 fur shell + ears → L5 eyes/nose/whiskers → L6 hat + cross-crown + anchor → L7 shape keys/visemes + armature rebind.

## Local build record

Full provenance, layer plan, and the Layer 1 build live outside the repo at:
`~/workspace/brand/final-mr-buttons/3d-rig/skull-base/` — `SOURCE.md`, `LAYER-PLAN.md`, `layer1_skull.blend` (cranium widened ×1.30 to emblem proportions; condyle hinge placed on the existing rig's jaw pivot).

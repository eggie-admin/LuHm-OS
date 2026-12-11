# Aka XYZ orbit mesh toy

Proposed proof of format only; no artwork, model, release, or promotion is implied.
Run `python3 -m http.server 8000` from the repository root, then open
`http://localhost:8000/tools/aka-mesh-toy/`. A server is needed for the manifest
and PDF fetches; opening `index.html` directly is not supported.

The mutable source is HTML/CSS. The scene panorama (`.sceneLayer`) and model
plate (`.modelLayer`) are two separate static layers, never flattened together.
The current panorama is a CSS placeholder, not approved scene art. The stage
keeps an 8% safety margin around the plate.

## Plates

`plates.json` maps each Y lane (`close`, `mid`, `far`) to eight Z rows, each
containing eight X columns in `xDegrees` order (000° through 315°). For example,
`lanes.mid[1][2]` is Y mid, Z row 2, X 090°. Replace an `OPEN` string with a
relative image path such as `plates/mid-z2-x090.png`; PNG, JPEG and WebP are
supported. Paths are relative to this folder and must not escape it. A manifest
entry marks a plate as present; an unavailable image is reported instead of
displaying a broken image. No outfit-04 plates were found in this checkout, so
all 192 cells are OPEN. Only add assets with appropriate rights and approval.

## Pages

The Pages tab uses PDF.js from cdnjs to render pages 1–3 as X, Y and Z. It
expects `Aka-Mesh-XYZ-DRAFT.pdf` beside `index.html`, or you can select a local
copy with the file picker. The draft PDF is not in this checkout, so Pages will
report it unavailable until supplied. PDF.js requires a network connection;
the selected local file is read in the browser, not uploaded by this toy.
The 8×8 interactive grid is a mesh index, not a reconstruction of missing PDF
content. Source pages should preserve their own generous safety margins.

# 03 — Open-Source Licensing Posture

## House posture (canon)
- LuHm-OS / Kai 9000 is open-source development. Geoffrey is an open-source vendor: GPL + Creative Commons alignment, per the Dec 10 exam record, alongside Unreal's terms and Google Play targets (EIN / Premonition).
- AI generation vs AI-assisted creation is a real legal distinction in this house (checked with Alex): the house publishes AI-assisted work built on Geoffrey's own artwork. Closed loop: AI generates only off the artist's own artwork; artist consent is the line.

## What that means for the UE5 project, concretely
1. **House code and tooling** (Blender Python, editor Python, C++ gameplay code written for this project): license per-repo as LuHm-OS is licensed; keep GPL/CC notices in file headers. Do not paste Epic sample code into GPL files without checking its terms.
2. **Unreal Engine itself is NOT open source and NOT GPL.** It is source-available under the Epic Games EULA. Consequences:
   - Engine source and Epic-provided content (MetaHuman base assets, starter content, marketplace samples) **cannot be relicensed under GPL/CC and cannot be committed to a public GPL repo as if they were house assets.**
   - The public repo carries: house code, house-authored `.uasset` *pointers/indexes*, text canon, and build scripts. Binaries and Epic-derived assets ride Google Drive per the canon hierarchy (GitHub = text/source of truth, Drive = durable binaries) — the same pattern as the Dec 5 cast seals index.
   - Shipping a game triggers Epic's royalty terms above their threshold; releasing Sequencer-rendered film/video is treated differently from interactive products under the EULA. **Flag for Geoffrey before any commercial release — this desk does not give the legal call, it surfaces it.**
3. **MetaHuman:** created MetaHumans may be used in UE projects and rendered content under Epic's MetaHuman terms; they may not be redistributed as standalone models or used to train character generators. Keep MetaHuman source files out of the public repo; keep the *recipes/specs* (e.g. Urd's MetaHuman spec) in the repo as text.
4. **Donor assets — rights ladder (fail closed):** discovered → sourceVerified → rightsReviewed → bytesStaged → importTested → runtimeProven → professorApproved. Unknown licence = FAIL_CLOSED. No scraping. Fallout 4 / Nexus / NVIDIA community assets and Destiny Child packs are *donor/reference* material for the testing lane; nothing donor-derived ships publicly until its rights step is professorApproved. RE5 Chris Redfield donor (EBT desk) is testing-lane frame/rig reference — silhouette truth comes from Geoffrey's own canon sheet, and the donor itself never ships.
5. **Music:** commercial tracks are never baked into committed assets or repo files. Timing reference in Sequencer uses stems/grids; the licensed track is married at publish/in-app per house law.
6. **Character designs** are Geoffrey's own artwork — © Pirate Daddy Studios / eggiebagelface, CC terms as Geoffrey sets them at publish time. This packet asserts no license change to any design file.

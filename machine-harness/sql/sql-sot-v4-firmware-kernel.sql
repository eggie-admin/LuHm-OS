-- LuHm-OS SQL Source-of-Truth Pack v4 — Firmware Regions + Kernel Profiles
-- Professor directive 2026-11-30. CANDIDATE / PROPOSED lane. NOT live.
-- Applies ON TOP of sql-sot-v3-machine-layer.sql (which applies on v2).
-- Canon carried: sourceLaw, secrets law (pointers/receipts only, never raw
-- secrets), ECDSA sigHex law, naming law, Crown STOP — all unchanged.
--
-- What this adds, in the Professor's own machine-layer terms:
--  1. firmwareRegionRegistry — the hex-editor region map. Every firmware
--     image is roped into regions: WRITABLE (the groups we can mess with)
--     vs PROTECTED / VENDOR_LOCKED (the sections vendors do not want
--     overwritten — writable is forced to 0 by CHECK, not by habit).
--     Most region values are bit flags: 1/0, on/off.
--  2. kernelProfileRegistry — the custom mainline kernel line: one profile
--     per target hardware, narrowed/streamlined to that hardware, aligned
--     to the open-source stack (Xorg, Raspberry Pi Desktop, Cinnamon/Mint).
--  3. hardwareVendorRegistry — the hardware vendors this layer serves:
--     Samsung (developer program: firmware + drivers; physical hardware
--     ships only if they get serious), ASUS, ASRock (BIOS AI line).

PRAGMA foreign_keys = ON;

-- F1. Firmware region map: rope off what must not be overwritten.
CREATE TABLE IF NOT EXISTS firmwareRegionRegistry(
  regionId INTEGER PRIMARY KEY AUTOINCREMENT,
  fwId INTEGER REFERENCES firmwareRegistry(fwId),
  imageLabel TEXT NOT NULL,
  regionName TEXT NOT NULL,
  hexStart TEXT NOT NULL CHECK(length(hexStart) BETWEEN 1 AND 16 AND hexStart NOT GLOB '*[^0-9a-f]*'),
  hexEnd   TEXT NOT NULL CHECK(length(hexEnd)   BETWEEN 1 AND 16 AND hexEnd   NOT GLOB '*[^0-9a-f]*'),
  regionClass TEXT NOT NULL CHECK(regionClass IN ('WRITABLE','PROTECTED','VENDOR_LOCKED')),
  writable INTEGER NOT NULL DEFAULT 0 CHECK(writable IN (0,1)),
  valueKind TEXT NOT NULL DEFAULT 'bitFlag' CHECK(valueKind IN ('bitFlag','byteValue','hexPayload','tablePointer')),
  editorGroup TEXT,
  crownRequired INTEGER NOT NULL DEFAULT 1 CHECK(crownRequired IN (0,1)),
  notes TEXT,
  CHECK( (regionClass = 'WRITABLE' AND writable IN (0,1)) OR (regionClass != 'WRITABLE' AND writable = 0) ),
  UNIQUE(imageLabel, regionName)
) STRICT;
-- No seed rows: no firmware image is registered in canon yet, so no region
-- map may be claimed. Rows arrive with the first real image (Samsung dev
-- program or the Professor's own boards), one image at a time.

-- The hex editor's two working views: what we can mess with / what is roped off.
CREATE VIEW IF NOT EXISTS firmwareWritableRegions AS
  SELECT regionId, imageLabel, regionName, hexStart, hexEnd, valueKind, editorGroup
  FROM firmwareRegionRegistry WHERE regionClass = 'WRITABLE' AND writable = 1;
CREATE VIEW IF NOT EXISTS firmwareRopedOffRegions AS
  SELECT regionId, imageLabel, regionName, hexStart, hexEnd, regionClass, notes
  FROM firmwareRegionRegistry WHERE regionClass != 'WRITABLE' OR writable = 0;

-- F2. Custom mainline kernel profiles: narrowed to the target hardware.
CREATE TABLE IF NOT EXISTS kernelProfileRegistry(
  profileId TEXT PRIMARY KEY,
  displayName TEXT NOT NULL,
  targetEnvId TEXT REFERENCES environmentRegistry(envId),
  kernelLine TEXT NOT NULL DEFAULT 'mainline' CHECK(kernelLine IN ('mainline','vendorBsp','rtPatchset')),
  focusScope TEXT NOT NULL,
  desktopAlign TEXT CHECK(desktopAlign IN ('raspberryPiDesktop','cinnamonMint','noneHeadless')),
  displayStack TEXT NOT NULL DEFAULT 'xorg' CHECK(displayStack IN ('xorg','wayland','noneHeadless')),
  openSourceOnly INTEGER NOT NULL DEFAULT 1 CHECK(openSourceOnly IN (0,1)),
  status TEXT NOT NULL DEFAULT 'PLANNED' CHECK(status IN ('PLANNED','SCOPED','BUILDING','TESTING','VERIFIED')),
  notes TEXT
) STRICT;
INSERT OR IGNORE INTO kernelProfileRegistry(profileId, displayName, targetEnvId, kernelLine, focusScope, desktopAlign, displayStack, status, notes) VALUES
 ('pi-zero-w-studio-multitool', 'Pi Zero W Studio Multi-Tool', 'pi-zero-w', 'mainline',
  'Narrowed to the Zero W: studio control node (lighting, cameras, multi-cam broadcast, spatial audio). Media legs transfer from the Pi ecosystem: RetroPie-style emulation, Plex, FFmpeg, Kodi.',
  'raspberryPiDesktop', 'xorg', 'PLANNED',
  'The Professor''s NEXT hardware goal (stated 2026-11-30, sequenced LATER): his own Pi Zero W as a studio multi-tool, Samsung work included. The appliance shape transfers to an npm-driven control appliance for lighting/cameras/broadcast. Not started.'),
 ('samsung-mainline', 'Samsung Mainline Kernel', NULL, 'mainline',
  'Narrowed to Samsung target hardware as the developer program scopes it: firmware + drivers first, software-side as far as possible until Samsung ships physical hardware.',
  'noneHeadless', 'noneHeadless', 'PLANNED',
  'Pairs with firmwareRegistry samsung-firmware/mainline-kernel lines (Nov 23 purpose statement). Professor background: ROM flashing, BIOS/firmware/chipset work (Northbridge/Southbridge), near A+ certification path.');

-- F3. Hardware vendors this layer serves.
CREATE TABLE IF NOT EXISTS hardwareVendorRegistry(
  vendorId TEXT PRIMARY KEY,
  displayName TEXT NOT NULL,
  engagement TEXT NOT NULL,
  hexSurface TEXT,
  status TEXT NOT NULL DEFAULT 'PLANNED' CHECK(status IN ('PLANNED','ENGAGED','ACTIVE','UNKNOWN')),
  notes TEXT
) STRICT;
INSERT OR IGNORE INTO hardwareVendorRegistry(vendorId, displayName, engagement, hexSurface, status, notes) VALUES
 ('samsung', 'Samsung', 'Developer program: firmware + driver work', 'firmware images, driver firmware, chipset registers', 'PLANNED',
  'Samsung looks for developers who work with firmware and drivers. Software-side first; if they get serious they send physical hardware. The hex layer''s stated purpose (Nov 23) runs through this program.'),
 ('asus', 'ASUS', 'Gaming-board BIOS/firmware surface', 'BIOS images, firmware regions', 'UNKNOWN',
  'Named by the Professor 2026-11-30 as a gaming-vendor surface for the firmware work. No engagement recorded.'),
 ('asrock', 'ASRock', 'BIOS AI system', 'BIOS images, AI-assisted BIOS tooling', 'UNKNOWN',
  'Professor 2026-11-30: ASRock is working with a BIOS AI system; GitHub may carry tooling ("spells") for it — UNVERIFIED, to be checked before any claim.');

-- End of v4 pack. CANDIDATE / PROPOSED lane. Nothing here is live.

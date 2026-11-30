-- ============================================================================
-- LuHm OS — SQL Source-of-Truth Pack v2 (candidate DDL, PROPOSED lane)
-- Authored by Kai (Muse) for Geoffrey Ward, 2026-11-23.
--
-- STATUS: CANDIDATE. This is Kai-authored candidate code in the PROPOSED
-- lane. It is NOT canon, NOT promoted, and NOT applied to any live
-- database — no live LuHm database exists (canon: liveInstalled: false,
-- runtimeDatabase: false). Applying it anywhere is a Crown decision.
--
-- PURPOSE: the Professor's Nov 23 direction — "develop the SQL database
-- to the sanest approach to that being our one source of truth." This pack
-- is the OPERATIONAL-truth candidate: the one registry the running system
-- would read and escalate against. It does not amend canon storage law
-- (GitHub = source truth, Drive = secondary); that reconciliation is an
-- open Crown item (ESCALATION-ARCHITECTURE.md §1.2, §9.2). Storage law
-- still binds inside the schema: databases point to files; databases do
-- not become the file server. Registries hold digests and pointers,
-- never binaries and never secrets.
--
-- LINEAGE: this pack EXTENDS ~/workspace/luhm-dev/typed-lanes-full.sql.
--   PART A = the Professor's typedLanesV1 core, carried verbatim in
--            substance (the four typed lanes + streamEvent ledger).
--   PART B = Kai's v1 extension, carried verbatim (companyAgent,
--            taskEnvelope, taskTransition, providerReceipt) — including
--            the CHECK that a GREEN verdict requires crownStop = 1.
--   PART C = NEW in v2: the registry layer the Nov 23 doctrine names —
--            hex registry, the two ladders, lane registry, library /
--            plugin / robot / environment / firmware / cabinet
--            registries, and the local API cache (degradation layer).
--
-- TYPE DISCIPLINE (the Professor, Nov 23 — integers, strings, floats,
-- booleans, kept 4x4-memorable):
--   * INTEGER  — whole numbers and ids. Booleans are INTEGER 0/1 with
--                CHECK (col IN (0,1)). Unknown boolean = NULL, and NULL
--                is never GREEN (booleanStream.unknownIsGreen: false).
--   * TEXT     — plain strings, bounded where canon bounds them.
--   * REAL     — native floating-point values (numericStream.floatValue).
--                Money is NEVER a binary float (canon tier-0 law): money
--                rides numericStream as 'fixed' (scaledValue + scale).
--   * *_fstr   — THE FLOAT-STRING CONVENTION: a floating-point value
--                stored AS A STRING (e.g. a size quoted by a remote API)
--                lives in a TEXT column whose name ends in "Fstr", with a
--                CHECK that the text contains only float characters and
--                at least one digit. A *_fstr column is therefore visibly
--                and mechanically distinct from a plain TEXT string:
--                plain strings are names/labels; *_fstr values are
--                numbers-in-string-clothing and may be CAST to REAL.
--   * Timestamps are TEXT in ISO-8601 form (SQLite convention, as in v1).
-- All tables are STRICT (SQLite), matching the v1 pack's property: this
-- file applies cleanly to SQLite as-is.
-- ============================================================================

-- AMENDMENT 2026-11-30 (Professor ruling, root-layer hex design): the
-- hardening primitive is ECDSA — SHA checksums are NOT used in this pack.
-- Every former sha256 digest column is now sigHex: the hex of an ECDSA
-- signature receipt over the artifact's canonical hex (P-256..P-521 raw
-- r||s = 128..264 lowercase hex chars). sourceRef likewise stops being a
-- 40-char SHA-1-shaped string and becomes an ECDSA-signed hex reference
-- (128..264 hex). Changed sites carry an inline AMENDED 2026-11-30 tag.
-- Still CANDIDATE DDL, still applied to no live database.

PRAGMA foreign_keys = ON;

-- ============================ PART A: typed stream core (v1, carried) ============================

CREATE TABLE IF NOT EXISTS streamEvent(
  eventId TEXT PRIMARY KEY, taskId TEXT NOT NULL, sourceRef TEXT NOT NULL CHECK(length(sourceRef) BETWEEN 128 AND 264 AND sourceRef NOT GLOB '*[^0-9a-f]*'), -- AMENDED 2026-11-30: ECDSA hex ref, was 40-char digest shape
  scopeId TEXT NOT NULL, workerId TEXT NOT NULL, sequenceId INTEGER UNIQUE NOT NULL CHECK(sequenceId>=0),
  eighthNote INTEGER NOT NULL CHECK(eighthNote BETWEEN 1 AND 8), observedAt TEXT NOT NULL,
  evidenceRef TEXT
) STRICT;
CREATE INDEX IF NOT EXISTS eventTaskOrder ON streamEvent(taskId, sourceRef, scopeId, sequenceId, eventId);

CREATE TABLE IF NOT EXISTS numericStream(
  eventId TEXT NOT NULL REFERENCES streamEvent(eventId), fieldName TEXT NOT NULL,
  valueKind TEXT NOT NULL CHECK(valueKind IN ('integer','float','fixed')),
  integerValue INTEGER, floatValue REAL, scaledValue INTEGER, decimalScale INTEGER CHECK(decimalScale BETWEEN 0 AND 9),
  PRIMARY KEY(eventId, fieldName),
  CHECK((valueKind='integer' AND integerValue IS NOT NULL AND floatValue IS NULL AND scaledValue IS NULL AND decimalScale IS NULL)
     OR (valueKind='float' AND floatValue IS NOT NULL AND integerValue IS NULL AND scaledValue IS NULL AND decimalScale IS NULL)
     OR (valueKind='fixed' AND scaledValue IS NOT NULL AND decimalScale IS NOT NULL AND integerValue IS NULL AND floatValue IS NULL))
) STRICT;
CREATE INDEX IF NOT EXISTS numericSortInteger ON numericStream(fieldName, integerValue, eventId) WHERE valueKind='integer';
CREATE INDEX IF NOT EXISTS numericSortFloat   ON numericStream(fieldName, floatValue, eventId)   WHERE valueKind='float';
CREATE INDEX IF NOT EXISTS numericSortFixed   ON numericStream(fieldName, decimalScale, scaledValue, eventId) WHERE valueKind='fixed';

CREATE TABLE IF NOT EXISTS textStream(
  eventId TEXT NOT NULL REFERENCES streamEvent(eventId), fieldName TEXT NOT NULL,
  textValue TEXT NOT NULL CHECK(length(textValue) <= 16384), PRIMARY KEY(eventId, fieldName)
) STRICT;
CREATE INDEX IF NOT EXISTS textSort ON textStream(fieldName, textValue COLLATE BINARY, eventId);

CREATE TABLE IF NOT EXISTS booleanStream(
  eventId TEXT NOT NULL REFERENCES streamEvent(eventId), fieldName TEXT NOT NULL,
  booleanValue INTEGER CHECK(booleanValue IN (0,1) OR booleanValue IS NULL),
  PRIMARY KEY(eventId, fieldName)
) STRICT;
CREATE INDEX IF NOT EXISTS booleanSort ON booleanStream(fieldName, booleanValue, eventId);

CREATE TABLE IF NOT EXISTS aiManifestStream(
  eventId TEXT PRIMARY KEY REFERENCES streamEvent(eventId), manifestJson TEXT NOT NULL CHECK(json_valid(manifestJson)),
  manifestSchema TEXT NOT NULL, providerId TEXT NOT NULL, capabilityId TEXT NOT NULL,
  mutationAuthority INTEGER NOT NULL DEFAULT 0 CHECK(mutationAuthority = 0),
  greenAuthority    INTEGER NOT NULL DEFAULT 0 CHECK(greenAuthority = 0),
  crownAuthority    INTEGER NOT NULL DEFAULT 0 CHECK(crownAuthority = 0)
) STRICT;
CREATE INDEX IF NOT EXISTS manifestRoute ON aiManifestStream(providerId, capabilityId, eventId);

CREATE TABLE IF NOT EXISTS artifactPointer(
  artifactId TEXT PRIMARY KEY, eventId TEXT NOT NULL REFERENCES streamEvent(eventId),
  fileName TEXT NOT NULL, sigHex TEXT NOT NULL CHECK(length(sigHex) BETWEEN 128 AND 264 AND sigHex NOT GLOB '*[^0-9a-f]*'), -- AMENDED 2026-11-30: ECDSA signature receipt, was sha256
  storageLane TEXT NOT NULL CHECK(storageLane IN ('githubSource','chatLibraryCache','googleDriveDurable')),
  logicalFileRef TEXT NOT NULL, sizeBytes INTEGER NOT NULL CHECK(sizeBytes >= 0)
) STRICT;
CREATE INDEX IF NOT EXISTS artifactEvent ON artifactPointer(eventId, storageLane);

-- ============================ PART B: company + workflow extension (v1, carried) ============================

-- The company system: one row per registered agent. Authority classes are
-- data, not vibes: READ_ONLY / PLAN_ONLY / BUILD_EPHEMERAL. Quarantine is a
-- first-class state (company + Belldandy ship quarantined in canon).
CREATE TABLE IF NOT EXISTS companyAgent(
  agentId TEXT PRIMARY KEY,
  displayName TEXT NOT NULL,
  corporateRole TEXT NOT NULL CHECK(corporateRole IN ('founderCeo','president','vicePresident','secretaryOfState','headOfResearch','residentCore','supportWorker','service')),
  authorityClass TEXT NOT NULL CHECK(authorityClass IN ('READ_ONLY','PLAN_ONLY','BUILD_EPHEMERAL')),
  lane TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'PROPOSED' CHECK(status IN ('PROPOSED','ACTIVE','QUARANTINED','LEGACY')),
  notes TEXT
) STRICT;

INSERT OR IGNORE INTO companyAgent(agentId, displayName, corporateRole, authorityClass, lane, status, notes) VALUES
  ('lum',                'Lum',       'president',        'PLAN_ONLY',       'orchestration', 'PROPOSED',    'Boss state machine INTAKE..CROWN_STOP. Plans and routes; never self-promotes.'),
  ('urdDoctorGoddess',   'Urd',       'vicePresident',    'READ_ONLY',       'evidence',      'PROPOSED',    'Doctor. Adjudicates evidence; never mutates. Legacy drNao ingested here.'),
  ('belldandySecretary', 'Belldandy', 'secretaryOfState', 'READ_ONLY',       'records',       'QUARANTINED', 'Ledgers and chat-history stewardship. Not acting secretary until Urd receipt + Professor release.'),
  ('skuldResearch',      'Skuld',     'headOfResearch',   'READ_ONLY',       'research',      'PROPOSED',    'Research, compatibility, licensing.'),
  ('kiri',               'Kiri',      'supportWorker',    'READ_ONLY',       'support',       'PROPOSED',    ''),
  ('momo',               'Momo',      'supportWorker',    'READ_ONLY',       'support',       'PROPOSED',    ''),
  ('shiori',             'Shiori',    'supportWorker',    'READ_ONLY',       'support',       'PROPOSED',    ''),
  ('kugi',               'Kugi',      'supportWorker',    'PLAN_ONLY',       'mutationEdge',  'PROPOSED',    'Deterministic mutation edge; bounded envelopes + receipts only.'),
  ('tetsu',              'Tetsu',     'supportWorker',    'BUILD_EPHEMERAL', 'buildPrivate',  'PROPOSED',    'Build Oni, private lane. Compiles only under an exact Professor CAST packet.'),
  ('kaji',               'Kaji',      'supportWorker',    'BUILD_EPHEMERAL', 'buildPublic',   'PROPOSED',    'Build Oni, public lane. Compiles only under an exact Professor CAST packet.'),
  ('fumi',               'Fumi',      'supportWorker',    'READ_ONLY',       'records',       'PROPOSED',    'Records registrar. Explicitly NOT the secretary.'),
  ('sumi',               'Sumi',      'supportWorker',    'READ_ONLY',       'support',       'PROPOSED',    ''),
  ('koe',                'Koe',       'supportWorker',    'READ_ONLY',       'support',       'PROPOSED',    ''),
  ('yume',               'Yume',      'supportWorker',    'PLAN_ONLY',       'artDirection',  'PROPOSED',    'Art direction. Cannot seal canon or publish.'),
  ('mediaAssetFactory',  'Media Asset Factory', 'service', 'PLAN_ONLY',     'mediaService',  'PROPOSED',    'Service, not a person. Max 3 parallel workers invariant applies.');

-- The agent workflow ledger: one row per task envelope (aiTaskManifest V2),
-- one row per stage transition. Verdicts cap at AMBER below the Crown;
-- GREEN may only ever be written with crownStop = 1 by the Professor.
CREATE TABLE IF NOT EXISTS taskEnvelope(
  taskId TEXT PRIMARY KEY,
  sourceRef TEXT NOT NULL CHECK(length(sourceRef) BETWEEN 128 AND 264 AND sourceRef NOT GLOB '*[^0-9a-f]*'), -- AMENDED 2026-11-30: ECDSA hex ref, was 40-char digest shape
  scopeId TEXT NOT NULL,
  intent TEXT NOT NULL,
  requestedBy TEXT NOT NULL DEFAULT 'professor',
  authorityCeiling TEXT NOT NULL DEFAULT 'AMBER' CHECK(authorityCeiling IN ('AMBER')),
  state TEXT NOT NULL DEFAULT 'INTAKE' CHECK(state IN ('INTAKE','RESOLVE','ROUTE','OBSERVE','MUTATE','VERIFY','ADJUDICATE','REPORT','CROWN_STOP')),
  verdict TEXT NOT NULL DEFAULT 'UNKNOWN' CHECK(verdict IN ('UNKNOWN','RED','AMBER','GREEN')),
  crownStop INTEGER NOT NULL DEFAULT 0 CHECK(crownStop IN (0,1)),
  envelopeJson TEXT NOT NULL CHECK(json_valid(envelopeJson)),
  createdAt TEXT NOT NULL,
  updatedAt TEXT NOT NULL,
  CHECK(verdict != 'GREEN' OR crownStop = 1)
) STRICT;
CREATE INDEX IF NOT EXISTS taskState ON taskEnvelope(state, verdict, taskId);

CREATE TABLE IF NOT EXISTS taskTransition(
  transitionId INTEGER PRIMARY KEY AUTOINCREMENT,
  taskId TEXT NOT NULL REFERENCES taskEnvelope(taskId),
  fromState TEXT, toState TEXT NOT NULL,
  actorId TEXT NOT NULL REFERENCES companyAgent(agentId),
  evidenceRef TEXT,
  note TEXT,
  at TEXT NOT NULL
) STRICT;
CREATE INDEX IF NOT EXISTS transitionTask ON taskTransition(taskId, transitionId);

-- Provider receipts: the API spine's stable receipt schema, stored verbatim.
-- A receipt is evidence, not authority: entitlement stays UNKNOWN until a
-- receipt proves otherwise.
CREATE TABLE IF NOT EXISTS providerReceipt(
  receiptId TEXT PRIMARY KEY,
  taskId TEXT REFERENCES taskEnvelope(taskId),
  providerId TEXT NOT NULL CHECK(providerId IN ('openAi','googleAi','githubCopilot','huggingFace','edgeGallery')),
  capabilityId TEXT NOT NULL,
  receiptJson TEXT NOT NULL CHECK(json_valid(receiptJson)),
  receivedAt TEXT NOT NULL
) STRICT;
CREATE INDEX IF NOT EXISTS receiptRoute ON providerReceipt(providerId, capabilityId, receivedAt);

-- ============================ PART C: registry layer (NEW in v2) ============================
-- The registries are the operational-truth surface: small, typed, pointed.
-- Every registry row is a claim with a status; a status of UNKNOWN is the
-- honest default and UNKNOWN never becomes GREEN. Seed rows below record
-- doctrine as stated on 2026-11-23 — they assert nothing the record does
-- not support.

-- ---- C1. Lane registry: the Oni lane law as data --------------------------
-- Blue (proposed/testing) is private + invite-only and carries private /
-- donor art. Red (beta/LTS) is invite-only and carries public copyrighted
-- art. Ceremony is lane-scoped (ESCALATION-ARCHITECTURE.md §6): testing
-- runs minimal ceremony WHILE it holds no sensitive data; ceremony and
-- SQL registration attach as work ascends.
CREATE TABLE IF NOT EXISTS laneRegistry(
  laneId TEXT PRIMARY KEY CHECK(laneId IN ('testing','proposed','beta','lts')),
  sortOrder INTEGER NOT NULL UNIQUE CHECK(sortOrder >= 0),
  oniColor TEXT NOT NULL CHECK(oniColor IN ('blue','red')),
  titanStage TEXT NOT NULL,
  visibility TEXT NOT NULL CHECK(visibility IN ('private','public')),
  accessLaw TEXT NOT NULL,
  artClass TEXT NOT NULL CHECK(artClass IN ('privateDonorArt','publicCopyrightedArt')),
  ceremonyLevel TEXT NOT NULL CHECK(ceremonyLevel IN ('minimal','standard','full')),
  sensitiveData INTEGER NOT NULL DEFAULT 0 CHECK(sensitiveData IN (0,1)),
  notes TEXT
) STRICT;

INSERT OR IGNORE INTO laneRegistry(laneId, sortOrder, oniColor, titanStage, visibility, accessLaw, artClass, ceremonyLevel, sensitiveData, notes) VALUES
  ('testing',  0, 'blue', 'testing',           'private', 'always private',            'privateDonorArt',      'minimal',  0, 'Fastest lane: no sensitive data, nothing assembled yet -> few checks/proofs (Professor, Nov 23). Ceremony attaches the moment sensitive data or assembled work enters.'),
  ('proposed', 1, 'blue', 'proposed',          'private', 'invite-only collaborators', 'privateDonorArt',      'standard', 0, 'The PROPOSED working lane. Leaving it needs an explicit Professor promotion for the exact source identity.'),
  ('beta',     2, 'red',  'beta',              'public',  'invite-only collaborators', 'publicCopyrightedArt', 'full',     1, 'Red Oni public lane at beta. Sensitive data (passwords/tokens/SSL identities) registers in SQL from here up.'),
  ('lts',      3, 'red',  'long-term service', 'public',  'invite-only collaborators', 'publicCopyrightedArt', 'full',     1, 'Beta matured into long-term service; the public lane steady state.');

-- ---- C2. The two ladders (Professor's verbatim names) ---------------------
-- Rung names are LABELS, not verdicts: the approval ladder containing the
-- words "full green professor approval" grants nothing by itself — GREEN
-- still exists only as a Professor-issued verdict under the Part B CHECK.
CREATE TABLE IF NOT EXISTS escalationLadder(
  rungIndex INTEGER PRIMARY KEY CHECK(rungIndex BETWEEN 0 AND 3),
  rungName TEXT,  -- NULL is meaningful: rung 2 is the Professor's open slot
  reading TEXT NOT NULL
) STRICT;

INSERT OR IGNORE INTO escalationLadder(rungIndex, rungName, reading) VALUES
  (0, 'zero',            'The default. Nothing is wrong; the automation runs its ordinary course.'),
  (1, 'for fuck''s sake', 'First escalation: something needs attention beyond the default path.'),
  (2, NULL,              'OPEN SLOT: the Professor forgot this rung''s name mid-dictation (Nov 23). Held unnamed in his order; only the Professor names it.'),
  (3, 'scorched earth',  'The top rung: maximum response.');

CREATE TABLE IF NOT EXISTS approvalLadder(
  tierIndex INTEGER PRIMARY KEY CHECK(tierIndex BETWEEN 1 AND 4),
  tierName TEXT NOT NULL,
  reading TEXT NOT NULL
) STRICT;

INSERT OR IGNORE INTO approvalLadder(tierIndex, tierName, reading) VALUES
  (1, 'crown cathedral',              'Highest approval tier: the full Crown ceremony. (Crown Cathedral is an existing canon name: the Public TLS Watch.)'),
  (2, 'full green professor approval', 'A GREEN verdict issued by the Professor himself. GREEN never self-issues (Part B CHECK).'),
  (3, 'final boss',                   'NEW tier (Nov 23), extends canon: the last gate before the default tier. What it checks is unspecified.'),
  (4, 'default',                      'The standing default: Crown STOP, promotion false. No special approval invoked.');

-- ---- C3. Hex registry: identity artifacts, digests + pointers ONLY --------
-- SECRETS LAW (absolute): this table registers hex-keyed artifact
-- IDENTITIES — an ECDSA signature receipt (sigHex) and a pointer to where
-- the thing lives. (AMENDED 2026-11-30: ECDSA, not SHA.)
-- It NEVER holds key material: no private keys, no cert bodies beyond a
-- public digest, no tokens, no passwords. Keys live only in an approved
-- host secret store (CANON_BRIEF §5). An unverified hex identity is
-- UNKNOWN, and UNKNOWN is never GREEN.
CREATE TABLE IF NOT EXISTS hexRegistry(
  hexKey TEXT PRIMARY KEY CHECK(length(hexKey) >= 2 AND hexKey NOT GLOB '*[^0-9a-fA-F]*'),
  kind TEXT NOT NULL CHECK(kind IN ('ECDSA_RECEIPT','SSL_CERT','FIRMWARE_DRIVER','OTHER')),
  sigHex TEXT NOT NULL CHECK(length(sigHex) BETWEEN 128 AND 264 AND sigHex NOT GLOB '*[^0-9a-f]*'), -- AMENDED 2026-11-30: ECDSA signature receipt, was sha256
  pointerRef TEXT NOT NULL,
  laneId TEXT REFERENCES laneRegistry(laneId),
  status TEXT NOT NULL DEFAULT 'UNKNOWN' CHECK(status IN ('UNKNOWN','REGISTERED','VERIFIED','REVOKED')),
  registeredAt TEXT,
  notes TEXT
) STRICT;
CREATE INDEX IF NOT EXISTS hexKind ON hexRegistry(kind, status, hexKey);
-- No seed rows: no ECDSA receipt implementation, no registered cert, and
-- no firmware driver identity exists yet (ESCALATION-ARCHITECTURE.md §3).
-- The table starts empty on purpose; a row appears only with a receipt.

-- ---- C4. Library registry: the four JS libraries + the JPM donor line -----
CREATE TABLE IF NOT EXISTS libraryRegistry(
  libraryId TEXT PRIMARY KEY,
  npmName TEXT,
  lane TEXT NOT NULL,
  role TEXT NOT NULL,
  status TEXT NOT NULL CHECK(status IN ('CANDIDATE_EXISTS','NAMED_ONLY','APPROVED_NAMED_ONLY','BLOCKED')),
  blocked INTEGER NOT NULL DEFAULT 0 CHECK(blocked IN (0,1)),
  notes TEXT
) STRICT;

INSERT OR IGNORE INTO libraryRegistry(libraryId, npmName, lane, role, status, blocked, notes) VALUES
  ('luhm-os',             'luhm-os',                 'core',      'LuHm OS core + HTML transportification layer (envelopes, base64 codec, MCP client)', 'CANDIDATE_EXISTS',     0, 'Kai candidate luhm-os.js exists in ~/workspace/luhm-dev/ (smoke-tested). Unpublished; the npm name was verified unclaimed Nov 22.'),
  ('pirate-daddy-film',   NULL,                      'film',      'Pirate Daddy Film lane library (art/film production)',                            'NAMED_ONLY',           0, 'Named only; no code.'),
  ('pirate-daddy-studios', NULL,                     'studios',   'Pirate Daddy Studios lane library (game / art-tool production)',                 'NAMED_ONLY',           0, 'Named only; no code.'),
  ('eggiebagelface',      NULL,                      'human-art', 'The human-approach library for the human-art-only lane',                          'APPROVED_NAMED_ONLY',  0, 'Fourth library: proposed by Kai, APPROVED by the Professor Nov 23, 2026. Name sealed as candidate canon; no code yet.'),
  ('jpm-donor',           '@eggiebagelface/jpm',     'donor',     'JPM: the Professor''s mutated jQuery donor line; the plugin system the roleplay system ties to', 'BLOCKED',     1, 'BLOCKED at step zero: the jQuery source-of-truth file pulled from Drive is 0 bytes. No verified source to align from until re-pulled and verified. Bare npm name "jpm" is taken; ships scoped.');

-- ---- C5. Plugin registry + roleplay modes ---------------------------------
CREATE TABLE IF NOT EXISTS pluginRegistry(
  pluginId TEXT PRIMARY KEY,
  displayName TEXT NOT NULL,
  kind TEXT NOT NULL CHECK(kind IN ('encapsulation','plugin')),
  language TEXT,
  status TEXT NOT NULL DEFAULT 'TEMPLATE_SLOT' CHECK(status IN ('TEMPLATE_SLOT','DOCTRINE_STATED','CANDIDATE_PACKAGE')),
  notes TEXT
) STRICT;

INSERT OR IGNORE INTO pluginRegistry(pluginId, displayName, kind, language, status, notes) VALUES
  ('luhm-os',      'LuHm OS',                'encapsulation', NULL,   'DOCTRINE_STATED',  'The programming system; the entire encapsulation. Everything else lives inside it. (Distinct from the read-only ChatGPT plugin package plugins/luhm-os v0.5.2 in the repo.)'),
  ('social-media', 'Social Media Plugin',    'plugin',        NULL,   'TEMPLATE_SLOT',    'The social/branding surface as a plugin of the whole, serving the three brand lanes. No package exists.'),
  ('python-dev',   'Python Development Plugin', 'plugin',     'Python 3', 'TEMPLATE_SLOT', 'The development system as a plugin; holds the four roleplay modes (roleplayMode). Python 3 is the canonical control language. No package exists.');

CREATE TABLE IF NOT EXISTS roleplayMode(
  modeId TEXT PRIMARY KEY CHECK(modeId IN ('company','witching-hour','art','irl')),
  pluginId TEXT NOT NULL REFERENCES pluginRegistry(pluginId),
  displayName TEXT NOT NULL,
  remit TEXT NOT NULL,
  namedInLatestPass INTEGER NOT NULL DEFAULT 1 CHECK(namedInLatestPass IN (0,1)),
  notes TEXT
) STRICT;

INSERT OR IGNORE INTO roleplayMode(modeId, pluginId, displayName, remit, namedInLatestPass, notes) VALUES
  ('company',      'python-dev', 'Company',      'Workspace setup and doctrine work',                                        1, 'Much doctrine work was done under Company. Repo-side company quarantine flags are a separate, unchanged state.'),
  ('witching-hour','python-dev', 'Witching Hour', 'Irish + Japanese folklore; summons the Onis for building; stands up the stack SQL -> build config -> YAML -> Python -> dependencies', 1, 'Repo echo: the witchingHourCoding mode/contract directory already exists.'),
  ('art',          'python-dev', 'Art',          'Studio / art mode; Yume''s ground',                                          0, 'NOT named in the Nov 23 Titan pass: carried from the Professor''s earlier same-day four-mode list. Awaiting his confirmation.'),
  ('irl',          'python-dev', 'IRL',          'Real-in-real-life: normal business and everyday life',                        1, '"Real IR in real life" in dictation; recorded as IRL. No canon artifact defines this mode yet.');

-- ---- C6. Robot registry: the provider robots, honestly mapped -------------
CREATE TABLE IF NOT EXISTS robotRegistry(
  robotId TEXT PRIMARY KEY CHECK(robotId IN ('googleAi','githubCopilot','cloudflareEdge','claudeSeat')),
  displayName TEXT NOT NULL,
  canonRole TEXT NOT NULL,
  aiAuthority INTEGER NOT NULL DEFAULT 0 CHECK(aiAuthority IN (0,1)),
  status TEXT NOT NULL,
  notes TEXT
) STRICT;

INSERT OR IGNORE INTO robotRegistry(robotId, displayName, canonRole, aiAuthority, status, notes) VALUES
  ('googleAi',      'Google AI Robot',   'API spine googleAi adapter (bigBrother: bulk research / large-context / video candidates)', 0, 'CONTRACT_ONLY',          'Named contract in apiSpineV1; entitlement UNKNOWN_UNTIL_PROVIDER_RECEIPT; no implementation exists. Provider escalation tier 1.'),
  ('githubCopilot', 'GitHub AI Robot',   'API spine githubCopilot adapter (repository context / coding advice / PR review)',           0, 'LIVE_PIPE_VERIFIED',     'The one robot with a live pipe: the connected GitHub identity is Kai''s route in. The spine adapter component itself remains candidate.'),
  ('cloudflareEdge', 'Cloudflare Robot', 'Edge / orchestration seat: DNS, TLS, tunnel, route plans',                                     0, 'EDGE_ORCHESTRATION_ONLY', 'CANON FLAG: Cloudflare is networkOnly, NEVER an AI authority (cloudflareLumOrchestrationV1). The Professor''s "Cloudflare AI robot" is recorded as stated; aiAuthority stays 0 until a Crown amendment says otherwise.'),
  ('claudeSeat',    'Muse',             'The Lum takeover seat: Kai operates the orchestrator chair under Lum doctrine',                 0, 'OPERATING',              'Nov 22, 2026: the Professor had Kai clone Lum and take over Lum orchestration, OpenAI kept as sidecar. Authority remains PLAN_ONLY + Crown STOP; the seat proposes, the Professor promotes.');

-- ---- C7. Environment registry ----------------------------------------------
-- Statuses tell the truth about evidence: a Professor claim is recorded as
-- a claim, not upgraded to verified. Only receipts verify.
CREATE TABLE IF NOT EXISTS environmentRegistry(
  envId TEXT PRIMARY KEY,
  displayName TEXT NOT NULL,
  kind TEXT NOT NULL CHECK(kind IN ('localHost','remoteVm','fleetNode','interimHost')),
  status TEXT NOT NULL CHECK(status IN ('PROFESSOR_CLAIMED_WORKING','PROFESSOR_CLAIMED_UNVERIFIED','PLANNED','LIVE_VERIFIED','UNKNOWN')),
  notes TEXT
) STRICT;

INSERT OR IGNORE INTO environmentRegistry(envId, displayName, kind, status, notes) VALUES
  ('local-ubuntu-minimal', 'Local Ubuntu Minimal', 'localHost',  'PROFESSOR_CLAIMED_WORKING',   'The Professor''s local host Ubuntu minimal working environment (Nov 23 cast pass). Target host shape per the Nov 22 self-host pivot (Netplan); the terminal layer (certbot/npm/apt/aptitude/Synaptic/Debian/tasksel/cron/netplan) is its build list.'),
  ('remote-debian-13',     'Remote Debian 13 Headless VM', 'remoteVm', 'PROFESSOR_CLAIMED_UNVERIFIED', 'The Professor believes a remote Debian 13 headless VM is in place (Nov 23). UNVERIFIED: Nov 21-22 checks found the apex origin a dead Google Cloud IP and confirmed no VM. Needs a host receipt.'),
  ('pi-zero-w',            'Raspberry Pi Zero W',  'fleetNode',  'PLANNED',                       'Fleet node; production role (planned): lighting + camera matrix + 4-channel spatial audio control. Presents as a USB stick out of the box; tethering adjustment + Python transfer required. Not deployed or registered.'),
  ('pi-3-class',           'Raspberry Pi 3-Class Node', 'fleetNode', 'PLANNED',                    'Fleet node class from the Premonition backlog. Not deployed or registered.'),
  ('pi-pico',              'Raspberry Pi Pico',    'fleetNode',  'PLANNED',                       'Fleet node class from the Premonition backlog. Not deployed or registered.'),
  ('render-harness',       'Render Harness (interim)', 'interimHost', 'LIVE_VERIFIED',            'luhm-os-harness-green: LIVE, MCP endpoint verified end-to-end over valid TLS (Nov 22). Interim only; the self-host replaces it when the box exists.');

-- ---- C8. API local cache: the degradation layer ----------------------------
-- Doctrine (Nov 23 cast pass): degrade from remote APIs to a local
-- filesystem cache for quick grabs — avoid remote transceiving except
-- when we have to. The cache holds FILES on the local filesystem; this
-- table holds the digest + pointer (storage law), never the payload.
CREATE TABLE IF NOT EXISTS apiLocalCache(
  cacheId INTEGER PRIMARY KEY AUTOINCREMENT,
  apiName TEXT NOT NULL,
  remoteRef TEXT NOT NULL,
  localPath TEXT NOT NULL,
  sigHex TEXT CHECK(sigHex IS NULL OR (length(sigHex) BETWEEN 128 AND 264 AND sigHex NOT GLOB '*[^0-9a-f]*')), -- AMENDED 2026-11-30: ECDSA signature receipt, was sha256
  fetchedAt TEXT,
  ttlSeconds INTEGER CHECK(ttlSeconds IS NULL OR ttlSeconds >= 0),
  status TEXT NOT NULL DEFAULT 'UNKNOWN' CHECK(status IN ('UNKNOWN','CACHED','STALE','EVICTED')),
  UNIQUE(apiName, remoteRef)
) STRICT;
CREATE INDEX IF NOT EXISTS cacheLookup ON apiLocalCache(apiName, status, fetchedAt);
-- No seed rows: nothing has been cached through this table yet.

-- ---- C9. Firmware registry: the hex layer's stated purpose -----------------
-- Samsung firmware with mainline kernels + Android firmware / flavor
-- testing routes, via the Samsung development program (Professor, Nov 23).
-- Every row seeds UNKNOWN/planned: no firmware registry, device record,
-- or testing-route receipt exists in canon.
CREATE TABLE IF NOT EXISTS firmwareRegistry(
  fwId INTEGER PRIMARY KEY AUTOINCREMENT,
  vendor TEXT NOT NULL,
  line TEXT NOT NULL CHECK(line IN ('samsung-firmware','mainline-kernel','android-flavor')),
  flavor TEXT NOT NULL,
  hexKey TEXT REFERENCES hexRegistry(hexKey),
  status TEXT NOT NULL DEFAULT 'UNKNOWN' CHECK(status IN ('UNKNOWN','PLANNED','REGISTERED','TESTING','VERIFIED')),
  notes TEXT
) STRICT;

INSERT OR IGNORE INTO firmwareRegistry(vendor, line, flavor, hexKey, status, notes) VALUES
  ('Samsung', 'samsung-firmware', 'Samsung firmware via the Samsung development program', NULL, 'PLANNED', 'The hexadecimal layer exists to work with Samsung firmware (Professor, Nov 23). No device or image registered; the only device-side identity on file is the Android candidate package on the S24 FE class device, physical proof PENDING.'),
  ('Samsung', 'mainline-kernel',  'Mainline kernel line for Samsung hardware',            NULL, 'PLANNED', 'Paired with the Samsung firmware line per the Professor''s statement of the hex layer''s purpose. No kernel source, config, or build exists in canon (machine-layer spec: custom kernel UNSCOPED).'),
  ('Android', 'android-flavor',   'Android flavor testing routes (new flavors)',          NULL, 'UNKNOWN', 'Testing routes for new Android flavors, wanted via the developer program. No route, enrollment receipt, or test record exists.');

-- ---- C10. Cabinet registry: the asset cabinets ------------------------------
-- "We need the cabinets full" (Operation Titan readiness). No completeness
-- metric exists in canon, so fillState defaults to UNKNOWN and no row may
-- claim FULL without a Professor-defined measure. estimatedSizeGbFstr is
-- the *_fstr convention at work: a float carried as a string, as remote
-- file services quote sizes — TEXT by type, numeric by CHECK.
CREATE TABLE IF NOT EXISTS cabinetRegistry(
  cabinetId TEXT PRIMARY KEY,
  displayName TEXT NOT NULL,
  locationRef TEXT NOT NULL,
  fillState TEXT NOT NULL DEFAULT 'UNKNOWN' CHECK(fillState IN ('UNKNOWN','PARTIAL','FULL')),
  estimatedSizeGbFstr TEXT CHECK(estimatedSizeGbFstr IS NULL OR (estimatedSizeGbFstr NOT GLOB '*[^0-9.eE+-]*' AND estimatedSizeGbFstr GLOB '*[0-9]*')),
  completenessNote TEXT NOT NULL,
  notes TEXT
) STRICT;

INSERT OR IGNORE INTO cabinetRegistry(cabinetId, displayName, locationRef, fillState, estimatedSizeGbFstr, completenessNote, notes) VALUES
  ('drive-art-cabinet',        'Drive Art Cabinet',        'googleDriveDurable (owner-controlled private Drive art cabinet)', 'UNKNOWN', NULL, 'No completeness metric exists; FULL may not be claimed until the Professor defines the measure.', 'The cabinet the repo artAssets/ manifests point into. Donor/private art rides the blue lane.'),
  ('luhm-asset-studio-starter', 'LuHmAssetStudioStarter', 'LuHmAssetStudioStarterV1.zip (Drive archive, manifest-pinned from repo)', 'UNKNOWN', NULL, 'No completeness metric exists; inventory is manifest-pinned (110 files) but pinned is not the same as full.', '110 files hash-pinned in repo manifests, all publicApproved: false, PRIVATE_DRIVE_OWNER_ONLY.');

-- ============================================================================
-- End of pack. Reminder: CANDIDATE / PROPOSED lane. Nothing here is live.
-- ============================================================================

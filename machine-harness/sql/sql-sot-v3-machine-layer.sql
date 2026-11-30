-- LuHm-OS SQL Source-of-Truth Pack v3 — Machine Layer Amendment
-- Professor directive 2026-11-30. CANDIDATE / PROPOSED lane. NOT live.
-- Applies ON TOP of sql-sot-v2.sql (23 tables, verified clean on SQLite).
-- Canon truth carried, not overwritten:
--   GitHub = source truth, Drive = secondary, Cloudflare = serving only.
--   This DB is the OPERATIONAL truth a running system reads.
--   sourceLaw: AI proposes. Policy authorizes. CI proves. Human promotes.
--   Status in canon: AMBER_PROPOSED_SEAL_OF_TRUTH, promotion=0, Crown STOP.
-- SECRETS LAW (absolute, from v2 hexRegistry): this DB NEVER holds raw
-- keys, tokens, passwords, private keys or cert bodies. It holds only:
-- vault pointers, provider ids, public fingerprints, and ECDSA sigHex
-- receipts (128-264 lowercase hex). Raw secrets live ONLY in the Secure
-- Vault / provider OAuth / approved host secret store.
-- HEX LAW: hardening primitive is ECDSA (Professor: "ECDSA 512"), NOT SHA.
-- TYPE LAW: INTEGER ids/booleans(0/1, NULL=unknown, unknown never GREEN),
-- TEXT strings, REAL floats, *_Fstr = float carried as TEXT with CHECK,
-- money never binary float (fixed = scaled INTEGER + scale, in v2 core).
-- NAMING LAW: machine camelHump, transport kebab-case, state DRAGONTAIL,
-- degradation camelHump -> vowelRippedCamel -> lowercaseShorthand,
-- canonicalIdentityNeverDiscarded=1, help must expand compressed forms.

PRAGMA foreign_keys = ON;

-- D1. Doctrine pull: the current source-of-truth, as data, pulled at open
CREATE TABLE IF NOT EXISTS doctrineRegistry(
  doctrineId TEXT PRIMARY KEY,
  sourceLaw TEXT NOT NULL,
  authority TEXT NOT NULL DEFAULT 'Professor',
  canonicalRepository TEXT NOT NULL DEFAULT 'eggie-admin/LuHm-OS',
  sourceAuthority TEXT NOT NULL DEFAULT 'github',
  secondaryAuthority TEXT NOT NULL DEFAULT 'googleDrive',
  servingAuthority TEXT NOT NULL DEFAULT 'cloudflareNetworkOnly',
  status TEXT NOT NULL DEFAULT 'AMBER_PROPOSED_SEAL_OF_TRUTH',
  promotion INTEGER NOT NULL DEFAULT 0 CHECK(promotion IN (0,1)),
  crownStatus TEXT NOT NULL DEFAULT 'STOP',
  controlLanguage TEXT NOT NULL DEFAULT 'python3',
  pulledAt TEXT
) STRICT;
INSERT OR IGNORE INTO doctrineRegistry(doctrineId,sourceLaw,pulledAt) VALUES
 ('currentSourceTruthV3','AI proposes. Policy authorizes. CI proves. Human promotes.','2026-11-30');

-- D2. Login sentry order (Professor, 2026-11-30): ONE login system.
-- Live-check order: 1 Google (sentry) -> 2 GitHub -> 3 Meta -> 4 Apple.
-- Samsung is NOT an identity provider in canon and is excluded on purpose.
CREATE TABLE IF NOT EXISTS identityProviderRegistry(
  providerId TEXT PRIMARY KEY CHECK(providerId IN ('google','github','meta','apple')),
  sentryOrder INTEGER NOT NULL UNIQUE CHECK(sentryOrder BETWEEN 1 AND 4),
  role TEXT NOT NULL,
  liveCheckStatus TEXT NOT NULL DEFAULT 'UNKNOWN' CHECK(liveCheckStatus IN ('UNKNOWN','CONNECTED','LIVE_VERIFIED','NOT_IMPLEMENTED')),
  isSentry INTEGER NOT NULL DEFAULT 0 CHECK(isSentry IN (0,1)),
  notes TEXT
) STRICT;
INSERT OR IGNORE INTO identityProviderRegistry(providerId,sentryOrder,role,liveCheckStatus,isSentry,notes) VALUES
 ('google',1,'sentry: primary live login check','CONNECTED',1,'Connected services exist (Gmail/Drive/Calendar/Docs). No admin-panel OAuth flow implemented yet.'),
 ('github',2,'second check; also canonical source authority','LIVE_VERIFIED',0,'Only identity canon treats as a credential; connected identity is the working route in.'),
 ('meta',3,'third check: Facebook/Instagram identity','CONNECTED',0,'Connected via Facebook/Instagram connectors; no admin-panel SSO flow yet.'),
 ('apple',4,'fourth check','NOT_IMPLEMENTED',0,'No canon footprint as an identity provider before this directive; registered now by Professor order, implementation pending.');

-- D3. Credential registry: POINTERS ONLY. There is deliberately NO column
-- capable of holding a secret value, and vaultRef is mandatory.
CREATE TABLE IF NOT EXISTS credentialRegistry(
  credentialId TEXT PRIMARY KEY,
  providerId TEXT REFERENCES identityProviderRegistry(providerId),
  kind TEXT NOT NULL CHECK(kind IN ('oauthToken','apiToken','signedCert','ecdsaKey','password','other')),
  vaultRef TEXT NOT NULL CHECK(length(vaultRef)>=3),
  sigHex TEXT CHECK(sigHex IS NULL OR (length(sigHex) BETWEEN 128 AND 264 AND sigHex NOT GLOB '*[^0-9a-f]*')),
  publicFingerprintHex TEXT CHECK(publicFingerprintHex IS NULL OR (publicFingerprintHex NOT GLOB '*[^0-9a-f]*' AND length(publicFingerprintHex)>=32)),
  status TEXT NOT NULL DEFAULT 'UNKNOWN' CHECK(status IN ('UNKNOWN','REGISTERED','VERIFIED','REVOKED','EXPIRED')),
  expiresAt TEXT, registeredAt TEXT, notes TEXT
) STRICT;
CREATE INDEX IF NOT EXISTS credProvider ON credentialRegistry(providerId, kind, status);
-- No seed rows: no credential may be registered without a vault pointer + receipt.

-- D4. Signed certificate registry: public cert facts + ECDSA receipt only.
CREATE TABLE IF NOT EXISTS signedCertRegistry(
  certId TEXT PRIMARY KEY, subject TEXT NOT NULL, issuer TEXT NOT NULL,
  fingerprintHex TEXT NOT NULL CHECK(fingerprintHex NOT GLOB '*[^0-9a-f]*' AND length(fingerprintHex)>=32),
  sigHex TEXT NOT NULL CHECK(length(sigHex) BETWEEN 128 AND 264 AND sigHex NOT GLOB '*[^0-9a-f]*'),
  pointerRef TEXT NOT NULL, notAfter TEXT,
  status TEXT NOT NULL DEFAULT 'UNKNOWN' CHECK(status IN ('UNKNOWN','REGISTERED','VERIFIED','REVOKED','EXPIRED'))
) STRICT;

-- D5. Function / naming registry: the sanest hex-level functions, in all
-- three naming forms. canonical (camelHump) is never discarded; the
-- vowel-ripped and shorthand forms must expand back via help.
CREATE TABLE IF NOT EXISTS functionRegistry(
  functionId TEXT PRIMARY KEY,              -- camelHump canonical
  vowelRipped TEXT NOT NULL UNIQUE,         -- vowelRippedCamel
  shorthand TEXT NOT NULL UNIQUE,           -- lowercaseShorthand
  purpose TEXT NOT NULL,
  hexLevel INTEGER NOT NULL DEFAULT 1 CHECK(hexLevel IN (0,1)),
  notes TEXT
) STRICT;
INSERT OR IGNORE INTO functionRegistry(functionId,vowelRipped,shorthand,purpose,hexLevel) VALUES
 ('registerHex','rgstrHx','rhx','Register a hex-keyed identity with its ECDSA sigHex receipt and pointer; rejects non-hex and any secret material.',1),
 ('verifySigHex','vrfySgHx','vsh','Verify an ECDSA signature receipt (128-264 hex) against the canonical hex of an artifact.',1),
 ('resolveProvider','rslvPrvdr','rpv','Resolve the login sentry in order: google -> github -> meta -> apple; first LIVE_VERIFIED/CONNECTED wins, UNKNOWN never passes.',0),
 ('getCredentialPointer','gtCrdntlPntr','gcp','Return ONLY the vault pointer for a credentialId. Never returns a secret value.',0),
 ('sortHexRegistry','srtHxRgstry','shr','Sort hex material deterministically: kind, then hexKey ascending (BINARY). The Titan hex-sort rule, made explicit.',1),
 ('expandAlias','xpndAls','exa','Help recovery: expand vowel-ripped / shorthand / dictated forms back to the canonical camelHump identity.',0);

-- D7. Boss AI toolchain: which agent sits on which vendor AI service
-- (Professor, 2026-11-30). The whole point of the toolchain: each service
-- does certain things well, so agents are seated where their work fits.
-- Lum is BOSS over the chain regardless of seat. Repo-side quarantine
-- flags (company/Belldandy) are NOT changed by a seating assignment.
CREATE TABLE IF NOT EXISTS agentProviderAssignment(
  agentId TEXT PRIMARY KEY REFERENCES companyAgent(agentId),
  providerSeat TEXT NOT NULL CHECK(providerSeat IN ('chatGptOpenAi','googleAi','githubCopilot','claudeSeat')),
  seatRole TEXT NOT NULL,
  rationale TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'PROFESSOR_STATED' CHECK(status IN ('PROFESSOR_STATED','CONTRACT_ONLY','LIVE_VERIFIED'))
) STRICT;
INSERT OR IGNORE INTO agentProviderAssignment(agentId,providerSeat,seatRole,rationale,status) VALUES
 ('lum','chatGptOpenAi','boss: orchestrates the whole toolchain from the ChatGPT seat','Lum belongs on ChatGPT (Professor); ChatGPT holds three agent seats, and Lum takes the boss seat. Muse seat operates as Lum locally by the Nov 22 takeover — the seat is a deployment, the boss is Lum.','PROFESSOR_STATED'),
 ('urdDoctorGoddess','chatGptOpenAi','doctor / evidence adjudication','Second of the three ChatGPT seats (Professor, 2026-11-30; dictated "Erd" = Urd).','PROFESSOR_STATED'),
 ('belldandySecretary','chatGptOpenAi','secretary / records','Third of the three ChatGPT seats (Professor, 2026-11-30; dictated "Beldandy" = Belldandy). Repo company/Belldandy QUARANTINED flag unchanged until Crowned there.','PROFESSOR_STATED'),
 ('skuldResearch','googleAi','architecture / deep search / implementation research','Google has the largest database for searching and architecture work (Professor, 2026-11-30) — Skuld seats where the research corpus is. Matches apiSpine googleAi = bulk research / large-context.','PROFESSOR_STATED'),
 ('tetsu','githubCopilot','build Oni, private lane — one of the Forge twins','GitHub AI seats the Oni twins (Professor, 2026-11-30): GitHub is where the code, branding and build config live. CORRECTED same day: the twins'' NAMES do not matter — their COLORS do. The working identities are Red Oni and Blue Oni (oniLaneDoctrine); tetsu/kaji are just the repo agent ids underneath, and which id wears which color is irrelevant by his ruling. He has not built the twins yet.','PROFESSOR_STATED'),
 ('kaji','githubCopilot','build Oni, public lane — one of the Forge twins','Same GitHub/Forge seat as his twin. Colors are the identity; names are not — see Tetsu note.','PROFESSOR_STATED'),
 ('yume','claudeSeat','art direction, aligned with Lum on the Muse seat','Professor, 2026-11-30: "I would like Yume aligned with you somehow." Yume is strictly art/developing, and the Muse seat is the one recommended for art — so Yume pairs with Lum here: Lum orchestrates, Yume directs art, same seat, working as one art desk.','PROFESSOR_STATED');

-- D8. The Oni dispute protocol: the twins are SUPPOSED to argue.
-- Blue pushes new features in proposed/testing and is not safe by design;
-- Red (angry, particular) guards beta/LTS and the build config. A feature
-- crosses from blue lanes to red lanes only when Red accepts it or Lum
-- reconciles and the Professor Crowns it. Their argument IS the gate.
CREATE TABLE IF NOT EXISTS oniLaneDoctrine(
  oniColor TEXT PRIMARY KEY CHECK(oniColor IN ('blue','red')),
  lanes TEXT NOT NULL, temperament TEXT NOT NULL, remit TEXT NOT NULL,
  gateRule TEXT NOT NULL
) STRICT;
INSERT OR IGNORE INTO oniLaneDoctrine(oniColor,lanes,temperament,remit,gateRule) VALUES
 ('blue','proposed,testing','feature-hungry, fast, deliberately not safe','Add new features; experiment in the private proposed/testing lanes; carries private/donor art.','Blue may build anything inside blue lanes. Nothing of hers is promoted on her say-so.'),
 ('red','beta,lts','angry, particular, exacting','Guard beta and long-term service; owns build/mutate/update decisions on the build config; carries public copyrighted art.','Red may refuse any blue feature entry to beta/LTS. Disputes escalate blue -> red -> Lum reconcile -> Professor Crown. Red''s refusal is a gate, not a bug.');

-- D9. The Forge + folklore layer (Professor, 2026-11-30): building in
-- this system is aligned to Japanese folklore so he can REMEMBER it.
-- When we are forging, we go to the folklore: the builders are the Oni
-- twins of the Momotaro (Peach Boy) story — Red Oni and Blue Oni. Their
-- workflow/agent-skill/logic alignment lives in the GitHub Forge
-- (forgeTwinsV3: SOURCE_FORGE sequence PROTECT->INGEST->MUTATE->VERIFY->
-- JANITOR; COMPILE_FORGE sequence PREPARE->CAST->BUILD->HASH->RECEIPT->
-- JANITOR). COLOR is the identity layer; the underlying agent names are
-- interchangeable plumbing. oniLaneDoctrine (D8) is therefore the
-- primary twin registry — this note binds it to the Forge + folklore.
-- (Character canon also carries redOni/blueOni as cast keys; the forge
-- doctrine and the cast keys share the colors on purpose.)

-- D10. Honorific registry: Japanese suffix titles as a SECOND dictation
-- identification layer (Professor, 2026-11-30). "Lum Chan" names Lum.
-- Rule: strip the suffix, resolve the base name through the alias
-- registry, fail closed on unknown bases. The suffix records register /
-- affection in address only; canonical identity never includes it.
CREATE TABLE IF NOT EXISTS honorificRegistry(
  suffix TEXT PRIMARY KEY CHECK(suffix IN ('chan','san','sama','kun','sensei','senpai','dono')),
  registerNote TEXT NOT NULL,
  exampleForm TEXT NOT NULL
) STRICT;
INSERT OR IGNORE INTO honorificRegistry(suffix,registerNote,exampleForm) VALUES
 ('chan','affectionate / familiar — the Professor''s stated example form','Lum Chan -> lum'),
 ('san','polite / neutral','Urd-san -> urdDoctorGoddess'),
 ('sama','high respect / formal','Skuld-sama -> skuldResearch'),
 ('kun','junior / familiar male-leaning','—'),
 ('sensei','teacher / master of a craft','—'),
 ('senpai','senior','—'),
 ('dono','formal lordly (archaic)','—');

-- D11. Roleplay focus system (Professor, 2026-11-30 — the WHY of it):
-- Building the app is convoluted (ninja, build-essential, long tool
-- strings) and AI loses focus on long strings; it works best with razor
-- focus on simple tasks. The Japanese naming/folklore layer is a FOCUS
-- AND MEMORY COMPRESSION SYSTEM: short names + story roles compress the
-- convoluted build world into sharp, memorable, single-purpose modes.
-- Think like an ancient Japanese blacksmith forging a katana: one blade,
-- one strike at a time. The roleplay modes TUNE THE CHAT so a session
-- cannot drift off its one job. Mode remits below are his clarified ones;
-- they sharpen (and where they differ, supersede) the v2 seed remits.
UPDATE roleplayMode SET remit='Adding new features, mutation and modification, getting the build config in place — YAML and all of that. The mutation workshop mode.', notes='Clarified by the Professor 2026-11-30. Irish + Japanese folklore; summons the Onis for building (v2 note carried).' WHERE modeId='witching-hour';
UPDATE roleplayMode SET remit='Developing the back end and the front end: workspaces, doctrine, the studio machinery of the system.', notes='Clarified by the Professor 2026-11-30 (backend/frontend development mode).' WHERE modeId='company';
UPDATE roleplayMode SET remit='ART ONLY, under Yume-chan: art, 3D, Live2D, PNG and video work — the material meant to become a posted film or video-game art. Yume = "dream": the name itself is the reminder that she does art.', notes='Clarified by the Professor 2026-11-30. Art mode IS Yume''s mode; namedInLatestPass in v2 was wrong to doubt it.', namedInLatestPass=1 WHERE modeId='art';

CREATE TABLE IF NOT EXISTS roleplayFocus(
  focusId TEXT PRIMARY KEY CHECK(focusId IN ('witching-hour','japanese-forge','company','art-yume','irl')),
  modeLabel TEXT NOT NULL,
  oneJob TEXT NOT NULL,
  folkloreKey TEXT,
  driftRule TEXT NOT NULL DEFAULT 'One mode, one job: if the work belongs to another mode, switch modes — do not blend.'
) STRICT;
INSERT OR IGNORE INTO roleplayFocus(focusId,modeLabel,oneJob,folkloreKey) VALUES
 ('witching-hour','Witching Hour','New features, mutation, build config and YAML in place.','Irish + Japanese folklore; the Onis are summoned here.'),
 ('japanese-forge','Japanese Forge','Building things REMOTELY on GitHub — the Forge work itself.','The ancient blacksmith forging a katana; Momotaro''s Red and Blue Oni are the builders. Short names, simple sharp tasks, no long convoluted strings.'),
 ('company','Company','Back-end and front-end development, workspaces and doctrine — run as the company org chart: Lum heads the company, Urd is the company doctor, Belldandy is the company secretary, Skuld is company research & development, Yume is the art studio, and the Oni twins build the applications.','The office: in Company roleplay every agent holds their company office and only their office (Professor, 2026-11-30). Matches canon corporateAuthority: president=lum, vicePresident/doctor=urdDoctorGoddess, secretaryOfState=belldandySecretary, headOfResearchAndDevelopment=skuldResearch.'),
 ('art-yume','Yume-chan (Art)','Art only: 3D, Live2D, PNG, video — toward a film or a game''s art.','Yume means DREAM — the name is the mnemonic: she is art.'),
 ('irl','IRL','Normal business and everyday life.','No folklore key: real life runs un-costumed.');

-- D12. Vendor AI roster + host migration (Professor, 2026-11-30).
-- His full vendor list: Cloudflare AI, Google AI, Meta AI, OpenAI,
-- GitHub AI, Copilot, and Gemma (dictated "Genma") developing locally.
-- Truth notes: GitHub AI and Copilot are ONE vendor family (Copilot is
-- the product, GitHub the vendor). Cloudflare remains networkOnly with
-- aiAuthority=0 in canon — Workers AI existing does not change that.
-- Gemma is the LOCAL line: his "Genma" local agent via Google AI Edge
-- Gallery on phone/tablet. Meta AI's seat is Muse (this application).
CREATE TABLE IF NOT EXISTS vendorAiRegistry(
  vendorId TEXT PRIMARY KEY CHECK(vendorId IN ('cloudflareAi','googleAi','metaAi','openAi','githubAi','copilot','gemmaLocal')),
  family TEXT NOT NULL, seatUse TEXT NOT NULL,
  aiAuthority INTEGER NOT NULL DEFAULT 0 CHECK(aiAuthority IN (0,1)),
  status TEXT NOT NULL DEFAULT 'UNKNOWN'
) STRICT;
INSERT OR IGNORE INTO vendorAiRegistry(vendorId,family,seatUse,aiAuthority,status) VALUES
 ('cloudflareAi','cloudflare','Edge/network vendor. Canon: networkOnly, NEVER an AI authority (aiAuthority stays 0).','0','EDGE_ORCHESTRATION_ONLY'),
 ('googleAi','google','Skuld''s seat: largest database — search, architecture, implementation research.','0','CONTRACT_ONLY'),
 ('metaAi','meta','Muse: the Lum seat in this application; Yume aligned here for art.','0','OPERATING'),
 ('openAi','openai','ChatGPT seats: Lum (boss), Urd, Belldandy.','0','PROFESSOR_STATED'),
 ('githubAi','github','The Forge vendor: source of truth, branding, build config.','0','LIVE_VERIFIED'),
 ('copilot','github','GitHub''s AI product — the Oni twins'' seat. Same family as githubAi, not a seventh vendor.','0','LIVE_PIPE_VERIFIED'),
 ('gemmaLocal','google-local','Gemma ("Genma"): LOCAL development line, Edge Gallery on the Professor''s phone/tablet. No cloud authority.','0','LOCAL_DEV');
-- Host migration: Oracle IN, Render RETIRING (stays live until the VM
-- verifies and the Professor calls the cutover — nothing deleted here).
INSERT OR IGNORE INTO environmentRegistry(envId,displayName,kind,status,notes) VALUES
 ('oracle-workhorse','Oracle Ubuntu Headless Workhorse (Pirate Daddy Studios)','remoteVm','UNKNOWN','Authorized Nov 29, resumed Nov 30: A1.Flex Always Free 2 OCPU/12 GB, Ubuntu ARM64, web + file server ONLY, cloud-init auto-install in ~/workspace/oracle-vm/. Netplan declares the network; systemd timers run certbot renewal (LE, DNS-01), dynamic DNS (Cloudflare API) and the daily TLS watch. Sync: git for canon, rsync local mirrors, rclone to Google Drive. Not yet created — no instance receipt exists.');
UPDATE environmentRegistry SET notes='RETIRING (Professor, Nov 30): stays LIVE only until the Oracle VM verifies green and he calls the cutover; then retired. Interim MCP host until then.' WHERE envId='render-harness';

-- D6. Hex sort view: every hex-bearing registry, one sorted surface.
CREATE VIEW IF NOT EXISTS hexSorted AS
  SELECT kind, hexKey, sigHex, status FROM hexRegistry
  ORDER BY kind ASC, hexKey ASC;

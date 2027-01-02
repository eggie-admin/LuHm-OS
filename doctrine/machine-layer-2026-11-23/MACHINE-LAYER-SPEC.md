# Machine Layer Spec — LuHm-OS 4×4, Layer 1 (sealed candidate record)

> **Status: CANDIDATE / PROPOSED lane. Crown: STOP. NOT deployed.**
> No host for this layer exists yet. The only live machine-layer surface today is the interim Render harness serving the MCP endpoint; everything else in this document is design, doctrine, or candidate source. Nothing in this spec promotes, merges, publishes, or changes any vendor state.
> **Source identity:** eggie-admin/LuHm-OS @ main `b62c9c4f2c3dde8471b6b6055b91109ac36f45e3` (CANON_BRIEF.md; RECONCILIATION-2026-11-22.md, Loop 1).
> **Recorded:** 2026-11-23, from the Professor's machine-layer directive of the same day. Companion files: `RECONCILIATION.md` (claim-by-claim truth matrix), `SOURCE-OF-TRUTH-ADDENDUM.md` (one-page current truth).
> **Law that governs this spec:** "AI proposes. Policy authorizes. Deterministic evidence proves (CI proves). Professor promotes." Working lane PROPOSED_ONLY; UNKNOWN is never GREEN (CANON_BRIEF.md §1).

---

## 1. Purpose and scope

The machine layer is layer 1 of the Professor's 4×4 system: the stratum that is meant to run **without human interaction** — SQL system, environment, firmware registration, and custom kernel — feeding a public static HTML frontend at the canonical FQDN and holding the state every higher layer reads. This spec defines that layer's components, data flow, and automation boundary **as a candidate**. Where the directive names something canon has no artifact for, the entry is included with its true evidence state rather than an invented design.

Layer 2 (command line: Ubuntu, GIMP, NGINX, Python, Godot 4, Blender, Unity) is out of scope for this spec except as the interface list in §7.

## 2. Components

### 2.1 SQL typed-lane ledger — the system of record for state

- **Design (canon):** `doctrine/typedFourLaneSqlV1.json`, state SOURCE_CANDIDATE_ONLY. Four typed lanes over one ledger table `streamEvent` (keyed by eventId / taskId / sourceRef / scopeId / workerId / sequenceId / eighthNote / observedAt; one scoped atomic event per transaction):
  - tier 0 `numericStream` — signedInt64 / fixed-scale; money never binary float
  - tier 1 `textStream` — bounded UTF-8, sourceRef, artifactPointer; no large binaries in the DB
  - tier 2 `booleanStream` — true / false / unknownNull; `unknownIsGreen: false`
  - tier 3 `aiManifestStream` — bounded tasks / capabilities / evidence refs; `selfApproval: false`
  (CANON_BRIEF.md §6.)
- **DDL on file (all candidate, all under `host/api/`):** `typedLanesV1.sql` (SQLite STRICT local stub — its own header says "never live production DDL"; aiManifestStream authority columns CHECK-locked to 0), `typedPostgresReviewV1.sql` (Postgres port, REVIEW ONLY), `creatorStudioV1.sql`, `studioRegistrySqliteV1.sql`, `yumeVideoJobSchemaV1.sql` (DBA-applied to an existing approved DB only) (CANON_BRIEF.md §6).
- **Extended candidate pack:** `~/workspace/luhm-dev/typed-lanes-full.sql` carries the typed core verbatim in substance (Part A) plus a company/workflow extension in the same style (Part B: `companyAgent` roster table, `taskEnvelope` + `taskTransition` workflow ledger with GREEN gated on `crownStop = 1`, `providerReceipt` for the `luhmOs.providerExecutionReceipt.v1` schema). Its header states the rule plainly: applying it to any live database is a Crown decision (typed-lanes-full.sql, header + Part B).
- **Admin tooling (canon's own naming):** Datasette default-deny for SQLite; pgAdmin behind an authenticated private proxy for Postgres (CANON_BRIEF.md §6, on `typedFourLaneSqlV1.json`). The Professor's framing names the **phpMyAdmin approach** (MySQL/MariaDB) with a Python mutation of it (MEMORY.md, Oct 23, 2026 account; Nov 22, 2026 clone record: "no live phpMyAdmin connection exists"). phpMyAdmin appears nowhere in canon; the divergence is recorded, not resolved, in RECONCILIATION.md row 2.
- **Evidence state: NOT LIVE.** `liveInstalled: false`, `runtimeDatabase: false` (CANON_BRIEF.md §6). There is no live database connection of any flavor. The only doctrine databases that exist are Oct 4, 2026 SQLite copies in Google Drive (CANON_BRIEF.md §6, §9).

### 2.2 Python mutation & admin service — the only hands the layer has

- **Language law:** Python 3 is the canonical AI control language; JavaScript is a presentation adapter; shell is build glue (CANON_BRIEF.md §2).
- **Mutation actor (canon):** Kugi, the deterministic mutation edge — PLAN_ONLY, bounded envelopes + receipts only. Urd is READ_ONLY and never mutates; Lum plans and routes (CANON_BRIEF.md §2). Any "Python mutation" service in this layer operates as Kugi-class work: bounded, enveloped (aiTaskManifest V2), receipt-producing, never self-approving (manifest authority is `{mutation: false, green: false, crown: false}` at issue time — CANON_BRIEF.md §4).
- **Routing:** the API spine (`doctrine/apiSpineV1.json`, SOURCE_CONFIGURED_CANDIDATE) defines the flow: normalizeIntent → resolveRequiredCapabilities → reuseCurrentReceipts → preferDeterministicLocal → selectEligibleProviderAdapter → budget/entitlement gate → executeBoundedTask → normalizeProviderReceipt → urdAdjudicate → lumReconcile → belldandyPersist, under the stable receipt schema `luhmOs.providerExecutionReceipt.v1` (CANON_BRIEF.md §5).
- **Evidence state: PLANNER ONLY.** `host/api/luhmApiSpine.py` resolves capabilities and validates receipts with `providerExecutionProven: False` hardcoded. There are no adapter implementations and **no HTTP API server** in `host/api` (CANON_BRIEF.md §5). The mutation/admin service this spec describes is therefore a candidate shape on top of a validator, not a running service. The Veo worker (`host/api/luhmVideoJobWorker.py`) is Crown-gated candidate source, not deployed (CANON_BRIEF.md §6).

### 2.3 Admin panel & the WordPress / phpBB / phpMyAdmin role-map

The directive imagines admin tooling as WordPress + phpBB + phpMyAdmin "mutated together" behind a robust admin panel. **None of the three products appears anywhere in canon, and no admin panel exists** (RECONCILIATION.md row 4, row 10). What this spec can honestly define is the *roles* those products name, mapped onto canon components:

| Role the directive names | Canon component that holds the role | State |
|---|---|---|
| Content/presentation admin (WordPress role) | Static publication pipeline (§2.4) + plugin cockpit (read-only today) | Candidate |
| Community/forum (phpBB role) | No canon component. No forum exists in doctrine, code, or backlog | ABSENT — unscoped |
| Database admin (phpMyAdmin role) | Datasette (SQLite) / pgAdmin behind authenticated private proxy, per doctrine | Named in doctrine; not installed |
| Panel surface itself | `system.` private-portal candidate (§2.5) behind SSO (§2.6) — **not** a public-frontend surface | Candidate hostname; not built |

The nearest live relative is the luhm-os plugin's read-only MCP cockpit: capabilities `["Read"]` only, no uploads, no server-side edits, no publication authority (CANON_BRIEF.md §7).

### 2.4 Static HTML publication to Cloudflare

- **Pipeline (per storage law + covenant):** build in an ephemeral workspace → hash and verify → copy durable binaries to Google Drive → record the Drive pointer + digest in GitHub → transport copies only when needed → garbage-collect the ephemeral build (CANON_BRIEF.md §3). Static HTML is a transport/publication artifact of that pipeline, never a source of truth.
- **Serving:** Cloudflare is the edge — network authority only, never an AI authority (CANON_BRIEF.md §3; alignment-2026-11-22/SOURCE-OF-TRUTH-SNAPSHOT.md). Zone posture is verified: SSL strict, Always Use HTTPS on, min TLS 1.2, TLS 1.3 zrt, automatic HTTPS rewrites on (RECONCILIATION-2026-11-22.md, Loop 1; VENDOR-ALIGNMENT.md, Cloudflare #2).
- **Evidence state: NOTHING IS PUBLISHED AT THE APEX.** The apex A record points at a dead origin (130.211.231.173) and the site is down until a host exists (VENDOR-ALIGNMENT.md, Cloudflare #12; MEMORY.md, Nov 21, 2026). Candidate static artifacts exist in the workspace (e.g. the luhm-dev cockpit) but are unpublished working files, not a frontend.

### 2.5 FQDN / DNS shape — eggiebagelface.art

Canonical FQDN: **eggiebagelface.art** (zone `b21a15cbc3085d63da0ae0097435515b`, active, Cloudflare NS `mack`/`tina`) (RECONCILIATION-2026-11-22.md, Loop 1).

| Hostname | Intended role in this layer | Verified state (Nov 22, 2026) |
|---|---|---|
| `eggiebagelface.art` (apex) | Public static HTML frontend | A → 130.211.231.173, DNS-only, **dead origin**; record correctly untouched (VENDOR-ALIGNMENT.md #12) |
| `www` | Frontend alias | CNAME → apex, DNS-only — **exists** (RECONCILIATION Loop 1) |
| `mcp` | MCP endpoint (machine-layer API surface) | CNAME → `luhm-os-harness-green.onrender.com`, DNS-only — **live**: initialize + tools/list verified over valid TLS; `/healthz` 200 (MEMORY.md, Nov 22, 2026; VENDOR-ALIGNMENT.md, Render #1) |
| `api` | Candidate API hostname | **Does not exist** in DNS (canon candidate only) (MEMORY.md, Nov 22, 2026 edge audit) |
| `system` | Candidate private portal / admin surface | **Does not exist**; canon's privatePortal candidate, via optional Cloudflare Tunnel, identity + origin-TLS proof required before promotion (VENDOR-ALIGNMENT.md #4, #15) |
| `assets` | Candidate static-asset lane | **Does not exist** (canon candidate only) |
| `dev` | Dev alias | CNAME → apex, DNS-only — exists (RECONCILIATION Loop 1) |
| `fdroid`, `fdroid.luhmos`, `ssh` | Tunnel-published services | Proxied CNAMEs → `cfargotunnel.com` — DNS existence verified; **tunnel health UNKNOWN** (never probed) (VENDOR-ALIGNMENT.md #4) |

Perimeter gaps carried openly (none silently fixed): no AAAA records; no DNSSEC DS at the parent (registrar NameSilo; the DS paste is a Professor-only step); Origin CA certificates: 0; no MX and no mail CNAME (mail was never stood up on the domain); two conflicting apex SPF records that together invalidate SPF; wildcard DKIM with an empty key (VENDOR-ALIGNMENT.md, Cloudflare #5, #7–#11). The `mcp` record is DNS-only per canon (`cloudflareProxy: OFF_UNTIL_COMPAT_PROOF`); the Professor's reverse-proxy wording is an open Crown decision, with the Ubuntu + Tunnel pivot as the recorded superseding direction (RECONCILIATION-2026-11-22.md, Loop 2 #5; Loop 4 step 5).

### 2.6 Admin identity — SSO provider list

The directive: admin login harnessed to **GitHub, Google, Apple, and Samsung**. True states:

| Provider | Canon / evidence state |
|---|---|
| **GitHub** | The only identity canon names as a credential: the API spine's githubCopilot adapter runs on the **connected GitHub identity** (CANON_BRIEF.md §5, §11). Two accounts are connected (eggie-admin default, bigdaddypdfc). This is a connector session, not an SSO implementation for an admin panel. |
| **Google** | Connected services exist (Drive, Docs, Calendar, Gmail — MEMORY.md, Nov 22, 2026 clone record). No OAuth/SSO flow for admin login exists anywhere in canon or code. |
| **Apple** | **No canon footprint.** No Apple identity integration, connector, or doctrine mention as an identity provider. |
| **Samsung** | Present as a patronage target and as the `luhm_samsung_spine_contract` tool / Android beta lane (CANON_BRIEF.md §7, §8) — **not** as an identity provider. No Samsung SSO exists. |

Governing constraint: MCP enterprise scope requires **OAuth 2.1 before any private/write tools, and it is not implemented**; public tools are anonymous read-only (CANON_BRIEF.md §7). Secrets law: credentials live only in an approved host secret store or provider-managed OAuth/connector — never in source, plugin packages, browser JS, or logs (CANON_BRIEF.md §5). **Spec consequence:** the admin panel (§2.3) cannot be specified as reachable until an identity layer exists; the first identity to build on is GitHub, because it is the only one canon already treats as a credential.

### 2.7 Firmware registration

- **Evidence state: NO REGISTRY EXISTS.** No firmware registry, table, service, or record exists in canon, code, or Drive evidence read for this spec.
- Nearest canon artifacts: `studioRegistrySqliteV1.sql` carries rights/owner **gates on firmware publication** — a gate schema, not a registry (CANON_BRIEF.md §6). The Premonition backlog names **firmware alignment across Samsung, Google Android, iOS, and Ubuntu** for a Raspberry Pi fleet (Pico / Zero W / Pi 3-class nodes) as an aspiration (PREMONITION-BACKLOG-2026-11-22.md #6). The one concrete device-side identity on file is the Android candidate: package `art.eggiebagelface.luhmos.testing` v1.0.16-samsunglayout.1, disposable debug signer, physical S24 FE proof PENDING (CANON_BRIEF.md §8).
- **Spec entry (candidate design only):** a firmware-registration record family in the typed-lane style — device identity, image/firmware digest (sha256, per storage law), sourceRef, registration event on `streamEvent` — is a reasonable shape and is recorded here as *proposed design*. It has no schema file, no data, and no deployment. Verdict: **CANDIDATE concept; implementation ABSENT; fleet state UNKNOWN.**

### 2.8 Custom kernel

- **Evidence state: NO canon footprint.** No custom kernel — no source, config, build, version, or doctrine mention — appears anywhere in the grounding record. The self-host direction on file is an **Ubuntu minimal server with Netplan networking** (stock distribution; MEMORY.md, Nov 22, 2026 19:20 EST; PREMONITION-BACKLOG-2026-11-22.md #5), and no document amends that to a custom kernel.
- This entry records the Professor's directive and marks the item **UNSCOPED / UNKNOWN**. Nothing about a kernel is specified here, because specifying one would be inventing it.

### 2.9 Vendor surfaces (the four-way unification)

Per storage law (CANON_BRIEF.md §3), each vendor holds exactly one role in this layer:

- **GitHub = sourceDb** — canonical source authority; Releases/CI artifacts are transport/cache only, never archive.
- **Google Drive = fileServer** — canonical durable binaries, each with a full artifact record (artifactId, filename, sha256, sourceRef, buildRun, createdAt, driveFileIdOrLogicalRef, mimeType, sizeBytes, status).
- **OpenAI = semanticDb** — conversation context, agent state, decisions, references. Never canonical binaries, never secrets. Deployment state: PROPOSED_REMOTE_MCP_STAGED; verified surface is 4 models + the sealed Hydra vector-store corpus (75/75 files) (CANON_BRIEF.md §8; VENDOR-ALIGNMENT.md, OpenAI #1–#4).
- **Cloudflare = the edge** — DNS/TLS/traffic only; never an AI authority (alignment-2026-11-22/SOURCE-OF-TRUTH-SNAPSHOT.md).
- **Render = interim host, not a vendor of record** — `luhm-os-harness-green` is LIVE for the MCP endpoint until the self-host exists; Render internals beyond the public surface are UNKNOWN (no API connector) (VENDOR-ALIGNMENT.md, Render #5).

The Nov 22 convergence run scored this unification **14 ALIGNED / 14 DRIFT / 5 UNKNOWN** across 33 vendor rows, with the authority layer (HEAD, seals, lane, Crown) fully aligned and all drift in deployment-vs-source, perimeter gaps, and queue volume (VENDOR-ALIGNMENT.md, verdict tally).

## 3. Data flow

One pass through the layer, in covenant order (sanityCheck → audit → ingest → mutation → test → apply → continue → deploy, each stage bound to taskId + sourceRef + scopeId — CANON_BRIEF.md §1):

1. **Intake** — a task arrives as an aiTaskManifest V2 envelope (the only current dialect; everything else is legacy, provenance-read only) (CANON_BRIEF.md §4).
2. **Ledger write** — the envelope and every stage transition are recorded on the typed-lane ledger (`streamEvent` + lane tables; in the candidate pack, `taskEnvelope` / `taskTransition`). The ledger points to files; it never becomes the file server (CANON_BRIEF.md §3, §6).
3. **Route** — the API spine resolves capabilities to adapters (OpenAI / Google AI / GitHub Copilot / Hugging Face / Edge Gallery), every entitlement UNKNOWN_UNTIL_PROVIDER_RECEIPT (CANON_BRIEF.md §5).
4. **Mutate (bounded)** — Kugi-class Python mutation inside the envelope's bounds, ephemeral workspace only; durable binaries are hashed and copied to Drive, with the pointer + digest recorded in GitHub (CANON_BRIEF.md §2, §3).
5. **Adjudicate & reconcile** — provider receipts return in the stable receipt schema; Urd adjudicates, Lum reconciles, Belldandy persists (CANON_BRIEF.md §5). RED / UNKNOWN / stale / contradictory evidence stops progression (CANON_BRIEF.md §1).
6. **Publish (candidate only)** — static HTML and transport copies are produced from the verified state; in the PROPOSED lane, "deploy" means deploy-to-proposed-candidate only (CANON_BRIEF.md §1). Base64/ZIP transport is a CI-verified synthetic-fixture proof (`LOCAL_ROUNDTRIP_PASS_EXTERNAL_PROVIDER_BLOCKED`), and RSS/Atom is contract-only — neither is a live pipeline (CANON_BRIEF.md §4).
7. **Serve** — Cloudflare presents the FQDNs (§2.5); the MCP endpoint answers read-only tools anonymously; anything private waits on the unimplemented OAuth 2.1 layer (§2.6).
8. **Crown stop** — the pass ends at REPORT → CROWN_STOP. Signing, publication, promotion, and any GREEN verdict wait for the Professor (typed-lanes-full.sql, `taskEnvelope` CHECK: GREEN requires `crownStop = 1`).

## 4. Automation boundary — what "no human interaction" can honestly mean

The directive asks for a machine layer that runs without human interaction. Canon law bounds that precisely:

**Runs automatically (within an issued envelope):** intake, ledger writes, capability routing, receipt collection and normalization, evidence adjudication support, candidate static builds, read-only serving, status reporting. This is the layer's intended steady state.

**Never automatic (hard stops, by canon):** no hidden async execution; no automatic CAST, merge, publication, signing, exposure, deletion, or Crown (ONI Protocol V2 — CANON_BRIEF.md §1). GREEN never self-issues and never carries across source identities (Everlasting Covenant — CANON_BRIEF.md §1). Company and Belldandy are QUARANTINED with **zero active workers** and `liveProviderDeploymentProven = false`; the roster in §2.2 is contract, not running staff (CANON_BRIEF.md §2).

So the sealed reading of the directive is: **the machine layer operates unattended up to its Crown gates, and stops there by design.** A layer with literally no human gate would contradict the covenant it is supposed to be sealed under; RECONCILIATION.md row 12 carries this as a flagged conflict for the Professor's decision, not a silent reinterpretation.

## 5. Environment & host state

- **Target host (decided Nov 22, 2026, not built):** Ubuntu minimal server, Netplan networking, home base for the MCP server, Python, Go, Blender, GIMP, FFmpeg, and the canon tools — replacing Render as target host; Cloudflare Tunnel is the recorded access pattern (the `fdroid`/`ssh` tunnel CNAMEs are the working precedent) (MEMORY.md, Nov 22, 2026 19:20 EST; RECONCILIATION-2026-11-22.md, Loop 4 step 5).
- **Interim host (live):** Render `luhm-os-harness-green`, MCP only, deployment ahead of repo source (20 live tools vs 15 in `luhmMcpServer.py`) (VENDOR-ALIGNMENT.md, Render #3).
- **Environment registry:** none exists. Environment facts live scattered across vendor records (zone settings, Render service, repo) with no single registry — recorded here as a gap inside the layer's own definition, not filled in.

## 6. What would make any of this deployed

Each item needs a receipt, not an intention: a host receipt (the Ubuntu box exists and answers), a live-database receipt (a DSN-backed connection with the typed-lane DDL applied by Crown decision), an identity receipt (an implemented OAuth/SSO flow), a publication receipt (the apex serving the static frontend over the verified TLS posture), and filed-and-crowned merges for the staged vendor bundles. Until then this spec remains what its header says: a sealed **candidate** record of the machine layer, in the PROPOSED lane, Crown STOP.

## 7. Layer-2 interface list (named only, out of scope)

The machine layer exposes exactly these interfaces upward to the command-line layer (Ubuntu, GIMP, NGINX, Python, Godot 4, Blender, Unity): (a) the typed-lane ledger and its artifact pointers into Drive; (b) the MCP endpoint at `mcp.eggiebagelface.art/mcp` (read-only tool surface); (c) the aiTaskManifest V2 envelope contract; (d) the static-publication target at the apex/`www`; (e) the provider-receipt schema `luhmOs.providerExecutionReceipt.v1`. No layer-2 component is specified, verified, or deployed by this document.

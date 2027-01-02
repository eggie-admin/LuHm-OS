# Source of Truth — Machine Layer Addendum, 2026-11-23

**Placement:** this page sits **beside** `doctrine/currentSourceTruthV3.json`. It does not modify it, `doctrine/SOURCE_OF_TRUTH.json`, or any doctrine file. Both truth files stand exactly as before: **AMBER_PROPOSED_SEAL_OF_TRUTH, promotion false, crownStatus STOP** (CANON_BRIEF.md §8).
**One law:** AI proposes. Policy authorizes. Deterministic evidence proves (CI proves). Professor promotes.
**One lane:** PROPOSED. This addendum promotes nothing; it states the machine layer's current truth in the same style as the Nov 22 aligned snapshot (alignment-2026-11-22/SOURCE-OF-TRUTH-SNAPSHOT.md), from the same grounding record. Companion detail: `MACHINE-LAYER-SPEC.md` (candidate spec), `RECONCILIATION.md` (claim-by-claim matrix) in this folder.

## The machine layer, as it truly stands

**It is a design, not a deployment.** Layer 1 of the 4×4 (SQL system, environment, firmware registration, custom kernel) exists as doctrine, candidate schemas, and this candidate spec. No host runs it: the self-host direction (Ubuntu minimal + Netplan, decided Nov 22, 2026) is unbuilt, and Render remains the interim host for the one live surface (MEMORY.md, Nov 22, 2026 19:20 EST).

**What is proven (receipts exist):**
- GitHub = sourceDb, main at `b62c9c4f2c3dde8471b6b6055b91109ac36f45e3`, verified identical across three audit passes on Nov 22 (SOURCE-OF-TRUTH-SNAPSHOT.md).
- The MCP endpoint `mcp.eggiebagelface.art/mcp` is live on the Render harness: initialize + tools/list verified over valid TLS, `/healthz` 200 — 20 live tools against the repo source's 15, so the deployment is evidence about the deployment only, never about canon (VENDOR-ALIGNMENT.md, Render #1, #3).
- Cloudflare zone posture: active on Cloudflare NS; SSL strict, Always Use HTTPS, min TLS 1.2, TLS 1.3 on; `www` and `dev` CNAMEs → apex exist; two proxied tunnel CNAMEs (`fdroid`, `ssh`) exist (RECONCILIATION-2026-11-22.md, Loop 1).
- OpenAI = semanticDb: 4 models on the project key; the vector store's 75/75 files are the **sealed** Project Hydra corpus — LEGACY_SEALED, provenance-only (VENDOR-ALIGNMENT.md, OpenAI #1–#3).
- The authority layer has zero drift: seals, quarantine (company + Belldandy, zero active workers), and Crown STOP are exactly where canon puts them (VENDOR-ALIGNMENT.md, verdict tally).

**What is candidate (designed, not live):**
- The SQL system: four typed lanes + `streamEvent` ledger in doctrine (SOURCE_CANDIDATE_ONLY); five DDL files, all stubs / review-only / DBA-gated; the extended pack at `~/workspace/luhm-dev/typed-lanes-full.sql`. Doctrine's own flags: `liveInstalled: false`, `runtimeDatabase: false` (CANON_BRIEF.md §6).
- The Python mutation/admin service: language and roles are canon (Python 3; Kugi the bounded mutation edge; the API-spine flow), but the spine is a planner/validator with `providerExecutionProven: False`, no adapters, no HTTP server (CANON_BRIEF.md §2, §5).
- The admin panel, the static-publication pipeline's output, and the `api` / `system` / `assets` hostnames: specified as candidate shape and candidate names; none exists (RECONCILIATION.md rows 5, 8, 10, in this package).
- Firmware registration: a candidate record shape only; the nearest canon artifact is a gate schema on firmware *publication* (CANON_BRIEF.md §6; RECONCILIATION.md row 18).
- Vendor unification: reconciled on paper — 14 ALIGNED / 14 DRIFT / 5 UNKNOWN — with five merge bundles staged locally, unfiled behind a GitHub App permission blocker (403 on ref creation) and uncrowned; a sixth blocked on an uncomputed GLB hash pass (MERGE-EXECUTION.md).

**What does not exist (no footprint in the record):**
- Any live database connection; any phpMyAdmin (canon names Datasette / pgAdmin instead); WordPress; phpBB; any admin panel; any SSO implementation (GitHub is the only identity canon treats as a credential; Apple has no footprint; Samsung is never an identity provider); any environment registry; any mail host on the domain (RECONCILIATION.md rows 2, 4, 10, 11, 20; CANON_BRIEF.md §5–§7).

**What is unknown (not assumed, not filled in):**
- The custom kernel: no source, config, version, or doctrine mention exists anywhere in the record — UNSCOPED / UNKNOWN (RECONCILIATION.md row 19).
- Tunnel health (DNS existence verified; connected state never probed); repo settings and milestones (not readable through the connector); Render internals beyond the public surface; Edge Gallery configuration (installed per the Professor's statement; no runtime receipt) (VENDOR-ALIGNMENT.md, Cloudflare #4, GitHub #5–#6, Render #5, Google #4).

**Two conflicts stand open for the Professor, recorded unresolved:**
1. **Licensing** — the directive's Apache-2.0 vendor reduction vs the GPL-3.0-only luhm-os plugin and the GPL-family admin products the same directive names (WordPress / phpBB / phpMyAdmin). Three options are laid out in RECONCILIATION.md, Flag 1. None is adopted.
2. **Admin surface** — a login panel on the public frontend vs the Professor's own Zero Trust posture and canon's privatePortal pattern (admin belongs on the `system.` candidate behind Tunnel + identity). The spec uses the bounded reading; the alternative needs an explicit Crown amendment (RECONCILIATION.md, Flag 2). A third, related bound: canon forbids automatic publication/signing/merge/Crown, so "no human interaction" is sealed in this record as *unattended up to the Crown gates* (RECONCILIATION.md row 12).

**What would change this page:** a host receipt (the Ubuntu box answering), a live-database receipt, an implemented identity flow, the apex serving the static frontend, a filed-and-crowned bundle merge, or a Crown act on either open conflict. Until one of those produces a receipt, this addendum and its two companions are the machine layer's aligned statement — candidate, PROPOSED lane, Crown STOP.

# VRAM-net — provisioning scaffold (step 1)

A small load-balanced cluster of headless Ubuntu Server nodes for
on-the-fly AI video generation: jobs go in, baked MP4s come out fast
and get pulled just as fast. This folder is **step 1 of a 4x4 build** —
provisioning only. Load-balancing design (informed by deep research
running separately) lands in a later step.

## Seat map

| Seat | Role |
| --- | --- |
| **master** | Queue + balancer. Takes generation jobs in, dispatches them across workers, collects results. |
| **workers** | Generation nodes. Each runs whole jobs (job-level parallelism — one job lives on one node). |
| **output** | MP4 bake + pull. Finished renders are encoded to MP4 (FFmpeg) and staged where they can be pulled/served quickly. |

Platform seats around the cluster (Geoffrey's mesh): Google AI Studio
= overflow generation, GitHub = source of truth for this repo,
Cloudflare = serving, AI Horde = free overflow pool.

## Layout

- `autoinstall/` — Subiquity autoinstall `user-data` + `meta-data`
  stub for ISO installs (local VMs / bare metal). Headless: SSH server
  installed and enabled, no desktop, default LVM storage, timezone
  America/Detroit.
- `cloud-init/` — the same node setup expressed as cloud-init
  user-data for cloud VMs.
- `deploy/` — one script per target. Both are **dry-run by default**
  (they echo what they would do); `--go` renders and validates the
  per-node config into `build/<node-name>/`. Idempotent,
  `set -euo pipefail`.
  - `deploy-oracle.sh <node-name> <target-label> [--go]`
  - `deploy-local-vm.sh <node-name> <target-host> [--go]`

## Package law

Every node image installs **`tasksel` AND `tasksel-data`** — Geoffrey's
explicit law: tasksel-data carries the full task list ("all the cool
options"). Both packages, every variant, no exceptions.

## Secrets law

No secrets in this folder, ever. SSH authorized keys are clearly
marked placeholders, replaced at deploy time with the default Ed25519
public key; private keys never enter Git. No password is hashed into
any config — SSH password login is disabled (key only), and the
identity password field is a placeholder for the vault, not a value.

## Standing laws (do not relitigate)

1. **The existing netplan is CANON — never modify it.**
   `~/workspace/oracle-vm/netplan-99-luhm.yaml` is the standing
   cluster network definition. Load-balancing netplan stubs get
   **ADDED beside it** in a later build step. Nothing in this scaffold
   designs or touches netplan.
2. **One Oracle account only.** (1:1:1 account law; Oracle verifies
   the person by payment card — multiple free accounts are one card
   repeated, and that kills the real account.) The free ARM allowance
   splits into master + workers inside the one account.
3. **Provisioning is fully unattended.** Autoinstall / cloud-init,
   start to finish, no check-ins. Finished milestones get surfaced;
   the build does not wait for taps.
4. **The only human gate is the OCI console API-key paste.** Until
   that key is in, the Oracle bot stays walled and no Oracle VM work
   proceeds. Everything else is staged to fire the moment it lands.

## Validation (step 1)

- All YAML parses under `python3 yaml.safe_load`.
- All shell scripts pass `bash -n`.
- Deploy scripts verified in dry-run mode (no changes made) and with
  `--go` (deterministic render into `build/`, re-run identical).

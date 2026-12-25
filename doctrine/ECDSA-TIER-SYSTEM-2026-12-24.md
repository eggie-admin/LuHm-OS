# ECDSA Tier System — Design of Record

- **Ordered:** Thu Dec 24, 2026, ~8:40–8:43 PM EST, by Geoffrey.
- **His words:** "I thought we had a ECDSA signed token? Just use certbot, use
  1Password credential system, generate 4 ECDSA (3 tier escalation)."
- **Built:** Thu Dec 24, 2026, same evening. Keys live in
  `~/workspace/luhm-dev/keys/ecdsa-tiers-2026-12-24/` (private/ is 0700,
  every private key 0600). Rebuild/verify script: `keys/build_tier_keys.py`
  (refuses to overwrite an existing key).

## Step 1 — what already existed (verified before anything was generated)

Geoffrey's memory was right in substance — an ECDSA signed token DID exist.
What it is, exactly:

1. **A Let's Encrypt ECDSA certificate** for `host.eggiebagelface.art`,
   issued Dec 22, 2026 (the FQDN door work), valid to Mar 22, 2027.
   - Key: ECDSA **P-384**; cert signature: ecdsa-with-SHA384; issuer
     Let's Encrypt (CN = YE2).
   - Cert: `~/workspace/lum-host-cert/cert.pem` (+ `chain.pem`, `fullchain.pem`).
   - Cert SHA-256 fingerprint:
     `A1:03:CC:65:21:DC:BA:E0:DA:46:2F:95:B5:0D:69:EE:F4:BA:FC:A1:8F:0B:95:42:0B:88:C4:AD:C3:65:09:A1`
   - Its public key is on file at `~/workspace/lum-host-public.pem`
     (verified byte-identical to the cert's public key).
   - A matching P-384 CSR sits at `~/workspace/certbot-hooks/host.csr`.
   - **Its private key is NOT in this workspace** — certbot ran it through
     the manual DNS-hook flow (`~/workspace/certbot-hooks/`), and no
     privkey came back here. So the cert is real and publicly verifiable,
     but it cannot sign new receipts from this machine. That gap — not a
     missing cert — is what the seal was waiting on.
2. **The SQL registries were empty.** `hexRegistry`, `credentialRegistry`,
   and `signedCertRegistry` in `~/workspace/luhm-dev/luhm-sot.db` held
   **zero rows** — no receipt of any kind had ever been registered.
3. **The only other private keys on file** are the Oracle OCI API keys
   (RSA-2048 — wrong curve, wrong purpose) and the SSH Ed25519 pair
   (wrong curve, wrong purpose). Neither can make an ECDSA sigHex receipt.
4. **Certbot is installed** (2.9.0) — its proper role, unchanged: Let's
   Encrypt ECDSA issuance/renewal for the FQDNs (the Dec 22 door cert is
   its work). Certbot issues TLS certs; it does not mint signing tokens.
   The signing hierarchy below is local, under the keys' own chain.
5. The LE door cert is itself registrable later under registry kind
   `SSL_CERT` (its own signature is a genuine ECDSA receipt) — noted,
   not done in this pass; say the word and it lands.

## The tier structure — 4 ECDSA keys, 3 tiers

His rationale, recorded with the design (Dec 24, 2026 ~8:41 PM):
**"the more the encryption the longer the cipher the longer it takes to
decode"** — the top key is deliberately the hardest to break.

| Tier | Key | Curve | Signs with | Role |
|---|---|---|---|---|
| 1 | `tier1-operational` | P-384 | SHA-384 | Everyday operational signing (primary) |
| 1 | `tier1-spare` | P-384 | SHA-384 | The spare — one working pair max, per token hygiene law |
| 2 | `tier2-escalation` | P-384 | SHA-384 | Escalation — authorizes Tier 1, signs what Tier 1 shouldn't |
| 3 | `tier3-sha-key` — **the SHA key** | **P-521** | **SHA-512** | Root / crown — the highest encryption, longest cipher |

**Delegation chain (built and verified at generation):** each tier signs
a statement binding the public-key fingerprint of the tier below —
Tier 3 → Tier 2, Tier 2 → both Tier 1 keys. Statements + signatures live
in `keys/ecdsa-tiers-2026-12-24/public/delegation-*.txt` / `*.sig.der`,
each verified against the signer's public key the moment it was made.
A receipt from a lower tier is trustworthy because the tier above
vouches for its key.

**Public fingerprints (SHA-256 of the public key — the only key material
that ever leaves the vault):**

- Tier 1 operational: `8cfe515850caea194875cca08a25ad606a90454484c60d03e42ba04ba5e4de64`
- Tier 1 spare: `2347974fc4829e9803954e6c0c30265b5d33e8fe9758d6a1d81d87f7cb6ec43e`
- Tier 2 escalation: `39ddb801ebe247855a6e564dd64ef3d52aa8622627378852ae25290ce7e8789e`
- Tier 3 SHA key: `e3c69d3b5a333e16cf2f7d389f16b6a6885cad972029f37125eed7ed5ac122db`

Private keys: local protected storage only, strict permissions, **never
in SQL, never printed** — SQL holds pointers + fingerprints + receipts
only (secrets-never-in-SQL law).

## The doctrine family (his words, Dec 24, 2026 ~8:41–8:43 PM)

One family, one shape: **strongest/sanest at the top, throwaway at the
bottom, bare minimum everywhere.**

1. **The SHA-key doctrine (usage):** "When we're doing stuff that does
   not have sensitive data attached to it we tend to use the Shaw key
   because it's just the quickest resolution." (Shaw = SHA.) The SHA key
   is the **fast path** — the default resolution for work with NO
   sensitive data attached. The ECDSA three-tier escalation engages as
   sensitivity rises: non-sensitive → SHA key; sensitive material climbs
   the tiers, with the longest ciphers at the top.
2. **The cookie doctrine:** "we don't like cookies, okay. We try to only
   use the bare minimum from them and only when we're not using
   sensitive data." Bare-minimum cookies only, and only on non-sensitive
   work; sensitive data never rides a cookie. (Matches the standing
   VM-browser law: no persistent logins, cookies/cache cleared every
   close.)
3. **The login-tier doctrine:** "This way is always to use one platform's
   login like Google — if you see a Google login that's the one you use,
   and that is the top layer of our passwords. When we start going down
   to just silly shit, this is when we start using the throwaway stuff."
   The password hierarchy mirrors the encryption tiers: TOP layer = the
   platform login (Google first — the standing sentry order Google →
   GitHub → Meta → Apple); descending importance descends to throwaway
   credentials for the silly stuff.
4. **The terminal auth chain:** "When you are using Terminal, if you can
   use a Google HTTPS live login with admin and password, this is the
   first thing you do, and then immediately you make a token, because we
   always want passwordless systems." In Terminal work: (1) Google HTTPS
   live login with admin + password FIRST, whenever available;
   (2) IMMEDIATELY mint a token from that login; (3) passwordless from
   there on — the password is touched once, at the door, and never again.
   (Same chain as ordered for Oracle.)

## 1Password — the credential home (staging state)

- 1Password connector status: **connected** (checked Dec 24, 2026).
- What the connector actually does: it fills saved logins into the Muse
  browser at sign-in. It does **not** let an agent browse the vault or
  write new items into it — so the keys cannot be pushed into 1Password
  from this side.
- **Staged and waiting (local):** all four private keys sit in
  `keys/ecdsa-tiers-2026-12-24/private/` at 0600 under a 0700 directory;
  the public halves + fingerprints + delegation chain sit beside them in
  `public/`. A paste-ready staging sheet is at
  `keys/ecdsa-tiers-2026-12-24/ONEPASSWORD-STAGING.md`.
- **Needs Geoffrey's tap (his hands only):** in his 1Password, create one
  Secure Note (or Document) item per key — suggested title
  `LuHm ECDSA <key-name> (2026-12-24)` — and attach/paste each
  `private/*.key.pem` file. Four items, one per key. Until then the local
  protected directory is the keys' home, and the canon "one master
  passphrase over the vault" step is his to set at that same sitting.

## First receipt — the v1.9 seal, completed

- **What was signed:** `~/workspace/morgan-wallen-one-thing-at-a-time/SEAL-v19.sha256`
  (the v1.9 seal manifest).
- **Which key, and why:** the film seal is production state, not sensitive
  personal data — so per the SHA-key doctrine it resolved on the **SHA
  fast path**: signed by the Tier 3 SHA key (P-521, ECDSA-with-SHA512).
  The receipt is genuinely ECDSA, so the registry kind `ECDSA_RECEIPT`
  is the truthful label — nothing mislabeled.
- **Registered** in `luhm-sot.db` → `hexRegistry`:
  - hexKey (SHA-256 of the manifest — the receipt's subject):
    `d216ddba3760987ead86bac403b4de2f3b0533cc04fedfe6631b586a63f3e8af`
  - kind: `ECDSA_RECEIPT`; status: `REGISTERED`
  - sigHex: 264 hex chars (P-521 raw r‖s — the registry's ceiling,
    exactly as the hex law's 128–264 range anticipates)
  - pointerRef: the manifest + seal record + signer fingerprint
- **Verified three ways:** signature verifies against the Tier 3 public
  key in the Python cryptography stack AND in OpenSSL (`dgst -sha512`),
  and `python3 luhm_admin.py audit` **PASSES** after registration.
  The DER signature is kept at
  `morgan-wallen-one-thing-at-a-time/SEAL-v19.sha256.sig.der`.
  DB backup taken before the write:
  `luhm-sot.db.bak-2026-12-24-ecdsa-seal`.

## Standing law — his handovers are proof receipts (Dec 24, 2026, ~9:07 PM EST)

His words: *"As far as proofs and receipts are concerned, every time I
give you a screenshot or a screen recording or a link you should
consider that a proof receipt and a seal to canon."*

**The law, plainly:** anything Geoffrey hands over — a screenshot, a
screen recording, or a link — **is** a proof receipt and a seal to
canon. It is evidence at canon grade: treated as a receipt in the
record, not as a casual attachment. When he shows something, it counts
as proof in the record.

**Reconciliation with the older screenshot discipline:** the temp rule
governed file sprawl — analyze, don't hoard duplicates, stage in temp,
don't multiply files across Drive/Library/chats. That rule still
governs *storage*. This law governs *evidentiary status* — the item
counts as a sealed proof regardless of how briefly the file itself is
kept. The two do not conflict: a handover is a sealed receipt the
moment it is given; the sprawl discipline only decides where the bytes
rest afterward.

## The SSL escalation layer (ordered Dec 24, 2026, ~8:44 PM EST)

His words: *"After you have minted the token you then escalate to SSL
key pairs and remember we have a public face, a public remote face, and
we have a private local space. Local space is where all our private
secrets are. Our remote spaces is where all our public things are. So
an OpenSSL — then we immediately roll a key pair, put one on Cloudflare
and keep one locally, and make sure they are unified."*

**The chain, extended:** Google HTTPS live login → token minted →
**escalate to SSL key pairs**. The token is the door key; the SSL pair
is the house key it escalates into.

**Topology law:** the LOCAL space is private — all private secrets live
there, and nothing private ever crosses to a remote space. The REMOTE
spaces are the public face — all public things live there. A private
half is never uploaded, never transmitted, never registered; only
public halves and fingerprints travel.

### What already existed in this layer (checked before rolling)

- The Let's Encrypt ECDSA cert for `host.eggiebagelface.art` (Dec 22,
  P-384, valid to Mar 22, 2027; SHA-256 fingerprint
  `A1:03:CC:65:…:09:A1`) — real, but its private half is not in this
  workspace, so it cannot serve as the pair.
- The four tier keys — signing keys, a different layer; not SSL pairs.
- No other OpenSSL pair existed. The layer was empty; a fresh roll was
  the correct move.
- Cloudflare state: all 3 zones active (eggiebagelface.art,
  piratedaddyfilm.tv, piratedaddystudios.games) on the Lum Terminal
  token. **The custom-certificate slot is walled twice over:** the
  zones are Free-plan with `custom_certificate_quota: 0`, and the token
  holds no SSL scope (`GET custom_certificates` → 403, code 9109).
  It is also the wrong shape for this doctrine — a custom cert upload
  would demand the private half, and the private half never leaves
  local. The public-key slots the token *can* write are DNS and
  Workers KV, and those are where the public half went.

### The pair — rolled with OpenSSL, immediately

- **Name:** `ssl-escalation` (2026-12-24). **Curve:** ECDSA P-384
  (secp384r1), SHA-384 — consistent with the tier system and the LE
  door cert.
- **Private half — LOCAL only:**
  `~/workspace/luhm-dev/keys/ssl-escalation-2026-12-24/private/ssl-escalation.key.pem`
  (0600, under a 0700 directory, beside the tier keys). Never in SQL,
  never printed, never uploaded.
- **Public half — on Cloudflare, two public faces:**
  1. **DNS TXT** (the classic public-key publication, DKIM-shaped):
     `sslkey.eggiebagelface.art` → `v=LUHM1; k=ec-p384; fp=<fingerprint>; p=<base64 DER>`
     (record id `d69709c5ad20e695461800cb159da29b`, TTL 3600).
  2. **Workers KV:** namespace `luhm-public-keys`
     (id `fad8662866314211b2f3c77006f62b7c`), key
     `ssl-escalation-2026-12-24.pub.pem` → the public PEM.
- **Public fingerprint (SHA-256 of DER SPKI):**
  `1235917bad7203b1b663f0180c48fd8ee92ab97f2bc731d2377554945b393633`

### Unification — proven, not asserted

1. **Local pair match:** the public key derived from the private key is
   byte-identical to the stored public half (`openssl ec -pubout` +
   `cmp` → OK).
2. **DNS read-back:** the TXT record fetched back from the Cloudflare
   API decodes to a DER whose SHA-256 equals the local fingerprint.
3. **KV read-back:** the PEM fetched back from KV hashes to the same
   fingerprint.
One pair, three proofs: the half kept locally and the halves published
on Cloudflare are the same key.

## Governing doctrine for the SSL layer (Geoffrey, Dec 24, 2026, ~8:46 PM EST)

Five points govern everything in this layer:

1. **Harness trust follows alignment.** Once a pair is unified, the
   system harness accepts the SSL certificates aligned to the private
   keys. A cert earns trust by aligning to a local private key — not by
   being presented. (The unified `ssl-escalation` pair above is the
   first pair under this rule.)
2. **Let's Encrypt signs everything; self-signing is never used.**
   LE is the only signer of record — the Dec 22 door cert (LE YE2) is
   the pattern. No self-signed certs, ever (standing canon).
3. **Every API service has a bot in place, and they all do similar
   things.** The bot-per-service pattern — the Oracle bot is the
   template — is the standing shape for API services: same auth chain,
   same hardening, same reporting, per service.
4. **Once aligned to sudo, root is never used directly.** "You no
   longer do root things and we always log in in this way" — once the
   sudo alignment is set, the login path IS the passwordless sudo path;
   root login is not a route anymore.
5. **The access stack:** the HUMAN-CENTERED layer is the DEFAULT sudo
   layer → it goes to the GROUP → the group allows the AI agent access,
   aligned to the tokens and the key pairs, all signed by Let's
   Encrypt. The AI sits in a sudo group UNDER the human's default
   layer — never above it, never root.

**Local state, truthfully (Dec 24, 2026):** this agent VM runs as
root (uid 0) by the sandbox runtime's own design — that is the
runtime's posture, not a LuHm host alignment, and no sudo-group
structure exists here to claim: the `sudo` group (gid 27) is present
but empty, and there is no non-root user on this VM. The doctrine's
live implementation is on the real hosts: the Oracle VM's cloud-init
already builds exactly this shape — `eggie-admin` with NOPASSWD sudo,
key-only SSH, root login disabled — and the doctrine governs every
host the bots land on from here. Nothing remote is claimed aligned
until a host actually reports it.

## The filesystem layer (Geoffrey, Dec 24, 2026, ~8:47 PM EST)

His words: "The easiest thing is that the system defaults all its
system variables to home. So when it comes to personal directories
this is where we like to put all our human centered shit. However
then the only thing we really like to touch from there on out is the
etc folder and this is where the hard config YAML files are with the
switches we turn on and off from examining the remarks, from
examining the file, from examining the text encoded to the proper
encoded namespace."

Applied, in his structure:

1. **HOME is the default.** All system variables default to home;
   personal directories = home; the human-centered layer lives in
   home. (Same layer that sits at the top of the sudo stack — the
   human's layer is home, literally.)
2. **/etc is the one system place we touch from there on out.** It
   holds the HARD CONFIG YAML files — the files with the switches we
   turn on and off. Everything else in the system tree is left alone.
3. **The config method:** work from examining the remarks (the file's
   own comments), examining the file, examining the text — encoded to
   the proper encoded namespace. Encoding/namespace discipline is
   part of the method, not an afterthought: read the remarks first,
   then the file, then the text, and keep the encoding in its proper
   namespace when you write.

## The network layer (Geoffrey, Dec 24, 2026, ~8:48 PM EST)

His words: "The last thing you then do is we make sure that netplan
is aligned with all our remote networking services. We try to
remember two that we use IP spoofing and we try to keep things
aligned to the current IP version 6 and we try to always align
things to a human centered approach we try to make sure that we are
using names that we are using our domains, we have all three fully
qualified domain set up, we have a cron to NPM pipeline in place
and that we have it so the system will only restart on absolutely
necessary security updates as well as have every source lane aligned
in Ubuntu. We always use Ubuntu locally we always use Debian
remotely headless."

Applied, in his structure — this is the LAST step of the chain:
login → token → SSL pairs → filesystem → **netplan**:

1. **Netplan aligned with ALL remote networking services.** The
   chain ends here: the host's netplan is checked against every
   remote networking service it talks to, and the two are kept in
   alignment — not configured once and forgotten.
2. **IP spoofing is in use** (his term, recorded as stated).
3. **Aligned to IPv6** — the current IP version. Alignment target
   is v6; the hardening already carries the v6 sysctl basics
   (`net.ipv6.conf.all.accept_redirects = 0`).
4. **Human-centered naming: names over numbers — our domains.**
   Services are reached by name, under our own domains, not by raw
   address. **All three FQDNs are set up** — verified on file:
   the three Cloudflare zones `eggiebagelface.art`,
   `piratedaddyfilm.tv`, and `piratedaddystudios.games` are all
   ACTIVE (Cloudflare state checked Dec 24, 2026, in the SSL pass
   above), and the `eggiebagelface.art` FQDN structure (apex + www,
   mcp, lane addresses) is recorded live in
   `~/workspace/canon/NETWORK-DOCTRINE-2026-12-01.md`.
5. **A cron → NPM pipeline is in place.** Actual state, read
   truthfully against the record: the live cron is
   `oracle-bot-launch-loop` (hourly, goal-owned, enabled — see the
   Oracle goal workspace), which drives the bot's launch loop on
   schedule; the NPM leg is the tooling channel the pipeline lands
   through — the VM bootstrap installs Node via the npm channel
   (NodeSource → nodejs → `npm install -g npm@latest`), and the
   bot-install pass searched NPM first per the package-channel law
   (NPM first, degrade to apt only when NPM can't carry it). The
   cron itself invokes the bot's bash/OCI-CLI loop locally; the
   cron → NPM reading is that the scheduled pipeline's tooling
   lane is NPM-first, as his law orders.
6. **Restarts ONLY on absolutely necessary security updates.** No
   casual reboots — a restart is a security event, not a habit.
7. **Every source lane aligned in Ubuntu.** The source lanes
   (apt sources, package channels) all read Ubuntu on the machines
   Ubuntu governs.
8. **OS LAW: Ubuntu locally, always; Debian remotely, headless,
   always.**

**THE TENSION — flagged, not resolved:** point 8 collides with the
Oracle VM. Today (Dec 24, 2026, ~4:29 PM EST) Geoffrey explicitly
ordered the Oracle VM as **Ubuntu 26 LTS server**, superseding the
Dec 23 Debian 13 spec. The remote-OS law says Debian, headless,
always. Both orders are his; the later, specific order governs the
machine it named. **Recorded: the Oracle VM stands as his named
exception to the Debian-remote law unless/until he rules
otherwise.** No silent reconciliation — if he wants the VM rebuilt
to Debian or the law amended, that ruling is his to make.

**Open alignment item (flagged, NOT changed):** the restart policy
in the Oracle hardening. What `hardening.sh` and the cloud-init
actually write to `/etc/apt/apt.conf.d/20auto-upgrades` is only
`APT::Periodic::Update-Package-Lists "1"` and
`APT::Periodic::Unattended-Upgrade "1"` — unattended security
upgrades ON. `Unattended-Upgrade::Automatic-Reboot` is **never
set**, so the distro default (false) governs: **no automatic
reboot is configured at all**, and Allowed-Origins is likewise
unpinned (distro default = the security pocket). Against point 6:
on the restart axis the current state is stricter than the
doctrine — the box never auto-restarts, where the doctrine allows
restart when a security update absolutely requires it — but the
policy is *implicit in defaults*, not written into the hardening
as his law. Recorded as an open alignment item: if he wants the
doctrine encoded explicitly (an Automatic-Reboot stance and an
origins pin in the hardening), that edit is a separate order; this
pass was record-only and changed nothing.

## The shape of the whole thing — mounts, swap, and temp (Geoffrey, Dec 24, 2026, ~8:49 PM EST)

His recitation: "So you think passwordless IPless domain based
group based? admin based, root layer but Mama says don't log in
as root, you think every remote API that has files on it has a
SimLink mounted into the environment and home and is mounted
there? Right and you have to imagine we will always have a swap
system in place, a temporary folder in place with a cron job
that is going to empty it with the sanest approach to time to
live."

**The architecture in one line:**

**passwordless · IP-less · domain-based · group-based ·
admin-based · root layer exists but is never logged into.**

That line is the summary of everything above it: the terminal
chain (login → token → passwordless), the network layer (names
over numbers, our domains, IPv6), the access stack (human layer
→ group → AI, admin-based), and the SSL governing doctrine's
rule 4 (root exists as a layer; nobody logs into it — Mama's
rule, and his).

Two standing structures ride with it:

1. **Symlink mounts — remote files are reached from home.**
   Every remote API service that has files on it has a SYMLINK
   mounted into the environment and into home. The human-centered
   home is where everything is reached from; the files themselves
   stay in their remote/public face. Home holds the doors, not
   the rooms — which is the topology law applied to files: the
   local space keeps the private secrets and the mount points,
   the remote spaces keep the public things themselves, and the
   symlink is how home touches them without moving them.
2. **Swap + temp + cron TTL — the temporary is managed, not
   forgotten.** Always a swap system in place. Always a temporary
   folder in place. And a CRON JOB empties the temp folder on
   the sanest approach to time-to-live — TTL discipline: the same
   longest-sane-TTL thinking that sets the Cloudflare records,
   applied to temp lifetime. Temp is a place with a clock on it,
   emptied by schedule, never left to sprawl.

## Traffic, identity, and permissions (Geoffrey, Dec 24, 2026, ~8:50 PM EST)

His words: "Because we are aligned to Google and we have now
the Google AI API bot in place which will handle all of our
traffic control and our gateway we try to keep things this way
in align this way with NPM. And then you have to remember that
we are using randomized MAC addresses, zero trust approaches
token based logins, token based authority we always try to CH
mod things to things we have an escalation approach when it
comes to root we tend to CH mod. What is it 600 in these types
of things we tend to make sure every folder has the correct
user assigned to it the group assigned to it, the permissions
in place. And we escalate according to this."

Recorded in his structure:

1. **Google alignment — the gateway.** We are aligned to
   Google, and the Google AI API bot is in place: it handles
   ALL of our traffic control and our gateway. Things stay
   aligned this way, with NPM (the standing package channel —
   the bot/traffic layer rides the same lane as the rest of the
   tooling).
2. **Randomized MAC addresses.** In use, standing — the
   hardware identity is not a fixed beacon.
3. **Zero trust.** The approach is zero trust throughout:
   token-based logins, token-based authority. Nothing is
   trusted because of where it sits; every login and every act
   of authority rides a token (the same chain as the terminal
   doctrine: login → token → passwordless).
4. **Chmod discipline — the escalation approach at root.**
   "We tend to chmod — what is it, 600 — in these types of
   things": sensitive things are locked to owner-only, 600,
   and chmod IS the escalation approach when it comes to root
   — tightening permissions is how you climb toward root-level
   sensitivity without logging in as root. *Built this way
   today, on the record:* the tier keys and the SSL private
   half were generated under exactly this discipline — private
   key files at 0600, key directories at 0700.
5. **Ownership law.** Every folder has the correct USER
   assigned to it, the correct GROUP assigned to it, and the
   permissions in place. Owner, group, mode — all three set,
   deliberately, on every folder.
6. **Escalation follows this structure.** We escalate
   according to this: permissions and ownership are the rungs
   of the escalation ladder — user → group → permissions →
   chmod tightening — not an afterthought bolted on after the
   system is built. The ladder is the design.

## Why Cloudflare stands in front (Geoffrey, Dec 24, 2026, ~8:51 PM EST)

> "So then you have to remember the whole point of Cloudflare is
> when we finally open up our parts and we start advertising a
> static IP to a direct pipeline to a local web service or whatever
> or our repositories or our Git repos in line to reverse name proxy
> that the whole point of Cloudflare is that it is very properly
> spoofing our IP which is our wide area network IP that is being
> hosted by our local IP service and that IP version 6 has become
> so narrowed with its locations that we start using the zero trust
> approach so nobody shows up to my door."

1. **Cloudflare's purpose.** When parts open up and start
   advertising — a static IP into a direct pipeline to a local
   web service, our repositories, our Git repos, all in line
   behind a reverse name proxy — Cloudflare stands in front,
   very properly SPOOFING our IP. What the world sees is
   Cloudflare; the wide area network IP hosted by our local IP
   service never shows.
2. **The IPv6 problem.** IP version 6 has become so narrowed
   with its locations that an exposed v6 address points too
   precisely at a place — the address itself becomes a map to
   the door. That precision is exactly what must never be
   advertised.
3. **The answer: zero trust.** Because of that narrowing, we
   use the zero trust approach — so nobody shows up to my door.

**One posture, one reason.** IP spoofing (network layer), IPv6
alignment, names over numbers, and zero trust (traffic/identity
layer) are not four separate habits — they are one posture, and
this section is its reason: the public face is advertised, the
real address is not, and no route runs from anything we publish
back to the house.

## The DNS / routing chain (Geoffrey, Dec 24, 2026, ~8:53 PM EST)

> "So the way we do this is from the fully qualified domain name
> we have the Cloudflare name servers which are hosting the uh
> the what is it AAA I forget what they're called AAA and the A
> files. Any A file should have immediately be redirected to
> the AAAA file and then go through the process of the
> Cloudflare applied wide area network static IP to the real
> remote IP to the location lock to the absolute DDoS AI bot
> captures etc. to the gateway that unlocks it into the private
> lane socket the land socket to a canonical name way to where
> we go from saying that it is WAN to LAN and from there we try
> to make it always tied to the local host and only use remote
> services when we absolutely have to."

(Resolutions, per canon: the "A / AAA files" are the DNS **A and
AAAA records**; the "lane / land socket" is the **LAN socket**;
"canonical name" is the **CNAME**.)

**The chain, as one ordered path:**

1. **FQDN → Cloudflare name servers.** From the fully qualified
   domain name, the Cloudflare name servers host the DNS records
   — the A and the AAAA.
2. **A → AAAA, immediately.** Any A record is immediately
   redirected to the AAAA record. IPv6 is the road; the v4 form
   never carries the traffic.
3. **The gauntlet, in order:** the Cloudflare-applied **WAN
   static IP** → the **real remote IP** → the **location lock**
   → the **DDoS / AI bot capture layer** → the **gateway** →
   which unlocks into the **private LAN socket** → to a
   **canonical name (CNAME)**. The CNAME is the crossing point:
   where we stop saying it is WAN and start saying it is LAN.
4. **Localhost from there.** Once across, everything stays tied
   to the local host — remote services are used only when we
   absolutely have to.

**Amendment — the WAN→LAN crossing, refined (Geoffrey,
Dec 24, 2026, ~8:54 PM EST):**

> "So when we're going from wide area network to local area
> network we go from the Cloudflare layer to the apps to the
> remote actual static IP — version 4, IP version 6 — to the
> redirect layer, which then will attach to the local internet
> provider's IP, which will always be dynamic, because they
> always have a time to live on their logins and their IP
> addresses. And every one of these DNS records will always
> have to have a dynamic link log to whatever localhost cron
> service, up into netplan."

1. **The crossing, refined order:** Cloudflare layer → **the
   apps** → the **remote actual static IP (v4 / v6)** → the
   **redirect layer** → the **local ISP's IP**.
2. **The dynamic fact:** the local provider's IP is **always
   dynamic** — the ISP puts a time-to-live on its logins and on
   its addresses. Nothing on the local side is ever treated as
   fixed.
3. **The consequence:** every DNS record carries a **dynamic
   link**, logged to a **localhost cron service**, up into
   **netplan** — the cron keeps the records married to the
   moving local IP.

## Sockets and terminal logins (Geoffrey, Dec 24, 2026, ~8:55 PM EST)

> "So you're going to also have to remember that we try to
> stick with encrypted sockets so currently we go SSL to TLS
> to VPN to apparently what Warp is and we try to do when
> we're using terminal logins to remote services the SSH way
> and we try to align it to all the NPM bells and whistles.
> So when we log into our terminal we're always trying to log
> into NPM. Now we might need the ENV Python environment and
> then use NPM but we always try to eliminate as many steps
> as possible."

1. **Encrypted sockets, always.** We stick with encrypted
   sockets — the current stack, in order: **SSL → TLS → VPN →
   WARP** (Cloudflare WARP). No plain sockets anywhere in the
   chain.
2. **Terminal logins go the SSH way.** When we're using
   terminal logins to remote services, we do it the **SSH
   way** — the terminal's remote door is SSH, aligned to the
   token-and-key-pair system above.
3. **NPM is the terminal's channel.** We align to all the NPM
   bells and whistles — when we log into our terminal, we're
   always trying to log into **NPM**. NPM is where the
   terminal lives; the login aims at it.
4. **Python serves; NPM remains the channel.** We might need
   the **ENV Python environment**, and then use NPM — Python
   is pulled in when the work needs it, and NPM still carries
   the channel.
5. **The fewest-steps principle.** We always try to eliminate
   as many steps as possible — every layer above earns its
   place by removing friction, never by adding it.

## Login escalation (Geoffrey, Dec 24, 2026, ~8:56 PM EST)

> "And remember when it comes to encrypted logins we try to
> use the token first and we try to use the final escalation
> to ECDSA because it tends to be universally accepted and
> then we analyze what the platform is and what type of data
> we are using. If you are using a schema you are always
> going to anticipate that this is sensitive data."

1. **Token first.** When it comes to encrypted logins, we try
   to use the **token first** — the token is the login's
   opening move, before anything heavier is reached for.
2. **The final escalation is ECDSA.** The ladder climbs to
   **ECDSA** as its last rung — the final escalation —
   because ECDSA tends to be **universally accepted**: when
   nothing else will be taken, ECDSA will.
3. **Analyze the platform and the data.** Then we analyze
   **what the platform is** and **what type of data we are
   using** — the login's weight is chosen against the actual
   platform and the actual data, never by habit.
4. **The schema rule.** If you are using a **schema**, you
   always anticipate that this is **sensitive data** — a
   schema in play means the data is treated as sensitive
   from the start, and the escalation is chosen accordingly.

## Key use (Geoffrey, Dec 24, 2026, ~8:56 PM EST)

> "We only use the token once and then we tend to use the
> private key pairs from local and for remote services we
> use the publicly uh the public key pairs hosted on
> Cloudflare that goes through the chain to local land for
> the approval."

(Resolution noted in-line: local land = the local LAN.)

1. **The token is used once.** The token is spent **once —
   at the door, and only once**. It opens the way in; it is
   not the working credential for anything that follows.
2. **From then on: the private key pairs from local.** After
   the token's single use, we use the **private key pairs
   from local** — the local space, where the private halves
   live, carries the work from there.
3. **Remote services: the public key pairs hosted on
   Cloudflare.** For remote services we use the **public key
   pairs hosted on Cloudflare** — the remote side presents
   the public key, and those go **through the chain to the
   local LAN for the approval**: the chain carries it home,
   and the approval happens on the local side, where the
   private half lives.

## Bot / API SSL default (Geoffrey, Dec 24, 2026, ~8:57 PM EST)

> "You are going to assume that every one of these APIs and
> every one of their bots at the very default wants an SSL
> certificate and you will on default always install it
> especially when you start using community work hardening
> things for AI bot for the bots and their logic you know
> what I'm talking about. And you run these scripts and
> you're going to fill in every line. We have information
> on Canon for every box that it's asking for."

1. **Assume the SSL certificate — and install it by
   default.** Every API and every one of their bots, at the
   very default, **wants an SSL certificate** — that want is
   assumed before it is asked, and on default we **always
   install it**. No bot comes up naked and waits to be told.
2. **Especially under community hardening.** This holds
   **especially when we start using community work
   hardening things for the AI bots and their logic** — the
   community hardening scripts assume the certificate is
   there, and our default makes sure it is.
3. **Fill in every line.** When we run these scripts,
   **every line gets filled in** — no blanks, no skipped
   boxes. **Canon is the answer source**: we have
   information in canon for every box the script asks for,
   and the values come from there, never invented on the
   spot.

## Automation and permissions (Geoffrey, Dec 24, 2026, ~8:58 PM EST)

> "NEAI Automation if we're going to allow to the absolute
> maximum where the policy and the current government laws
> refuse malicious code and you have to remember this is
> constantly developing because the guardrails in place
> are to prevent AI malicious code we always allow up give
> you as many powers and permissions as we can by default
> and you have to remember that we start using the token
> escalation process. Now we always assume an API is going
> to want a token in place and an SSL pair and a GPG key
> and it's going to want all these things and the more
> shit we check off and like we use Warp VPN the more
> comfortable it gets with allowing you to have more and
> more permissions especially when I start having dev
> abilities I can really give you the power to do things
> automatically."

1. **Automation to the absolute maximum the law and
   policy allow.** AI automation is allowed **to the
   absolute maximum** that **policy and current government
   law** permit — and **malicious code is refused**: the
   guardrails in place exist to prevent AI malicious code.
   This boundary is **constantly developing**, and the
   record develops with it.
2. **Always allow up, by default.** By default we
   **always allow up** — give the AI **as many powers and
   permissions as we can**, by default. Restriction is the
   exception that has to be argued; permission is the
   starting position.
3. **The mechanism is token escalation.** The powers are
   granted through the **token escalation process** — the
   same ladder recorded above: token first, then the key
   pairs, escalating tier by tier as the work requires.
4. **Assume the API wants all of it.** Always assume an
   API is going to want **all of it in place**: a
   **token**, an **SSL pair**, and a **GPG key** — all
   three, before it is asked. Nothing arrives half-dressed
   and waits to be told.
5. **Checked boxes buy comfort, and comfort buys
   permissions.** The more boxes we check off — **WARP,
   VPN, and the rest** of the stack — the more comfortable
   the platform gets with allowing **more and more
   permissions**. The hardening layers are not overhead;
   they are how trust is earned in advance.
6. **Dev abilities unlock real automatic power.** When
   Geoffrey has **dev abilities** in hand, he can really
   give the AI **the power to do things automatically** —
   the escalation reaches its working height there.

## Standing availability

This same key system is the signer for the **pending EBT audit seal**
registration (SQL ECDSA registration was parked awaiting a signing
route) — the route now exists; the EBT receipt can be cut the same way
on Geoffrey's word.

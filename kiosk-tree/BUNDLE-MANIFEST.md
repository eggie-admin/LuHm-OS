# Kiosk Bundle Manifest — Phase 3 BUNDLE (local only)

Built 2026-12-16 under Geoffrey's authorization in the Muse-app setup chat.
**Status ceiling: AMBER_PROPOSED.** Nothing deployed, published, synced,
pushed, crowned, or sealed. The Pi was not contacted. Source of truth
for this phase: `~/workspace/gemma-ear/KIOSK-RECONCILIATION.md` (G4/G6/G8/G12).

## Entry method — honest statement

`kiosk-tree/index.html` is **generated from the actual `cockpit.js` module
data** (loaded via node from `~/workspace/luhm-os-js/src/cockpit.js`; the
same dump is saved as `kiosk-tree/cockpit-data.json`): cockpit icons in
registry order — Branding (default, 0x0000, sort 0), Witching Hour
(0x0030, sort 1), Company (0x0031, sort 2), Yume Art (0x0032, sort 3) —
with their accordion items, the IRL default mode carried as a mode (not
an icon), and the five-seat cast switchboard. It is a **static
launcher/index, not a renderer of the cockpit XMB** and not the Icon
Shell itself: the **LuHm Front End — Icon Shell is bundled unmodified**
at `spaces/luhm-front-end-icon-shell/` and is linked as the entry
experience. Model/shell drift (G6) is therefore documented, not hidden.

## Bundled — 17 static Spaces

| Slug | Source | Files | Bytes | Contents |
|---|---|---|---|---|
| `3d-stage-gui-template` | `~/workspace/ts-spaces/3d-stage-gui-template/` | 4 | 469,026 | index.html (50,337)<br>icon.webp (30,026)<br>space.json (335)<br>assets/backdrop.webp (388,328) |
| `agent-skin-registry` | `~/workspace/ts-spaces/agent-skin-registry/` | 10 | 539,380 | index.html (34,086)<br>icon.webp (30,392)<br>space.json (434)<br>assets/aka.jpg (63,870)<br>assets/aoi.jpg (36,513)<br>assets/belldandy.jpg (77,936)<br>assets/lum.jpg (54,824)<br>assets/shitsuki.jpg (132,011)<br>assets/urd.jpg (40,830)<br>assets/yume-live.webp (68,484) |
| `cast-4x4-avatar-harness` | `~/workspace/ts-spaces/cast-4x4-avatar-harness/` | 4 | 975,774 | index.html (79,542)<br>icon.webp (30,392)<br>space.json (388)<br>assets/three.min.js (865,452) |
| `clouds-karaoke-stage` | `~/workspace/ts-spaces/clouds-karaoke-stage/` | 8 | 1,342,964 | index.html (139,041)<br>icon.webp (19,946)<br>space.json (350)<br>assets/gothic-girl-blush.png (31,097)<br>assets/gothic-girl-cheeky.png (31,436)<br>assets/gothic-girl-smile.png (33,372)<br>assets/mr-buttons-emblem.png (786,970)<br>assets/wind-fighter-idle.png (300,752) |
| `harness-package-console` | `~/workspace/ts-spaces/harness-package-console/` | 3 | 47,928 | index.html (11,265)<br>icon.webp (36,364)<br>space.json (299) |
| `hologram-stage-jquery-legacy` | `~/workspace/ts-spaces/hologram-stage-jquery-legacy/` | 7 | 13,199,103 | index.html (68,105)<br>icon.webp (30,392)<br>space.json (343)<br>assets/Lum_cast_studio.glb (9,223,892)<br>assets/detroit-river-bar.glb (3,248,872)<br>assets/lum-midnight-sheet.jpg (265,117)<br>assets/lum-neon-sheet.jpg (362,382) |
| `hologram-stage-photoswipe` | `~/workspace/ts-spaces/hologram-stage-photoswipe/` | 11 | 13,405,035 | index.html (35,196)<br>icon.webp (31,716)<br>space.json (325)<br>assets/detroit-river-bar.glb (3,248,872)<br>assets/lum-cast-studio.glb (9,223,892)<br>assets/slide-1.jpg (150,828)<br>assets/slide-2.jpg (137,046)<br>assets/slide-3.jpg (153,143)<br>assets/slide-4.jpg (145,074)<br>assets/slide-5.jpg (130,611)<br>assets/slide-6.jpg (148,332) |
| `hologram-stage-splide` | `~/workspace/ts-spaces/hologram-stage-splide/` | 7 | 13,277,325 | index.html (74,232)<br>icon.webp (30,026)<br>space.json (308)<br>assets/GLTFLoader.js (96,550)<br>assets/detroit-river-bar.glb (3,248,872)<br>assets/lum_cast_studio.glb (9,223,892)<br>assets/three.min.js (603,445) |
| `hologram-stage-swiper` | `~/workspace/ts-spaces/hologram-stage-swiper/` | 7 | 13,263,393 | index.html (60,306)<br>icon.webp (30,026)<br>space.json (302)<br>assets/GLTFLoader.js (96,550)<br>assets/detroit-river-bar.glb (3,248,872)<br>assets/lum_cast_studio.glb (9,223,892)<br>assets/three.min.js (603,445) |
| `luhm-front-end-icon-shell` | `~/workspace/ts-spaces/luhm-front-end-icon-shell/` | 9 | 14,013,878 | index.html (65,630)<br>icon.webp (30,458)<br>space.json (342)<br>assets/GLTFLoader.js (96,550)<br>assets/detroit-river-bar.glb (3,248,872)<br>assets/lum-sheet-midnight.jpg (390,960)<br>assets/lum-sheet-neon.jpg (353,729)<br>assets/lum_cast_studio.glb (9,223,892)<br>assets/three.min.js (603,445) |
| `luhm-os-plugin-ground-up` | `~/workspace/ts-spaces/luhm-os-plugin-ground-up/` | 26 | 17,004,256 | index.html (84,263)<br>icon.webp (37,228)<br>space.json (190)<br>assets/emote-blink.jpg (6,771)<br>assets/emote-cast.jpg (6,481)<br>assets/emote-idle.jpg (6,573)<br>assets/emote-sad.jpg (6,425)<br>assets/emote-smile.jpg (6,730)<br>assets/emote-tease.jpg (6,595)<br>assets/emote-victory.jpg (6,260)<br>assets/emote-wave.jpg (6,514)<br>assets/far-city.jpg (126,347)<br>assets/lum-poster.png (601,208)<br>assets/lum-v19-front.png (768,207)<br>assets/lum-v19-head.png (583,919)<br>assets/lum.glb (9,248,868)<br>assets/media-generation-cathedral-skybox-1796130884.json (631)<br>assets/near-rust.jpg (264,137)<br>assets/skybox-cathedral.webp (456,476)<br>assets/sprite-sheet.jpg (373,365)<br>assets/three.min.js (865,452)<br>assets/twin-blue-front.png (767,729)<br>assets/twin-blue-side.png (697,848)<br>assets/twin-red-front.png (754,241)<br>assets/twin-red-side.png (689,709)<br>assets/urd-v1-front.png (632,089) |
| `one-thing-at-a-time-storyboard-stage` | `~/workspace/ts-spaces/one-thing-at-a-time-storyboard-stage/` | 15 | 3,493,293 | index.html (59,723)<br>icon.webp (31,716)<br>space.json (497)<br>assets/mr-buttons-emblem.png (786,970)<br>assets/p05-arrival.png (218,557)<br>assets/p09-couch-tease.png (190,262)<br>assets/p10-winner.png (212,906)<br>assets/p11-superman.png (186,322)<br>assets/p13-venue.png (272,376)<br>assets/p14-street.png (258,420)<br>assets/p15-hall.png (296,129)<br>assets/p16-menu.png (213,141)<br>assets/p17-dinner.png (247,975)<br>assets/p18-chandelier.png (277,073)<br>assets/p19-river.png (241,226) |
| `platform-fair-use-music-ai-policies` | `~/workspace/ts-spaces/platform-fair-use-music-ai-policies/` | 3 | 91,204 | index.html (63,351)<br>icon.webp (27,414)<br>space.json (439) |
| `production-template` | `~/workspace/ts-spaces/production-template/` | 6 | 1,538,120 | index.html (39,961)<br>icon.webp (29,462)<br>space.json (395)<br>assets/art-buttons.webp (338,584)<br>assets/film-burning-ship.webp (484,908)<br>assets/studios-ship.webp (644,810) |
| `stub-set-vlc-drive-cloudflare-architecture` | `~/workspace/ts-spaces/stub-set-vlc-drive-cloudflare-architecture/` | 3 | 108,256 | index.html (89,834)<br>icon.webp (17,972)<br>space.json (450) |
| `vm-browser-hardening-recipe` | `~/workspace/ts-spaces/vm-browser-hardening-recipe/` | 3 | 96,965 | index.html (67,500)<br>icon.webp (29,282)<br>space.json (183) |
| `vue-cms-capsules-ue5-pixel-streaming` | `~/workspace/ts-spaces/vue-cms-capsules-ue5-pixel-streaming/` | 3 | 73,794 | index.html (42,197)<br>icon.webp (31,190)<br>space.json (407) |

**Spaces total: 92,939,694 bytes.** Note: the ~1.06 MB of
HTML from the audit is real, but full assets (mostly `.glb` 3D models in the
four Hologram Stages, Icon Shell, and Plugin Ground-Up, ~13 MB each) bring
the whole tree to **92,960,432 bytes (~93 MB, 134 files)** — plan Pi disk
accordingly (still small; the media stack is the real weight, per §d).

Each bundled space contains exactly: `index.html`, `space.json`,
`icon.webp` (where present), and its full `assets/` directory — full
assets were copied deliberately, because several pages reference assets
from JS strings (e.g. Clouds Karaoke Stage expression sprites, Plugin
Ground-Up emote sheets) that a static src/href scan would miss.
NOT copied from any source space: `AGENTS.md`, `audits/`, `.harness/`,
`.space-build*/` (Muse-runtime scaffolding, not servable content).

## Excluded — 3 fullstack Spaces (G8, pending Geoffrey's ruling)

- **`aimin-steady-edit-desk`** (Aimin' Steady Edit Desk) — runtime `typescript`, entry `client/dist/index.html`. fullstack typescript + app.db (G8) — excluded pending Geoffrey fullstack-scope ruling; no app.db or server code copied.
- **`company-board`** (Company Board) — runtime `typescript`, entry `client/dist/index.html`. fullstack typescript + app.db (G8) — excluded pending Geoffrey fullstack-scope ruling; no app.db or server code copied.
- **`luhm-video-factory`** (LuHm Video Factory) — runtime `typescript`, entry `client/dist/index.html`. fullstack typescript + app.db (G8) — excluded pending Geoffrey fullstack-scope ruling; no app.db or server code copied.

Their `app.db` files were **not** copied and must never be merged into
canon SQL. They stay Muse-hosted unless Geoffrey rules otherwise.

## Also in the tree

- `ear/index.html` — the Hey Lum wake-ear toy, copied from `~/workspace/gemma-ear/site-ear/index.html` (6,171 bytes; G13 Lum half).
- `cockpit-data.json` — the cockpit.js data dump the entry was generated from.
- `config/nginx-kiosk.conf` — TEMPLATE ONLY (not installed/active): NGINX on the Pi (Debian 13 ARM64), localhost/LAN listen, static tree at `/srv/luhm-kiosk`, DB/dotfile deny rules (G4/G12).
- `config/cloudflared-kiosk.yml.example` — TEMPLATE ONLY: tunnel ingress with placeholder UUID/hostname, **no credentials and no real tunnel ID anywhere in this tree**.

## Verification (2026-12-16, local)

Served `kiosk-tree/` with `python3 -m http.server` on localhost and curled
**every** page (not a sample):

- Entry `/` — **200**
- `/ear/` — **200**
- All **17** bundled Spaces at `/spaces/<slug>/` — **200 each (17/17)**
- Asset spot checks (Icon Shell `assets/three.min.js`, Agent Registry `assets/lum.jpg`) — **200**
- **Total: 19/19 page checks PASS** (plus 2/2 asset checks). Honest note: the
  first three requests of the first run returned curl 000 — a server
  startup race before the listener was ready; those three URLs were
  re-run against a fresh server instance and returned 200. Server killed
  after verification.
- **Stateless v1 (G12): PASS** — `find` for `*.db` / `*.sqlite*` in the
  output tree returns **0 files**. No database anywhere in the tree.
- Source integrity scan (before copying): every local src/href reference
  in every static space resolves to a file on disk. The single apparent
  miss — `assets/emote-` in LuHm-OS Plugin Ground-Up — is a JS string
  concatenation (`'assets/emote-' + name + '.jpg'`); all emote-*.jpg
  files exist and were copied. **No space had broken/missing files.**
- Not on disk: the audit's 21st artifact, Google Developer Tracks
  (`letter-c06c93cf1144`), is a library letter with **no directory in
  `~/workspace/ts-spaces/`** — nothing to bundle; it is not a servable
  space. (`ts-spaces/.proposals/` is likewise not a space — no
  `space.json` — and was ignored.)

## Remaining gaps touching this bundle

- **G8 (Geoffrey-only):** fullstack scope for the 3 excluded Spaces — excluded above until he rules.
- **G9 (Geoffrey-only, eye-call): STILL OPEN.** All four Hologram Stage variants exist on disk and **all four are bundled**: `hologram-stage-jquery-legacy`, `hologram-stage-photoswipe`, `hologram-stage-splide`, `hologram-stage-swiper`. No stage-engine winner has been crowned; this bundle picks none.
- **G6 (partially closed):** a servable tree now exists locally; model/shell drift remains possible until a real cockpit renderer replaces the static launcher.
- **G4:** NGINX shape is templated (localhost + tunnel ingress) but not installed anywhere; Geoffrey approval + Phase 5 staging still owed.
- **G3/G5/G7/G10/G11/G13/G14:** untouched by this phase — host receipt (Pi checklist), sentry scope, Clouds live PROVE run, git checkout, rclone dry-run, phone Edge Gallery receipt, apex live check all remain as recorded in the reconciliation and PROVE receipts.

## Tree

```
kiosk-tree/
├── index.html            (generated entry, from cockpit.js data)
├── cockpit-data.json     (the cockpit dump used)
├── BUNDLE-MANIFEST.md    (this file)
├── ear/index.html        (wake-ear toy)
├── config/               (templates only — nginx + cloudflared)
└── spaces/<17 slugs>/    (index.html + space.json + icon.webp + assets/)
```

- 2026-12-16: Clouds Karaoke Stage refreshed V6 -> V7 (159,106 B) for kiosk-bundle-candidate.

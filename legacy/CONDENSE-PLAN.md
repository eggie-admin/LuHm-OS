# Repo Condense Plan — CANDIDATE / PROPOSED, Crown STOP

Ordered by Eggie Bagelface, Nov 29 2026: GitHub is in woeful need of being condensed. Anything outside the LuHm-OS plugin goes into a legacy folder that can be audited later.

Source law: AI proposes. Policy authorizes. CI proves. Human promotes.

## Keep as the live core (do NOT move)

- plugins/luhm-os/ — the plugin package (the one plugin)
- plugins/luhm-android-beta/ — Android beta lane for the same plugin system
- doctrine/ — canon source of truth files
- host/ — Python spine (host/api/luhmApiSpine.py) and harness host code
- tools/ — canon/audit tooling the CI workflows call
- .github/, .devcontainer/ — CI and studio environment
- Root files: README.md, AGENTS.md, GEMINI.md, CONTRIBUTING.md, FORKING.md, SECURITY.md, LICENSE, .gitignore, render.yaml, project.godot, export_presets.cfg, luhm-chat.json

## Move candidates for legacy/ (audit later, staged)

Top-level lumps inventoried at repo root (ref b62c9c4): addons/, androidWeb3Plugin/, artAssets/, assets/, backEndGui/, campaign/, cutscenes/, docs/, frontEnd/, game/, installPortal/, machine-harness/, manual/, media/, publicationSite/, receipts/, scenes/, scripts/, studioLanding/, systemPortal/, tests/, agents/

Classification of each (core-adjacent vs true legacy) is an audit task per folder, NOT decided by this plan. Known traps:

- game/ may hold the crowned gameplayVerticalSliceV1 material — verify before any move.
- agents/ and manual/ are referenced by doctrine and manual indexes — path references must be rewritten in the same PR as any move, or the move does not happen.
- frontEnd/ holds the Babylon/Vue/jQuery web bundle with a pinned npm lockfile — build paths break if moved carelessly.
- tests/ normally stays with the code it tests; moving it to legacy is NOT recommended.

## Staged execution (each stage = its own PR, Crown-gated)

1. Stage 0 (this PR): create legacy/ + this plan + Python environment definition. No moves.
2. Stage 1: per-folder audit manifest (folder, size, inbound references, last meaningful change, verdict).
3. Stage 2+: one folder per PR, references rewritten, CI green required, Professor Crown to merge.

## Python environment gap (found Nov 29 2026)

The repo has Python code throughout (tools/, host/) but NO environment definition: no pyproject.toml, requirements.txt, or Pipfile existed. This PR adds pyproject.toml as the candidate definition: Python 3.11+, standard-library-first per manual/vendor-reduction.md (headless control profile = Python 3 stdlib + optional SQLite), NGINX as optional edge reverse proxy per docs/thin-client-machine-pipe-v1.md (never an application replacement).

## Open blocker attached to this plan

R2: /.well-known/openai-apps-challenge returns 404 on the MCP endpoint — will bite the ChatGPT plugin connection. Fix requires the challenge token issued by OpenAI for the app; the harness (or the NGINX/Cloudflare edge in front of it) must serve that exact token at that path. Token value is NOT in this repo and must not be invented.

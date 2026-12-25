# 1Password Staging Sheet — LuHm ECDSA Tier Keys (2026-12-24)

For Geoffrey's hands. The 1Password connector fills logins in the browser;
it cannot write vault items, so these four items are created by him in the
1Password app. Everything else is already staged locally.

Create ONE item per key (Secure Note or Document), title as shown, and
attach the matching file from `private/` in this directory:

1. `LuHm ECDSA tier1-operational (2026-12-24)` → `tier1-operational.key.pem`
   - P-384 · pubkey SHA-256 `8cfe515850caea194875cca08a25ad606a90454484c60d03e42ba04ba5e4de64`
2. `LuHm ECDSA tier1-spare (2026-12-24)` → `tier1-spare.key.pem`
   - P-384 · pubkey SHA-256 `2347974fc4829e9803954e6c0c30265b5d33e8fe9758d6a1d81d87f7cb6ec43e`
3. `LuHm ECDSA tier2-escalation (2026-12-24)` → `tier2-escalation.key.pem`
   - P-384 · pubkey SHA-256 `39ddb801ebe247855a6e564dd64ef3d52aa8622627378852ae25290ce7e8789e`
4. `LuHm ECDSA tier3-sha-key (2026-12-24)` → `tier3-sha-key.key.pem`
   - P-521 (the SHA key, highest tier) · pubkey SHA-256 `e3c69d3b5a333e16cf2f7d389f16b6a6885cad972029f37125eed7ed5ac122db`

At the same sitting: set/confirm the one master passphrase over the vault
(canon key doctrine, 2026-11-30). Public halves and the delegation chain
live in `public/` here and never need vault protection.

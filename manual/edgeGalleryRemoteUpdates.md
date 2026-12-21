# Edge Gallery skill updates — proposed, not device-proven

## What the app currently documents

The AI Edge Gallery `1.0.25` release is dated 2026-12-17. Its upstream skill guide documents **Load skill from URL** and **Import local skill**. The app can also load models from Hugging Face URLs, but this is distinct from a prompt/skill update and may depend on the app version and device. The guide does not document an app-enforced detached-signature check, automatic skill refresh, a user-configurable update allowlist, or a skill-import deep link. Its URL importer is not a trusted signature verifier.

Sources:
- [AI Edge Gallery 1.0.25 release](https://github.com/google-ai-edge/gallery/releases/tag/1.0.25)
- [AI Edge Gallery Agent Skills guide](https://github.com/google-ai-edge/gallery/blob/main/skills/README.md)
- [AI Edge Gallery repository](https://github.com/google-ai-edge/gallery)

No phone/app version, model, deployed GitHub Pages host, configured signing key, live update, or receiver receipt was available during this source change. Treat those facts as **UNKNOWN**.

## Safest candidate flow

1. Keep the payload text-only. Do not add JS skills, native intents, API calls, model weights, secrets, or automatic state changes.
2. Publish each approved skill release under a commit-pinned GitHub path. A release manifest binds `version`, increasing `releaseSequence`, exact Git commit, fixed `SKILL.md` path, SHA-256, rollback target when applicable, and detached Ed25519 `sigHex`.
3. Keep the private signing key offline under Professor control. No signing key is checked in or stored in SQL. Do not create a release until Professor supplies an approved key and its public-key fingerprint through an independent trusted channel.
4. Download the manifest, public key and skill into a local folder. The trusted fingerprint is lowercase SHA-256 of the public key's SubjectPublicKeyInfo DER bytes, computed with `openssl pkey -pubin -in public.pem -outform DER | sha256sum`; confirm it out-of-band rather than trusting a key shipped beside the manifest. On a trusted workstation or approved local environment, run:

   ```sh
   python3 tools/edgeGalleryUpdateVerify.py \
     --manifest manifest.json \
     --skill-dir ./verified-skill \
     --public-key public.pem \
     --expected-key-sha256 <out-of-band-fingerprint> \
     --current-sequence <last-verified-sequence>
   ```

   The manifest signature covers the canonical compact/sorted UTF-8 JSON of every required manifest field except `signature`, without a trailing newline. The verifier makes no network requests and fails closed on bad signature, changed payload, stale sequence, unsafe path, or malformed data.
5. Import only the already verified local `SKILL.md` bytes. Do **not** paste the GitHub URL into Gallery's URL importer as a substitute for signature verification. Gallery's importer does not provide the verification receipt.
6. To roll back, retain the previous verified payload. Publish a newly signed release with a higher `releaseSequence`, whose payload hash is the previous known-good hash and whose `rollbackOf` equals that hash. Verify and import the rollback payload manually; do not silently downgrade or auto-reinstall.

GitHub is the source and pointer layer, not a durable binary archive. This proposal stores only version/pointer/hash/signature metadata plus the small text skill. There is no live endpoint, cron, SQL record, APK update, or remote mutation in this change.

## Battery and update cadence

There is no background polling or scheduled refresh. Professor initiates an update only when needed, preferably on Wi-Fi, while charging, and when the device is cool. Keep the current installed model; no model download or benchmark is part of a skill update. If Edge Gallery itself is draining battery, close its inference session and defer update/testing rather than scheduling background work.

## Phone steps for a future approved release

These are the documented Gallery taps; the verification/import flow remains conditional on a signed release and an independently trusted verifier:

1. Before opening Gallery, download the manifest and the exact `SKILL.md` from the commit-pinned release on a trusted device/environment.
2. Verify it with the approved public-key fingerprint using the local checker. If the public key/fingerprint, signature, sequence, or payload hash is missing or fails, stop. A successful local check is **not** proof the phone imported it.
3. Place the verified file in its own versioned folder on the phone (for example `luhm-update-receiver-check-v0-1-0/` containing `SKILL.md`). Keep the last known-good verified folder available for rollback.
4. In AI Edge Gallery, enter **Agent Skills**, select the intended already-installed model, tap **Skills**, tap **+**, choose **Import local skill**, and select that folder in Android's file picker.
5. In **Skills**, confirm the versioned skill name is listed. Invoke the card and ask it to report its `releaseVersion` and `releaseMarker`. Save a screenshot showing the app/model, skill listing, invocation and response as a manual observation.

Do not claim cryptographic receiver proof from that screenshot or response: the model can repeat a marker, and Gallery does not expose a trusted loaded-payload digest in the cited guide. Strong receiver proof remains **UNKNOWN** until the app provides an authenticated receipt binding its installed skill ID/version/hash to the signed release.

For rollback, preserve the old verified local folder, remove/disable the newer skill using controls actually shown by the installed app, re-import the old bytes if needed, and repeat the manual receiver check. Duplicate-skill replacement and rollback UI labels are not documented here; if the app does not clearly expose them, stop rather than overwrite or guess.

## Proof boundary

- Source verifier tests can prove signature and payload checks on local bytes.
- They cannot prove GitHub Pages/Render deployment, device model identity, Gallery import, TTS, or RSS/transceive reception.
- The receiver-check card at `edge-gallery/luhm-update-receiver-check-v0-1-0/SKILL.md` is only a harmless text probe. It does not create an Edge Gallery agent runtime or prove any live transceive receiver.
- Exact phone/app/model test receipts are still required before describing this as remotely updated or operational.

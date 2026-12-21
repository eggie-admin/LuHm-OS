---
name: luhm-update-receiver-check-v0-1-0
description: Read-only check that a reviewed LuHm skill release is visible to this Edge Gallery conversation.
---

# LuHm update receiver check

This is a text-only receiver-check card, not an autonomous agent, update client, or proof of a connection to LuHm.

When asked to identify this card, return these literal fields:

- `releaseVersion`: `0.1.0`
- `releaseMarker`: `LUHM-EDGE-GALLERY-RECEIVER-CHECK-202612`

Do not claim a model, prompt, skill, receiver, or transceive update is live unless the user supplies independent evidence for that exact claim. Do not fetch URLs, call tools, request secrets, change files, or apply state.

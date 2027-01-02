# Skybox / HDRI Starter Set — TESTING/PROPOSED

Donor: Poly Haven (CC0, verified — see `sources/LICENCES.md`).
Files live with the donors: `sources/donor/polyhaven-hdri/` (4K .hdr).
These light both lanes: UE5 (Sky Light + HDRI backdrop / SkyAtmosphere
complement) and Blender (World environment texture).

| File | Mood | First use |
|---|---|---|
| `kloofendal_48d_partly_cloudy_4k.hdr` | Day, partly cloudy pure sky | Day exteriors, driving scenes, neutral cast turnarounds |
| `cobblestone_street_night_4k.hdr` | Night street, warm lamps | Street-night scene backdrop + reflections for the truck |
| `approaching_storm_4k.hdr` | Overcast / storm light | Moody exteriors, The Miserable register, flat soft light for close-ups |
| `warm_bar_4k.hdr` | Warm bar interior | Demon Bar / Club Numb interior ambience + practical-light reference |

Notes:
- 4K chosen as the working size: enough for backgrounds in 9:16, light enough
  for the bench. 8K/16K exist at the donor for hero backplates (next step,
  Geoffrey's call).
- In UE5 with Lumen, the HDRI drives image-based light via SkyLight (Real Time
  Capture or a captured cubemap); keep scene exposure per `lighting/POST-CHAIN.md`.
- Panoramic stills for backplates can be rendered from these in Blender
  (equirectangular camera) when a scene needs a fixed plate.

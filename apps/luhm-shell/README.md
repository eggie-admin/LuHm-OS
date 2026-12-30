# LuHm Shell

Geoffrey's custom Android shell/launcher for his Samsung phone — Lum's face
instead of the stock Samsung home experience.

**v0.1.0 (spike that ships)**

- Kotlin app, package `app.eggiebagelface.luhmshell`.
- Registers as a HOME/launcher (`CATEGORY_HOME`) — selectable as the device
  shell — and also runs as a normal app.
- Home surface: one fixed stage, no scrolling. A full-bleed WebView hosts
  the bundled fallback stage (City Club plate + Lum plate art) because the
  live Lum 3D Stage Space URL is not publicly reachable. The full GLB stage
  page is self-contained in the workspace; `lum-v2.glb` is 137 MB — over
  GitHub's single-file limit — so it lands in v1.1 via an asset-delivery
  pass (Git LFS or a staged download), not in this APK.
- Translucent black-glass dock (percent-height, floats over the stage):
  **Apps** (full-screen drawer grid of every installed app, launch on tap),
  **Muse**, **Spotify**, **Phone**, **Messages**.
- Layout is percent/viewport-relative throughout — no hard pixels for
  layout (Geoffrey's layout law).

## Build

GitHub Actions (`.github/workflows/luhm-shell.yml`) builds the debug-signed
APK on any push touching `apps/luhm-shell/**`, and cuts a GitHub Release
with the APK attached on tags matching `luhm-shell-v*`.

Local build (needs JDK 17 + Android SDK 35):

```sh
cd apps/luhm-shell
./gradlew assembleDebug
# APK: app/build/outputs/apk/debug/app-debug.apk
```

Signing: Gradle's built-in debug keystore only. No vault secrets.

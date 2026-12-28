# Racer

A small top-down racing game written in Blood with the native `ui` package. A stylised arrow travels forward at constant speed along a glowing spline over a world grid. Grab the line anywhere ahead of the arrow and pull it sideways to bend the track: a wide arc sweeps from the racer's position to the dragged point under the finger, then straightens again along the new direction. The camera eases toward the new heading as the arrow steers through the bend. The view is portrait.

A glowing target marks a random point around the racer. Drive into the circle to claim it and spawn the next target. When the target is off screen, a subtle edge arc on the screen edge points toward it, curved to face the racer; it starts growing well before the target reaches the edge, stays at most a quarter circle while on the edge, then slides off the edge and opens into the full circle to overlap the real target as it comes into view. Red obstacles sit around the track; hitting one crashes the run and resets the track, so steer around them while chasing the target.

## Controls

- **Desktop:** drag the line ahead with the left mouse button. Shift-drag adds or moves a second spline point, and Option-drag adds or moves a third point, for up to three dragged spline points.
- **Android / web:** drag the line with one finger or pointer. Blood's `ui` package (0.0.25) exposes only a single pointer per view, so simultaneous multi-finger input is not wired; the game model supports up to three fingers.

Releasing keeps the bend and the new direction in the track. The bend spreads its turn evenly along the arc, so it keeps curving right up to the dragged point before continuing straight. The camera rotates toward the track heading with a delayed, eased turn. The track is a true 2D spline, so steering right or left keeps working through long chains of turns. Track segments behind the racer stay in place until they are well past the visible screen edge. The dragged point stays ahead of the racer and the bend steepness is limited, so pulling it back toward or behind the racer keeps the line visible.

## Layout

`workspace.blood` groups three packages:

- Root package `racer` holds the game logic, rendering, tests, and the desktop entry point `racer.main`.
- `web/` package `racer_web` is a `wasm32-unknown-unknown` cdylib that depends on `racer` and drives the same game through `ui.web.Surface` and Blood's browser host (`pkg/ui/web/js`).
- `android/` package `racer_android` is a `NativeActivity` cdylib that depends on `racer` and drives the same game through `ui.android.Surface`.

The web page fills the viewport. The first touch or key press asks the browser for fullscreen and locks portrait; adding it to the home screen uses the manifest's `fullscreen` display mode. The browser host uses the game's `v.on_input` path with touch-action disabled, so mouse and single-finger touch drags both work.

The Android host C sources and headers under `android/` are copies from Blood's `pkg/ui` and `pkg/ui/android` packages at v0.0.25, with one local change: `android/android/host/native_activity.c` treats every drag on a grabbed `View.on_drag` control as a control drag instead of letting vertical movement turn into a scroll.

## Commands

Run desktop tests and the desktop app from this directory:

```sh
blood test
blood run
```

Desktop build:

```sh
blood build racer.main -o racer
```

Web build (stages the Wasm surface, Blood's browser host JS, and the fullscreen shell into `web/dist`):

```sh
web/build_web.sh
```

On osprey, `web/serve.py` serves `web/dist` on `127.0.0.1:8095` as the `racer-web` systemd unit (no caching, correct `.wasm`/`.webmanifest` MIME types), and `tailscale serve --https=8445` proxies it tailnet-only at:

```text
https://osprey.gibbon-skink.ts.net:8445/
```

Rebuild with `web/build_web.sh`, then refresh the phone; no APK install is needed for phone testing. Add `?debug` to the URL for an FPS/renderer overlay.

`web/host.js` is Blood's `pkg/ui/web/js/host.js` at v0.0.25 with local performance patches: short wakeup deadlines wait on `requestAnimationFrame` instead of `setTimeout`, pointer moves coalesce to one per frame, and the canvas DPR is capped at 1.5. `web/patch_ui_wgsl.py` also patches the staged `ui.wgsl` so straight line strokes project onto the segment analytically instead of running the Bezier Newton loop per pixel, which is most of the game's grid fill cost on phone GPUs.

Android build and install (needs Android SDK, NDK, and JDK 17; defaults match this machine):

```sh
android/build_apk.sh
adb install -r android/racer.apk
adb shell am start -n com.brian.racer/android.app.NativeActivity
```

The script defaults to:

- `ANDROID_HOME=/opt/homebrew/share/android-commandlinetools`
- `ANDROID_NDK_HOME=$ANDROID_HOME/ndk/28.2.13676358`
- `JAVA_HOME=/opt/homebrew/opt/openjdk@17`

The app installs as package `com.brian.racer` and appears as **Racer**. The APK is debug-signed (`android/debug.keystore`).

## Files

- `main.blood`: game state, spline math, camera spring, targets, obstacles, pointer handling, canvas painting, and desktop entry point.
- `main_tests.blood`: logic and headless UI tests.
- `web/main.blood`: the `open_surface`/`step_surface`/`edit_surface`/`read_surface_*` Wasm exports and the `Session` hot-box storage.
- `web/index.html`, `web/app.js`, `web/manifest.webmanifest`, `web/icon-*.png`: fullscreen web shell and home-screen manifest.
- `web/build_web.sh`: builds `web/dist/surface.wasm` and stages Blood's browser host JS from `ui.web`, substituting the locally patched `web/host.js` and `web/patch_ui_wgsl.py`'s patched `ui.wgsl`.
- `web/serve.py`, `web/racer-web.service`: loopback static server with no-store headers and correct MIME types, run by systemd behind `tailscale serve`.
- `android/main.blood`: the four `blood_android_*` bridge exports and the `Session` hot-box storage.
- `android/AndroidManifest.xml`: portrait, fullscreen, no-action-bar `NativeActivity` manifest.
- `android/build_apk.sh`: builds the arm64 cdylib, packages the APK with `aapt2`, aligns it, and signs it.

## Blood references for a new session

Blood's skill is installed at `~/.blood/toolchains/v0.0.25/share/skill/SKILL.md` and copied into `~/.config/opencode/skills/blood/` so OpenCode picks it up automatically. Offline guides are also available from the `blood` command:

```sh
blood guide list
blood guide ui
blood guide ffi
blood guide packages
blood guide std
blood show --docs ui.View.on_drag
```

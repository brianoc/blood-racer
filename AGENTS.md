# Racer agent notes

This file is the working agreement for every session in this repository. Read `README.md` first. This is a Blood workspace (`workspace.blood`, members `.`, `web`, and `android`): the root package `racer` holds the game and desktop entry point, `web/` builds `racer_web` as a Wasm cdylib for the browser host, and `android/` builds `racer_android` as an Android `NativeActivity` cdylib that depends on it.

## Working agreement

- After every game change, rebuild the web build with `web/build_web.sh` and refresh the phone at `https://osprey.gibbon-skink.ts.net:8445/` (tailnet only, fullscreen on first touch, add to home screen for fullscreen). No APK install is needed for phone testing. The Android APK path remains available for native testing: `android/build_apk.sh`, then `adb -s <pixel-8-serial> install -r android/racer.apk`, then `adb -s <pixel-8-serial> shell am start -n com.brian.racer/android.app.NativeActivity`; if no phone is connected or an install fails, report that clearly in the final reply.
- Keep documentation current. When behavior, controls, layout, commands, or the build process changes, update `README.md` and this file so they describe the current state.
- Do not turn the main docs into a change log. Describe how things work now, delete stale details, and keep the prose short and tidy.
- Do not skip verification. Run `blood test`, `blood check`, `blood lint`, and `blood build racer.main -o racer` before finishing.
- Do each task in its own git worktree and branch off `main` so multiple tasks can run in parallel. When a task is done and verified, commit on that branch, merge the branch back into `main`, rebuild the web app from the merged `main` checkout with `web/build_web.sh`, then push `main` to `origin`. No need to push the built web app (`web/dist` is ignored and served locally).

## Workflow

- Use `blood` from `$HOME/.blood/bin` (Blood 0.0.25). In a fresh shell, `export PATH="$HOME/.blood/bin:$PATH"`.
- Write Blood as the skill describes: no `let mut`, no trailing semicolons, brace closures `{ x => ... }`, `.Some(x)`, `pub` on exported items.
- Inner loop: `blood test` from this directory. Finish with `blood check`, `blood lint`, and `blood build racer.main -o racer`. For a phone check, run `web/build_web.sh`; no test or lint step runs the browser host, so smoke-test the staged Wasm if you change the bridge.
- Desktop app: `blood run` or `./racer`.

## Web

- `web/main.blood` mirrors the Android bridge against `ui.web.Surface<racer.Msg>` in `racer.State`; `state.touch` stays false so the game uses `v.on_input` (mouse and single-finger pointer events). It sets `state.host_now_ns` from the JS clock so frame `dt` is real time on the web (`state.host_now_ns == 0` falls back to `std.perf.now_ns` on native hosts). `web/build_web.sh` builds `racer_web --emit cdylib --target wasm32-unknown-unknown` into `web/dist/surface.wasm`, copies `abi.js`, `trap.js`, `window.js`, `render.js`, `editor.js` and `ui.wgsl` from the cached `ui.web` / `ui` packages, and substitutes the local `web/host.js`. Do not hand-edit `web/dist`; it is ignored by Git.
- `web/host.js` is a copy of Blood's `pkg/ui/web/js/host.js` v0.0.25 with three local performance patches: short `.At` deadlines (up to 34 ms, including the game's 16 ms tick) wait on `requestAnimationFrame` until due instead of `setTimeout`, `pointermove` events coalesce to one per animation frame, and canvas DPR is capped at 1.5. Keep those patches when updating Blood's host; `?debug` shows renderer/FPS/viewport/canvas pixels.
- `web/patch_ui_wgsl.py` stages the `ui.wgsl` used by the web host from Blood's `pkg/ui/linux/shaders.wgsl.inc` with a line-stroke fast path (`s.info.w == 0u`): straight strokes project onto the segment analytically instead of running five Bezier Newton steps per pixel. This is the main grid fill-cost fix on mobile GPUs; fail the build if the patch text no longer matches.
- `web/serve.py` serves `web/dist` on `127.0.0.1:8095` with `Cache-Control: no-store` and correct `.wasm`/`.webmanifest` MIME types. The `racer-web.service` unit (copy in `web/racer-web.service`, installed at `/etc/systemd/system/`) runs it as `ubuntu`; `tailscale serve --https=8445` proxies it tailnet-only at `https://osprey.gibbon-skink.ts.net:8445/`. Use `sudo` for `tailscale serve` changes; never bind a server to `0.0.0.0`.
- Blood 0.0.25's `ui.web` host tracks one pointer at a time in `window.js`, so browser single-finger drag works but simultaneous multi-touch does not without changing the host JS. The shell in `web/index.html`/`web/app.js` fills `100dvh`, requests fullscreen and portrait lock on the first touch or key, and ships a `manifest.webmanifest` with `display: fullscreen` for Add to home screen.

## Android

- Rebuild and sign the APK with `android/build_apk.sh`; install on the Pixel 8 with `adb -s <pixel-8-serial> install -r android/racer.apk` and launch with `adb -s <pixel-8-serial> shell am start -n com.brian.racer/android.app.NativeActivity`.
- Defaults in the script: SDK `/opt/homebrew/share/android-commandlinetools`, NDK `28.2.13676358`, JDK `/opt/homebrew/opt/openjdk@17`, build-tools `35.0.0`, platform `android-35`. Package id is `com.brian.racer`; launch component `com.brian.racer/android.app.NativeActivity`.
- The state field `touch` is set true only by the Android bridge. `draw` selects `v.on_drag` for touch and `v.on_input` for desktop/web; `v.on_drag` is what sets `REQ_DRAGGING` so the Android host grants the gesture to the canvas.
- Files under `android/android/host/`, `android/android/AndroidApp.h`, `android/mac/ui_types.h`, and the `ui_*.h` files are vendored from Blood's `pkg/ui` and `pkg/ui/android` v0.0.25. The only local change is in `android/android/host/native_activity.c`: a drag on a grabbed `View.on_drag` control stays with the control instead of becoming a scroll when movement is mostly vertical. Do not overwrite that file without preserving the patch.
- Blood 0.0.25 `ui` delivers only one pointer per view, so Android single-finger drag works but simultaneous multi-touch cannot be wired without extending the host input ABI.

## Docs for a new session

- Project docs: `README.md`.
- Blood skill: `~/.blood/toolchains/v0.0.25/share/skill/SKILL.md` (also copied to `~/.config/opencode/skills/blood/`).
- Offline guides: `blood guide list`, `blood guide ui`, `blood guide ffi`, `blood guide packages`, `blood guide std`.
- Look up a signature or doc: `blood show --docs SYM`, `blood map --sig 'ui.*'`.

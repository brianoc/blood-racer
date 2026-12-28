# Racer agent notes

This file is the working agreement for every session in this repository. Read `README.md` first. This is a Blood workspace (`workspace.blood`, members `.` and `android`): the root package `racer` holds the game and desktop entry point, and `android/` builds `racer_android` as an Android `NativeActivity` cdylib that depends on it.

## Working agreement

- After every game change, install the updated build on the Pixel 8 phone. Delegate the build, install, and launch to a subagent unless there is a reason not to. Find the phone with `adb devices -l`, build and sign with `android/build_apk.sh`, install with `adb -s <pixel-8-serial> install -r android/racer.apk`, and launch with `adb -s <pixel-8-serial> shell am start -n com.brian.racer/android.app.NativeActivity`. If the phone is not connected or an install fails, report that clearly in the final reply.
- Keep documentation current. When behavior, controls, layout, commands, or the build process changes, update `README.md` and this file so they describe the current state.
- Do not turn the main docs into a change log. Describe how things work now, delete stale details, and keep the prose short and tidy.
- Do not skip verification. Run `blood test`, `blood check`, `blood lint`, and `blood build racer.main -o racer` before installing on the phone and finishing.

## Workflow

- Use `blood` from `$HOME/.blood/bin` (Blood 0.0.25). In a fresh shell, `export PATH="$HOME/.blood/bin:$PATH"`.
- Write Blood as the skill describes: no `let mut`, no trailing semicolons, brace closures `{ x => ... }`, `.Some(x)`, `pub` on exported items.
- Inner loop: `blood test` from this directory. Finish with `blood check`, `blood lint`, and `blood build racer.main -o racer`.
- Desktop app: `blood run` or `./racer`.

## Android

- Rebuild and sign the APK with `android/build_apk.sh`; install on the Pixel 8 with `adb -s <pixel-8-serial> install -r android/racer.apk` and launch with `adb -s <pixel-8-serial> shell am start -n com.brian.racer/android.app.NativeActivity`.
- Defaults in the script: SDK `/opt/homebrew/share/android-commandlinetools`, NDK `28.2.13676358`, JDK `/opt/homebrew/opt/openjdk@17`, build-tools `35.0.0`, platform `android-35`. Package id is `com.brian.racer`; launch component `com.brian.racer/android.app.NativeActivity`.
- The state field `touch` is set true only by the Android bridge. `draw` selects `v.on_drag` for touch and `v.on_input` for desktop; `v.on_drag` is what sets `REQ_DRAGGING` so the Android host grants the gesture to the canvas.
- Files under `android/android/host/`, `android/android/AndroidApp.h`, `android/mac/ui_types.h`, and the `ui_*.h` files are vendored from Blood's `pkg/ui` and `pkg/ui/android` v0.0.25. The only local change is in `android/android/host/native_activity.c`: a drag on a grabbed `View.on_drag` control stays with the control instead of becoming a scroll when movement is mostly vertical. Do not overwrite that file without preserving the patch.
- Blood 0.0.25 `ui` delivers only one pointer per view, so Android single-finger drag works but simultaneous multi-touch cannot be wired without extending the host input ABI.

## Docs for a new session

- Project docs: `README.md`.
- Blood skill: `~/.blood/toolchains/v0.0.25/share/skill/SKILL.md` (also copied to `~/.config/opencode/skills/blood/`).
- Offline guides: `blood guide list`, `blood guide ui`, `blood guide ffi`, `blood guide packages`, `blood guide std`.
- Look up a signature or doc: `blood show --docs SYM`, `blood map --sig 'ui.*'`.

# Racer

A small top-down racing game written in Blood with the native `ui` package. A stylised arrow travels forward at constant speed along a glowing spline over a world grid. Grab the line anywhere ahead of the arrow and pull it sideways to bend the track: a wide arc sweeps from the racer's position to the dragged point under the finger, then straightens again along the new direction. The camera eases toward the new heading as the arrow steers through the bend. The view is portrait.

A glowing target marks a random point off to the side. Drive into the circle to claim it and spawn the next target. When the target is off screen, a subtle edge arc points toward it and grows into the full circle as you get close. Red obstacles sit around the track; hitting one crashes the run and resets the track, so steer around them while chasing the target.

## Controls

- **Desktop:** drag the line ahead with the left mouse button. Shift-drag adds or moves a second spline point, and Option-drag adds or moves a third point, for up to three dragged spline points.
- **Android:** drag the line with one finger. Blood's `ui` package (0.0.25) exposes only a single pointer to views, so simultaneous multi-finger input is not wired; the game model supports up to three fingers.

Releasing keeps the bend and the new direction in the track. The bend spreads its turn evenly along the arc, so it keeps curving right up to the dragged point before continuing straight. The camera rotates toward the track heading with a delayed, eased turn. The track is a true 2D spline, so steering right or left keeps working through long chains of turns. Track segments behind the racer stay in place until they are well past the visible screen edge. The dragged point stays ahead of the racer and the bend steepness is limited, so pulling it back toward or behind the racer keeps the line visible.

## Layout

`workspace.blood` groups two packages:

- Root package `racer` holds the game logic, rendering, tests, and the desktop entry point `racer.main`.
- `android/` package `racer_android` is a `NativeActivity` cdylib that depends on `racer` and drives the same game through `ui.android.Surface`.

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

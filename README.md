# SyncOff

**A vintage walnut-and-brass analog DJ booth for Android — no waveforms, no BPM readout, no Key, no AutoDJ, and no Sync.**

SyncOff is built on top of [`JaviLabarumDJ/mixxx-android`](https://github.com/JaviLabarumDJ/mixxx-android) (which ports [`mixxxdj/mixxx`](https://github.com/mixxxdj/mixxx) to Android), keeping **100% of the real audio, USB, MIDI, and DVS hardware stack** while stripping away modern visual crutches so DJs can mix purely by ear like on classic 1980s turntables.

---

## Features

- **Single vintage wooden booth skin (`Skins/SyncOff/`):**
  - Twin Technics SL-1200 MK2–inspired turntables encased in procedural oiled-walnut side cheeks and aged-brass trim (`Theme/WoodGrain.qml`).
  - Dual-zone vinyl platter touch control: inner wax scratches/backcues (`scratch_position`), outer 36-dot strobe rim nudges tempo (`jog`).
  - Circular cropped album cover art spinning directly inside each record's center label (`OpacityMask`, cached in GPU at 256×256) with brass rim, cue marker sticker, silver spindle pin, and vintage `SIDE A` / `SIDE B · 33⅓ RPM` fallback when no cover is present.
  - Interactive S-shaped tonearm (`Tonearm.qml`) with Law-of-Cosines kinematics: parks in the rest clip when empty, lands on the outer lead-in groove (`0.78·R`) at `00:00`, stops at the inner run-out groove (`0.34·R`) before the label, supports real **Needle Drop** dragging with live `MM:SS` readout, and double-tap turret reset.
  - Long-travel vertical pitch fader matching Mixxx's real `rate_ratio` and `rate_dir` (`−` up / `+` down by default, `±8%` / `±16%`, `QUARTZ 0`, momentary `−` / `+` bend buttons, and sideways vernier fine-drag).
  - Brushed 2-channel analog mixer: `GAIN`, 3-band `HIGH / MID / LOW` EQ (tap label to kill), `PFL` headphone cue, channel & stereo `[Main]` LED VU ladders, `CUE/MIX`, `PHONES`, `MASTER`, long channel faders, and `A | B` crossfader.
- **Hard `SYNC` / `Quantize` / `Keylock` / `AutoDJ` neutralization:**
  - Neutralized in **74 bundled controller XML mappings** and **59 controller JS scripts** (232 calls blocked, zero syntax errors).
  - Runtime QML guard (`assets/qml/main.qml`) loaded after `Mixxx.Core.ready` that keeps `sync_enabled`, `sync_leader`, `sync_mode`, `sync_key`, `quantize`, `keylock`, and `[AutoDJ] enabled` at `0`, and restores the manual `rate` if a custom mapping fires `beatsync` / `beatsync_tempo`.
  - *Note:* because the project reuses the prebuilt `libmixxx_arm64-v8a.so`, an external custom XML calling `beatsync_phase` directly in C++ can only be blocked 100% by patching and recompiling `synccontrol.cpp`.
- **Clean local Vinyl Crates (`CRATES`):**
  - Local music, playlists, crates, history, recordings, and USB drives only — hides BPM, Key, rating, waveforms, streaming tabs (`Deezer`/`Beatport`/`Tidal`), `+ AUTO`, `STEMS`, and `RB XML`.
- **Unified wood & brass branding everywhere:**
  - Custom adaptive walnut-and-vinyl launcher icon (`res/drawable/ic_launcher_*.xml`).
  - Native Android 12+ dark espresso splash theme (`SyncOffTheme`, `splash_syncoff.xml`) + QML wooden startup plaque.
  - Full walnut-and-brass styling across **Settings**, **Crates**, **Exit dialog**, and global controls.
- **Real `mixxx-android` hardware stack preserved:**
  - Oboe/PortAudio low-latency audio, DJ **Splitter Cable (`SPLIT`)**, direct USB UAC1/UAC2 driver (`AndroidUsbAudioDevice`), MIDI/HID USB controllers, BLE MIDI, MIDI Learn, session recording (`REC`), and **`VinylControlXwax` DVS / Timecode** (including Traktor Scratch MK1/MK2, Serato CV02, MixVibes).
  - Isolated package ID (`org.syncoff.mixxx`) installs side-by-side with `org.mixxx` without overwriting its database or settings.

---

## Building from Source

Prebuilt native libraries (`libs/`) are **not** committed to this repository. To build:

1. Build or obtain the Android native libraries from [`JaviLabarumDJ/mixxx-android`](https://github.com/JaviLabarumDJ/mixxx-android) (`build-android/android-build/libs`).
2. Symlink (or copy) `libs/` into this directory:
   ```bash
   ln -s /path/to/mixxx-android/build-android/android-build/libs libs
   ```
3. Copy `gradle.properties.example` to `gradle.properties` and set `qtAndroidDir` / `qt5AndroidDir`.
4. Add `local.properties` with `sdk.dir=/path/to/Android/Sdk`.
5. Build the debug APK:
   ```bash
   ./gradlew assembleDebug
   ```

> **Note:** For a signed Play/public release, add a `signingConfigs.release` block with your keystore and disable the inherited Mixxx GitHub `AppUpdate` section in `assets/qml/Settings/About.qml`.

---

## Timecode / DVS Note (e.g., NI Traktor Audio 6)

`VinylControlXwax` and full-duplex multichannel capture (`AndroidUsbAudioDevice`) are compiled into `libmixxx_arm64-v8a.so`. For cards with >2 inputs:

1. Connect via **powered USB-C PD hub** or the interface's external power supply.
2. Pre-configure **PHONO / LINE** mode on a desktop if the hardware lacks physical switches (e.g., Traktor Audio 6).
3. In **Settings → Audio & Outputs**, set **Mixxx USB driver** to **ALWAYS** and route `Vinyl control 1` / `Vinyl control 2` inputs.
4. In **Settings → Timecode / DVS**, select your vinyl type and enable **`VINYL ON`**.

---

## Credits & License

- Built on [`JaviLabarumDJ/mixxx-android`](https://github.com/JaviLabarumDJ/mixxx-android) and [`mixxxdj/mixxx`](https://github.com/mixxxdj/mixxx).
- Licensed under **GNU GPL-2.0-or-later** — see [`LICENSE`](LICENSE) and [`COPYING`](COPYING).

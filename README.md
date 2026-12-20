<div align="center">

# SYNCOFF

**Analog Wood Booth · No Sync · Vinyl Only**

A handcrafted walnut-and-brass 1980s DJ booth for Android — **no waveforms, no BPM readout, no Key, no AutoDJ, no Stems, no Streaming, and no Sync.**

Built on top of [`JaviLabarumDJ/mixxx-android`](https://github.com/JaviLabarumDJ/mixxx-android) and [`mixxxdj/mixxx`](https://github.com/mixxxdj/mixxx), keeping the real low-latency audio, USB, MIDI, and DVS hardware stack intact so you can mix **purely by ear**.

![Platform](https://img.shields.io/badge/Android-10%2B%20(arm64--v8a)-b8873c?style=for-the-badge)
![APK Size](https://img.shields.io/badge/APK-~94%20MB-52b86a?style=for-the-badge)
![Version](https://img.shields.io/badge/Version-1.0.0-e89c3c?style=for-the-badge)
![License](https://img.shields.io/badge/License-GPL--2.0--or--later-4a2e1a?style=for-the-badge)

<br/>

<img src="docs/screenshots/booth-loaded.png" alt="SyncOff walnut-and-brass analog DJ booth with circular spinning cover art" width="100%"/>

</div>

---

## Why SyncOff?

Modern DJ apps make it effortless to watch beatgrids, match BPM numbers, and hit Sync. **SyncOff strips all visual crutches away** while preserving real DJ hardware compatibility — your controller, splitter cable, USB audio interface, and timecode vinyls all work natively, **just without Sync or visual aids**.

---

## Screenshots

<table>
  <tr>
    <td width="50%" align="center">
      <img src="docs/screenshots/pitch-polarity.png" alt="Authentic SL-1200 pitch polarity"/>
      <br/><sub><b>SL-1200 Pitch Polarity</b> — UP slows down (−%), DOWN speeds up (+%) matching Mixxx's real <code>rate_ratio</code></sub>
    </td>
    <td width="50%" align="center">
      <img src="docs/screenshots/needle-drop.png" alt="Interactive S-shaped tonearm needle drop"/>
      <br/><sub><b>Interactive Needle Drop</b> — Exact arc kinematics from outer groove (0.78·R) to inner run-out (0.34·R)</sub>
    </td>
  </tr>
  <tr>
    <td width="50%" align="center">
      <img src="docs/screenshots/crates.png" alt="Clean mahogany Vinyl Crates"/>
      <br/><sub><b>Vinyl Crates</b> — Local music, playlists, crates & USB drives (zero BPM, Key, waveforms, or streaming)</sub>
    </td>
    <td width="50%" align="center">
      <img src="docs/screenshots/settings-audio.png" alt="Walnut Audio and Outputs settings"/>
      <br/><sub><b>Audio & Outputs</b> — Android Oboe, DJ Splitter, USB multichannel, Hybrid mode & RubberBand</sub>
    </td>
  </tr>
  <tr>
    <td width="50%" align="center">
      <img src="docs/screenshots/settings-controllers.png" alt="Walnut DJ Controllers settings"/>
      <br/><sub><b>DJ Controllers</b> — USB/MIDI OTG, BLE MIDI, MIDI Learn & 100+ built-in mappings</sub>
    </td>
    <td width="50%" align="center">
      <img src="docs/screenshots/splash.png" alt="SyncOff walnut startup splash screen"/>
      <br/><sub><b>Native & QML Branding</b> — Custom walnut-and-vinyl launcher icon, splash & unified wood theme</sub>
    </td>
  </tr>
</table>

---

## Features

### 1. Single Vintage Wooden Booth (`Skins/SyncOff/`)
- **Procedural oiled-walnut & brass cabinet** (`Theme/WoodGrain.qml`) wrapping both decks, mixer, Crates, Settings, dialogs, and startup screen — zero heavy bitmaps or shaders.
- **Twin Technics SL-1200 MK2–inspired turntables (`TurntableDeck.qml`):**
  - Dual-zone touch platter: **inner vinyl scratches/backcues** (`scratch_position`), **outer 36-dot strobe rim nudges tempo** (`jog`).
  - **Spinning circular album cover art** pressed inside each record's center label (`OpacityMask`, GPU-cached at 256×256) with brass lacquer ring, white cue sticker, silver spindle pin, and vintage `SIDE A` / `SIDE B · 33⅓ RPM` fallback when no cover is embedded.
  - **Interactive S-shaped tonearm (`Tonearm.qml`):** Law-of-Cosines kinematics so `0.0` lands on the outer lead-in groove (`0.78·R`), `1.0` stops at the inner run-out groove (`0.34·R`) before the label, and unloaded decks park cleanly in the right-side rest clip. Drag the headshell to perform a real **Needle Drop** (shows live groove ring + `MM:SS` readout only), or double-tap the turret to return to `00:00`.
  - **Long-travel vertical pitch fader (`AnalogFader.qml`):** follows Mixxx's real `rate_ratio` and `rate_dir` (`−` up / `+` down by default), green `QUARTZ 0%` lock LED & reset button, `±8%` / `±16%` toggle, momentary `−` / `+` bend buttons, and sideways vernier fine-drag precision.
  - Pure transport: **`START / STOP`**, **`CUE`**, and **`LOAD`**.
- **2-channel analog club mixer (`AnalogMixer.qml`):**
  - `GAIN`, 3-band `HIGH / MID / LOW` EQ (tap label to kill), amber `PFL` headphone cue, channel & stereo `[Main]` LED VU ladders, `CUE/MIX`, `PHONES`, `MASTER`, long channel faders, and `A | B` crossfader.
- **Minimal console header:** `SYNCOFF` · `CRATES` · `SPLIT` (L/R splitter cable) · `REC` (session recording) · `⚙` (full hardware & library settings).

### 2. Two-Layer `SYNC` Neutralization
1. **Controller mappings layer (`assets/controllers/`):** `sync_enabled`, `sync_mode`, `sync_leader`, `sync_master`, `sync_key`, `beatsync`, `beatsync_phase`, `beatsync_tempo`, `quantize`, and `keylock` are neutralized across **74 XML mappings** (validated XML) and **59 JS scripts** (232 calls blocked, `node --check`: 0 errors).
2. **Runtime QML guard (`assets/qml/main.qml`):** loaded after `Mixxx.Core.ready` and dynamically scaled to `[App] num_decks`; forces `sync_*`, `quantize`, `keylock`, and `[AutoDJ] enabled` to `0`, and restores each deck's manual `rate` if a custom mapping fires `beatsync` or `beatsync_tempo`.

> **Technical note:** Because SyncOff reuses the prebuilt `libmixxx_arm64-v8a.so`, an external user-imported XML calling `beatsync_phase` directly in C++ could still execute that single snap inside the engine before QML cancels it. Blocking that path unconditionally requires recompiling `synccontrol.cpp`.

### 3. Lightweight & Fast (~94 MB APK, −61% smaller)
Compared to the initial 242 MB debug build, unused features and uncompressed binaries have been stripped cleanly:
- **Removed `libonnxruntime.so` (−34 MB):** AI Stems separation is not part of SyncOff (`res/values/libs.xml` updated via `excludedTokens`).
- **Compressed native libraries (`useLegacyPackaging = true`):** cuts `lib/arm64-v8a` inside the APK from ~221 MB uncompressed down to ~80 MB while preserving `keepDebugSymbols` for Android 10–13 `patchelf` compatibility.
- **Pruned unused assets:** legacy desktop skins (`assets/skins/`), sampler pads (`assets/samples/`), extra Android skins (`Booth`, `LABARUM`, `Lite`), hidden streaming views (`Library/Streaming/` — also eliminating background Audius requests), and unused desktop SVG templates.
- **Cold launch:** ~1.1 s on a Lenovo TB331FC (Android 14) with zero QML errors.

### 4. Side-by-Side Install & In-App Updates
- **Isolated package ID:** `org.syncoff.mixxx` (installs cleanly alongside `org.mixxx` with its own database and settings under `/data/user/0/org.syncoff.mixxx/files`).
- **Self-hosted GitHub updater (`src/org/mixxx/AppUpdater.java`):** redirects update checks straight to **`JaviLabarumDJ/SyncOff`** releases instead of upstream `mixxx-android`.

---

## Real Hardware & Timecode / DVS

All real `mixxx-android` drivers are preserved:
- **Audio:** Android Oboe, low-latency buffer tuning, `SPLIT` mono splitter cable, direct USB UAC1/UAC2 (`AndroidUsbAudioDevice`), Hybrid mode (tablet Master + controller headphones), RubberBand v4.
- **Controllers:** USB OTG MIDI/HID, Bluetooth MIDI (BLE MIDI), MIDI Learn, and 100+ built-in mappings (`DDJ-400`, `FLX4`, `Inpulse`, etc.).
- **DVS / Timecode (`VinylControlXwax`):** Traktor Scratch MK1/MK2, Serato CV02, MixVibes V2 / 7".

### Quick DVS Checklist (e.g., NI Traktor Audio 6)
1. Power the interface with its **external PSU** or a **powered USB-C PD hub**.
2. Pre-configure **PHONO / LINE** on a desktop if the hardware has no physical switch (e.g., Traktor Audio 6).
3. In **Settings → Audio & Outputs**, set **Mixxx USB driver** to **ALWAYS** and route `Vinyl control 1` (ch 1–2) & `Vinyl control 2` (ch 3–4).
4. In **Settings → Timecode / DVS**, select your vinyl type and enable **`VINYL ON`**.

---

## Verification & Known Testing Status

| Area | Status |
|---|---|
| Lenovo TB331FC (Android 14, 1920×1200) | Verified live (booth, cover art, tonearm needle drop, pitch polarity, Crates, Audio/Controllers/About settings, custom icon & splash, 94 MB APK) |
| QML & Controller JS/XML checks | Verified (`qmllint`: 0 syntax errors, `node --check`: 0 errors, XML parser: 0 bad files) |
| Physical USB OTG controller hot-plug | Pending physical hardware test |
| Splitter cable / USB multichannel / Traktor Audio 6 DVS | Pending physical hardware test |
| Narrow portrait phone layout (`A \| MIX \| B`) | Implemented, pending physical phone test |

---

## Building from Source

Prebuilt native libraries (`libs/`) are **not** tracked in Git.

1. Build or obtain the Android native libraries from [`JaviLabarumDJ/mixxx-android`](https://github.com/JaviLabarumDJ/mixxx-android) (`build-android/android-build/libs`).
2. Symlink or copy `libs/` into the repo root:
   ```bash
   ln -s /path/to/mixxx-android/build-android/android-build/libs libs
   ```
3. Copy `gradle.properties.example` → `gradle.properties` and set `qtAndroidDir` / `qt5AndroidDir`.
4. Create `local.properties` with `sdk.dir=/path/to/Android/Sdk`.
5. Build the APK:
   ```bash
   ./gradlew assembleDebug
   ```

> **Release signing:** Add a `signingConfigs.release` block pointing to your keystore (never commit `.jks` / `.keystore` / `keystore.properties`).

---

## Credits & License

- Built on [`JaviLabarumDJ/mixxx-android`](https://github.com/JaviLabarumDJ/mixxx-android) and [`mixxxdj/mixxx`](https://github.com/mixxxdj/mixxx).
- Licensed under **GNU GPL-2.0-or-later** — see [`LICENSE`](LICENSE) and [`COPYING`](COPYING).

<div align="center">
  <img src="docs/screenshots/settings-about.png" alt="SyncOff About and Updates screen" width="85%"/>
</div>

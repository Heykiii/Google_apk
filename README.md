# Minimal — a 3-skill phone for the Pixel 2 XL

A black-and-yellow home screen with exactly three skills: **Notes** (Notion), **Gemini**, **Call**.
The same Flutter code runs on Android (LineageOS) now and on Linux phones (postmarketOS / Droidian) later.

```
lib/
  main.dart               home screen + refresh timers
  config.dart             ← edit this: your signature, weather city, app package names
  theme.dart              black + yellow palette
  platform/bridge.dart    the only interface the UI uses
  platform/android_bridge.dart   → talks to MainActivity.kt
  platform/linux_bridge.dart     → nmcli, bluetoothctl, mmcli, gnome-calls
  services/weather.dart   open-meteo.com (free, no key)
  widgets/                clock card, tiles, status pills, dock
android/app/src/main/     manifest (registers as HOME) + Kotlin bridge
tools/lockdown.sh         optional: hide stock apps
```

## Gestures

| Do this | Happens |
|---|---|
| Tap **Notes** | opens Notion |
| Hold **Notes** or swipe up on the clock | speak a note, it's sent into Notion |
| Tap **Gemini** | opens Gemini |
| Hold **Gemini** | Gemini starts listening |
| Tap **Call** | dialer |
| Tap WiFi / Bluetooth / SIM pill | quick panel (Android) or toggle (Linux) |
| Long-press the clock or tap the left dock icon | **Focus mode**: hides Notes & Gemini, only Call stays |
| Right dock icon | Google account settings |

---

## Part 1 — Put LineageOS on the phone (one time)

> ⚠️ Unlocking the bootloader **erases the phone**. Back up first.
> Only Pixel 2 XLs bought from Google can unlock. Carrier (Verizon) units can't.

1. On your computer install **platform-tools** (adb + fastboot).
2. Phone: Settings → About → tap *Build number* 7× → Developer options → turn on **OEM unlocking** and **USB debugging**.
3. ```
   adb reboot bootloader
   fastboot flashing unlock        # confirm on the phone with the volume keys + power
   fastboot flashing unlock_critical
   ```
4. Follow the official guide at **wiki.lineageos.org/devices/taimen/install** to flash the recovery and LineageOS 22.2.
5. In recovery, also sideload **MindTheGapps** (the arm64 build for Android 15) *before the first boot*.
   Without it: no Google account, no Play Store, no Gemini.
6. Boot, sign in with your Google account, insert your SIM, and install **Notion** and **Gemini** from the Play Store.
7. Settings → Apps → Default apps → **Digital assistant** → choose **Gemini** (makes "hold to talk" work).

## Part 2 — Build and install Minimal

### Easiest: download the APK
Every push to `main` builds the APK on GitHub. Open the repo's **Releases** page
(on the phone itself), download `minimal.apk`, tap it, allow "Install unknown apps",
then press Home → **Minimal → Always**. This works on the stock Android 11 too; Part 1 is optional.

### Or build it yourself
On your computer, with the Flutter SDK installed (`flutter doctor` should be green for Android):

```bash
# 1. generate the Gradle/Android scaffolding
flutter create --org dev.minimal --platforms android,linux minimal_phone_build

# 2. copy this project's files over the generated ones
cp -r lib pubspec.yaml analysis_options.yaml minimal_phone_build/
cp android/app/src/main/AndroidManifest.xml minimal_phone_build/android/app/src/main/
cp android/app/src/main/kotlin/dev/minimal/minimal_phone/MainActivity.kt \
   minimal_phone_build/android/app/src/main/kotlin/dev/minimal/minimal_phone/

# 3. build and install
cd minimal_phone_build
flutter pub get
flutter build apk --release
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

Press the **home button**. Android asks which home app to use → **Minimal → Always**.

Optional, so the phone really has only 3 skills:
```bash
bash tools/lockdown.sh     # hides browser, music, gallery... (undo: adb shell pm enable <pkg>)
```

### Quick test without a phone
`flutter run -d linux` opens the same home screen on a Linux PC. The status pills read your PC's real WiFi and Bluetooth.

---

## Part 3 — Later: real Linux

When you want to move to postmarketOS or Droidian, build with `flutter build linux` and set the
binary as the session's only fullscreen app (for example with the `cage` kiosk compositor:
`cage -- ./minimal_phone`). The `LinuxBridge` already uses:

| Skill | Linux tool |
|---|---|
| Notes / Gemini | web app windows (Chromium `--app`, Epiphany, or Firefox kiosk) |
| Call | GNOME Calls + ModemManager |
| WiFi | `nmcli radio wifi on/off` |
| Bluetooth | `bluetoothctl power on/off` |
| SIM | `mmcli` (operator name + signal) |
| Google | GNOME Online Accounts |

Reminder: on mainline Linux the Pixel 2 XL's screen doesn't work yet (missing Display Stream
Compression in the kernel), so Part 3 is a hobby project for now.

## Notes
- **Voice notes** need a speech engine. The Google app (included with MindTheGapps) provides one.
- **WiFi/Bluetooth**: since Android 10, apps can't switch the radios themselves, so the pills open
  the system quick panel. On Linux they toggle directly.
- **Weather** defaults to Yerevan. Change `latitude` / `longitude` in `lib/config.dart`.

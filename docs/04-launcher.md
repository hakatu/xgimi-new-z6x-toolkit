# 04 — Launcher: CleanYourTV, configured for the Z6X

The launcher is [CleanYourTV](https://github.com/Gathin23/cleanyourtv) — a ~313 KB native app that
replaces the stock home screen with a dark, Apple-TV-style dock and grid. It is MIT-licensed and needs
no root. `launcher/` in this kit is the same source with the XGIMI values filled in, and
`apk/cleanyourtv-xgimi.apk` is a prebuilt release of it.

![Home](../screenshots/home.jpg)

## What is XGIMI-specific in the config

`launcher/app/src/main/res/values/config.xml`:

```xml
<string-array name="dock_apps">
    <item>com.apple.atve.androidtv.appletv</item>
    <item>io.gh.reisxd.tizentube.cobalt</item>
    <item>org.videolan.vlc</item>
    <item>com.spotify.tv.android</item>
</string-array>

<!-- XGIMI answers ACTION_VIEW on an HDMI input with this action instead -->
<string name="input_action" translatable="false">com.xgimi.action.hdmiPlayer</string>

<integer name="columns">4</integer>
<bool name="reduced_motion">true</bool>
<integer name="sky_intensity">0</integer>
```

Why these:

- **`input_action`** — XGIMI does not implement the standard `ACTION_VIEW` on `TvInputManager` input
  URIs. Without this, the Inputs menu lists HDMI ports but nothing opens. `com.xgimi.action.hdmiPlayer`
  is the intent the stock shell uses; with it, the Inputs menu switches sources.
- **`reduced_motion`** — the Z6X GPU (MStar M7221) cannot keep the full animation set smooth at
  1080p. Reduced motion keeps the highlight spring but drops overshoot, entrance animations and long
  fades. This is the single biggest perceived-speed change.
- **`columns 4`** — four tiles per row matches the 240 dpi / 1080p layout and the four-slot dock.
  Five fits but the text starts to crowd on this panel.
- **`sky_intensity 0`** — the time-of-day gradient sits behind the wallpaper; with a photo wallpaper
  it only muddies it. Set `20–40` if you use the plain background instead.
- **Dock** — Apple TV, TizenTube, VLC, Spotify. Replace the packages with whatever you actually use
  (`adb shell pm list packages` to find them); missing apps are skipped, not shown as gaps.

`hidden_apps` in the upstream default lists MediaTek/MiTV packages that do not exist here, so it is
harmless. If you want to hide something on the Z6X, add its package (for example the stock launcher
after you are sure you will not need it).

## Install

```bash
adb install -r apk/cleanyourtv-xgimi.apk
adb shell pm grant com.gathin.tvhome android.permission.ACCESS_FINE_LOCATION
adb shell cmd package compile -m speed -f com.gathin.tvhome
adb shell am start -W -n com.gathin.tvhome/.MainActivity
```

The location permission is only used to read the Wi-Fi SSID for the network pill; the launcher never
touches the network itself.

Make it Home. Do this **after** the launcher has started once:

```bash
adb shell cmd package set-home-activity --user 0 com.gathin.tvhome/.MainActivity
adb shell cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME
```

The last command must print `com.gathin.tvhome/.MainActivity`. If it prints `android` you are looking
at Android's chooser — press Home on the remote and pick CleanYourTV → **Always**.

On Android 8 the chooser sometimes wins even after `set-home-activity`. Pressing Home and choosing
"Always" once fixes it permanently; the setting survives launcher updates because the package name
does not change.

### Optional: input button and screensaver

If the remote's input/source button does nothing in the launcher, enable the accessibility service:

```bash
adb shell settings put secure enabled_accessibility_services com.gathin.tvhome/.InputKeyService
adb shell settings put secure accessibility_enabled 1
```

The Z6X already switches inputs through the Inputs menu thanks to `input_action`; the service is only
for remotes whose source button is not mapped by the system.

For the screensaver, the XGIMI screensaver is **kept enabled** by this kit (it is not in
`config/debloat.txt`). If you prefer the launcher's own clock dream (`ClockDream.java`), select it
with:

```bash
adb shell settings put secure screensaver_components com.gathin.tvhome/.ClockDream
adb shell settings put secure screensaver_enabled 1
adb shell settings put secure screensaver_activate_on_sleep 1
```

It is also selectable in **Settings → Device Preferences → Screen saver**. If you switch to it and
want to free the XGIMI one, add `com.xgimi.screensaver` to your debloat list optionally.

## Theme changes without rebuilding

The launcher overlays a JSON file at start, so changing wallpaper, columns, dock or sky is a file
push — no reinstall, no loss of the Home preference.

```bash
# find the app's uid on this unit (10080 in our case)
adb shell dumpsys package com.gathin.tvhome | grep userId

adb push config/xgimi.json /sdcard/Android/data/com.gathin.tvhome/files/config.json
adb push wallpaper.jpg     /sdcard/Android/data/com.gathin.tvhome/files/wallpaper.jpg

# make them readable by the app
adb shell su -c 'chown 10080:1015 /sdcard/Android/data/com.gathin.tvhome/files/config.json'
adb shell su -c 'chown 10080:1015 /sdcard/Android/data/com.gathin.tvhome/files/wallpaper.jpg'

# reload
adb shell am force-stop com.gathin.tvhome
adb shell am start -a android.intent.action.MAIN -c android.intent.category.HOME
```

`config/xgimi.json` in this kit:

```json
{
  "wallpaper": true,
  "sky_intensity": 0,
  "columns": 4,
  "reduced_motion": true,
  "input_action": "com.xgimi.action.hdmiPlayer"
}
```

Every key is optional; unknown keys are ignored. See [05-theme-wallpaper.md](05-theme-wallpaper.md)
for the wallpaper pipeline and the full list of keys.

## Build from source

You need JDK 17+ and the Android SDK (Android Studio's bundled JDK works).

```powershell
cd launcher
$env:JAVA_HOME = "C:\Program Files\Android\Android Studio\jbr"
# local.properties is created by the build script if missing; otherwise:
#   sdk.dir=C\:\\Users\\you\\AppData\\Local\\Android\\Sdk
.\gradlew.bat assembleRelease
```

Output: `launcher/app/build/outputs/apk/release/app-release.apk`.

Upstream's `build-and-install.ps1` does build + install + set-home + optional key services in one go,
but it expects the repo's Python `tools/venv`. The plain `adb` commands above are enough for the Z6X.

## Uninstall / go back

```bash
# re-enable the stock launcher if you disabled it
adb shell pm enable --user 0 com.xgimi.home

# ask the device for the stock launcher's component, then set it as Home
adb shell cmd package set-home-activity --user 0 "$(adb shell cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME com.xgimi.home | tail -n 1 | tr -d '\r')"

adb uninstall com.gathin.tvhome
```

The stock launcher is still installed and enabled unless you disabled it yourself, so this restores
the original home screen. Theme files live in the app's external files directory and go away with it.

# 05 — Wallpaper and theme

The launcher draws `wallpaper.jpg` full-screen behind everything, centre-cropped, and reads its
settings from `config.json` on every start. Both live in the app's external files directory:

```text
/storage/emulated/0/Android/data/com.gathin.tvhome/files/config.json
/storage/emulated/0/Android/data/com.gathin.tvhome/files/wallpaper.jpg
```

Nothing is compiled in, so you can change the look from the PC without touching the APK or losing the
Home preference.

## Wallpaper rules of thumb

| | |
|---|---|
| Size | 1920×1080 (the panel is 1080p; larger images are downsampled, wasting RAM) |
| Format | JPEG, quality ~82 |
| File size | under ~300 KB. Ours is **260,609 bytes** |
| Brightness | dim it. The clock, hero title and dock band are white-on-photo; a bright image destroys contrast |
| Composition | keep the centre calm — the dock sits bottom-centre and the app name sits lower-left |

The processed Dune still in the screenshots was made from a 1920×1440 source: cover-crop to 16:9,
multiply brightness by 0.52, then a radial vignette (transparent centre → 65% black at the edges) and
linear gradients at the top (175 alpha) and bottom (190 alpha). That is exactly what
`scripts/make_wall.ps1` does. The photo itself is not shipped in this repo — use any image you have
the right to use; the repository contains no wallpaper file.

## Make one

```powershell
powershell -ExecutionPolicy Bypass -File scripts\make_wall.ps1 `
    -In  C:\path\to\your-photo.jpg `
    -Out wallpaper.jpg `
    -Brightness 0.52
```

`-Brightness` is a multiplier: `0.45` is moody, `0.52` is what we used, `0.65` is already bright for
a photo with a dark subject. Look at the result on the projector, not on the monitor — projectors
crush blacks and lift midtones differently.

If you prefer no photo at all, set `"wallpaper": false` and use the time-of-day sky instead:

```json
{ "wallpaper": false, "sky_intensity": 60, "background_color": "#000000" }
```

## Push it

```bash
FILES=/sdcard/Android/data/com.gathin.tvhome/files

adb push config/xgimi.json $FILES/config.json
adb push wallpaper.jpg     $FILES/wallpaper.jpg

# the launcher must own the files (uid 10080 on our unit; check yours)
adb shell dumpsys package com.gathin.tvhome | grep userId
adb shell su -c 'chown 10080:1015 /sdcard/Android/data/com.gathin.tvhome/files/config.json'
adb shell su -c 'chown 10080:1015 /sdcard/Android/data/com.gathin.tvhome/files/wallpaper.jpg'

adb shell am force-stop com.gathin.tvhome
adb shell am start -a android.intent.action.MAIN -c android.intent.category.HOME
```

Over root SSH the same push is one `scp` and one `chown`. **Verify the size after copying** — scp to
this device occasionally truncates a file (we once got a 32,768-byte wallpaper instead of 260,609):

```bash
adb shell su -c 'ls -l /sdcard/Android/data/com.gathin.tvhome/files/wallpaper.jpg'
```

## Verify on screen

```bash
adb shell screencap -p /sdcard/home.png
adb pull /sdcard/home.png
```

Do not use `adb exec-out screencap -p > file.png` in PowerShell: the redirection mangles the binary
and you get a corrupt PNG.

## Theme keys

`config/xgimi.json` is deliberately minimal:

```json
{
  "wallpaper": true,
  "sky_intensity": 0,
  "columns": 4,
  "reduced_motion": true,
  "input_action": "com.xgimi.action.hdmiPlayer"
}
```

The full overlay schema (from the upstream `themes/README.md`):

| Key | Type | Meaning |
|---|---|---|
| `dock_apps` | list of package names | dock row, in order; missing apps are skipped |
| `hidden_apps` | list of package names | never shown as tiles |
| `live_tv_package`, `live_tv_action` | string | Live TV app / action to start it |
| `source_panel_service`, `source_panel_action` | string | the TV's own source panel |
| `input_action` | string | action for HDMI rows (`com.xgimi.action.hdmiPlayer`) |
| `columns` | 1–8 | tiles per row |
| `rows_below_dock` | 0–3 | grid rows visible under the dock |
| `shamsi_date` | bool | Solar Hijri date above the Gregorian one |
| `module_cards` | bool | app-provided cards instead of plain tiles |
| `reduced_motion` | bool | calmer motion for weak GPUs |
| `vpn_app` | string | app the network pill opens |
| `animations` | bool | basic motion |
| `advanced_effects` | bool | lifted tiles, icon zoom, ambient colour |
| `show_home_settings_shortcut` | bool | keep the Default-home tile |
| `background_color` | `#RRGGBB` | colour behind everything |
| `sky_intensity` | 0–100 | time-of-day gradient |
| `wallpaper` | bool | show `wallpaper.jpg` |

A malformed file is ignored as a whole, so a bad edit cannot break Home — you just get the built-in
look back.

## Packaged themes

Upstream ships three complete themes in `launcher/../themes/` (aurora, dussehra, six-columns) and a
`tools/theme.sh` that pushes a theme folder and restarts Home. If you use the repo's Python tooling:

```bash
TV_HOST=<PROJECTOR_IP> tools/theme.sh themes/aurora
TV_HOST=<PROJECTOR_IP> tools/theme.sh --reset     # back to config.xml
```

Without the tooling, copy the theme's `config.json` and `wallpaper.jpg` into the files directory as
above; that is all `theme.sh` does.

## Undo

```bash
adb shell su -c 'rm -f /sdcard/Android/data/com.gathin.tvhome/files/config.json'
adb shell su -c 'rm -f /sdcard/Android/data/com.gathin.tvhome/files/wallpaper.jpg'
adb shell am force-stop com.gathin.tvhome
adb shell am start -a android.intent.action.MAIN -c android.intent.category.HOME
```

The launcher falls back to the values compiled into `config.xml`.

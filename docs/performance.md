# Performance after cleaning

Captured live from the XGIMI New Z6X on **20 December 2026** with CleanYourTV running over ADB.

## Results

| Metric | Value | Source |
|---|---|---|
| Total RAM | 1,680 MiB (1,720,532 kB) | `/proc/meminfo` — `MemTotal` |
| MemAvailable | **805 MiB** (824,112 kB) | `/proc/meminfo` — `MemAvailable` |
| MemFree | 323 MiB (330,980 kB) | `/proc/meminfo` — `MemFree` |
| Free RAM | **528 MiB** (540,508 kB) | `dumpsys meminfo` |
| Used RAM | 908 MiB (929,887 kB) | `dumpsys meminfo` |
| Disabled packages | **35** (33 core debloat + `com.google.android.katniss` + old Projectivy launcher) | `pm list packages -d` |
| Home | `com.gathin.tvhome` / CleanYourTV | `dumpsys window` |
| Display | 1920×1080 @ 240 dpi | `wm size`, `wm density` |
| Android / firmware | 8.0.0 / v12.7.115 | `getprop` |

![Performance after cleaning](../screenshots/performance-after-cleaning.png)

Earlier boot tests from the same unit:

- Before cleaning: **~224 MB free** with the stock XGIMI home resident (~229 MB).
- After disabling the 34 packages and switching to CleanYourTV: **~325 MB free** on the boot test,
  free RAM `224 → 325 MB`, and boot lands directly on CleanYourTV.

Memory use varies with what has run since boot, cached pages, and whether Kodi/TiviMate are in the
background. Compare like-for-like with the commands below and let the device settle for a minute
after boot.

## Commands used

```bash
adb shell 'cat /proc/meminfo | grep -E "MemTotal|MemFree|MemAvailable"'
adb shell 'dumpsys meminfo | grep -E "Total RAM|Free RAM|Used RAM|Lost RAM"'
adb shell 'pm list packages -d | wc -l'
adb shell 'pm list packages -d'
adb shell 'dumpsys window | grep -E "mCurrentFocus|mFocusedApp"'
adb shell 'wm size; wm density'
adb shell 'getprop ro.build.version.release; getprop ro.build.display.id'
```

## What helped

1. **Disabled 33 core XGIMI packages** (ads, telemetry, Chinese content/stores, factory tools,
   stock launcher after CleanYourTV was verified).
2. **CleanYourTV launcher** with `reduced_motion: true` and 4 columns instead of the stock shell.
3. **Animation scales at 0.5** (`window_animation_scale`, `transition_animation_scale`,
   `animator_duration_scale`) — optional, set in developer settings or via `adb shell settings put global`.
4. **Don't leave Kodi and TiviMate both running** — 1.68 GB RAM with no swap is fine for one app at
   a time.

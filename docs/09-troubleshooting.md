# 09 — Troubleshooting

Every entry here is something that actually happened on this unit.

## ADB

**`adb devices` says `offline` or `unauthorized`.**
The projector slept, or the wireless link dropped. Keep it awake, then:

```bash
adb kill-server
adb connect <PROJECTOR_IP>:5555
adb devices
```

Accept the debugging prompt on screen if it reappears. If it never appears, toggle USB debugging off
and on in developer options.

**`adb root` says "adbd cannot run as root in production builds".**
Expected. adbd is compiled without `ALLOW_ADBD_ROOT` even after `ro.debuggable=1`. Use
`adb shell su` or root SSH on port 22 from [02-root.md](02-root.md).

**Commands work over ADB but fail over SSH.**
`pm`, `dumpsys`, `logcat` and `settings` need the Android environment that the vendor sshd does not
set up. Run them through `adb shell`. Writes to `/sdcard` are the opposite: they work over root SSH
and fail from `adb shell su -c` (see FUSE below).

## Files and screenshots

**A pulled PNG is corrupt.**
`adb exec-out screencap -p > file.png` mangles binary data in PowerShell. Use:

```bash
adb shell screencap -p /sdcard/shot.png
adb pull /sdcard/shot.png
```

**`scp` copies a file but it is truncated.**
Happened with the wallpaper: 260,609 bytes arrived as 32,768. Always compare sizes after a push:

```bash
adb shell su -c 'ls -l /sdcard/.../wallpaper.jpg'
```

and re-push if they differ. For small files, `adb push` + `mv` is more reliable than `scp` direct to
the destination.

**`cp` to `/sdcard` fails with "Permission denied" even as root.**
`/storage/emulated/0` is a FUSE view; the `su` process from `adb shell` is not in the right mount
namespace. Use root SSH, or write to `/data/local/tmp` and `adb push` from there.

**`chown` on `/sdcard` says "Operation not permitted".**
Same FUSE restriction. Do it over root SSH, or accept `shell` ownership and test whether the app can
still read the file.

## Launcher

**Home still shows the stock launcher.**
The launcher must start once before it can be set as Home, and Android 8 may still show the chooser:

```bash
adb shell am start -W -n com.gathin.tvhome/.MainActivity
adb shell cmd package set-home-activity --user 0 com.gathin.tvhome/.MainActivity
adb shell cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME
```

If the last line prints `android`, press Home on the remote and choose CleanYourTV → **Always**.

**Theme or wallpaper not applied.**
The files must be owned by the launcher's uid, and the launcher must be restarted:

```bash
adb shell dumpsys package com.gathin.tvhome | grep userId
adb shell su -c 'chown 10080:1015 /sdcard/Android/data/com.gathin.tvhome/files/*'
adb shell am force-stop com.gathin.tvhome
adb shell am start -a android.intent.action.MAIN -c android.intent.category.HOME
```

A malformed `config.json` is ignored silently — validate it (a trailing comma is enough to do it).

**HDMI rows in the Inputs menu do nothing.**
`input_action` must be `com.xgimi.action.hdmiPlayer`. It is set in this kit's `config.xml` and in
`config/xgimi.json`; if you replaced the theme with a generic one, put it back.

**The launcher stutters.**
Confirm `reduced_motion: true`, four columns, and that animation scales are 0.5:

```bash
adb shell settings put global window_animation_scale 0.5
adb shell settings put global transition_animation_scale 0.5
adb shell settings put global animator_duration_scale 0.5
```

## Kodi

**Nothing happens when I start Kodi with `am start`.**
Use `monkey`:

```bash
adb shell "monkey -p org.xbmc.kodi -c android.intent.category.LAUNCHER 1"
```

**JSON-RPC connection refused.**
The web server takes 30–60 s to come up after launch. Check that *Allow remote control via HTTP* is
on, and that the port is 8080.

**An add-on is enabled but does not appear / does nothing.**
Ownership. Files pushed by adb belong to `shell`; Kodi runs as uid 10081 and silently skips add-ons it
cannot read:

```bash
adb shell su -c 'chown -R 10081:1015 /storage/emulated/0/Android/data/org.xbmc.kodi/files/.kodi/addons'
adb shell am force-stop org.xbmc.kodi
```

**YouTube shows a dialog with `key.requirement`.**
That is the missing `inputstream.adaptive` binary add-on, which cannot load on this firmware. Use
TizenTube. Do not spend time reinstalling the add-on.

**Pluto TV closes immediately.**
It is flagged deprecated in the official repo. Remove it.

## Live TV

**Port 8088 closed after boot.**
Check the script and the rc hook:

```bash
adb shell su -c 'ls -l /data/local/tmp/start_httpd.sh'      # -rwxr-xr-x root root
adb shell su -c '/sbin/busybox netstat -ltn | grep 8088'
adb shell su -c 'sh /data/local/tmp/start_httpd.sh'          # run by hand
```

If running by hand works but boot does not, `/sdcard` was not ready within 30 s: raise the loop count
in the script, or use `/data/local/tmp/iptv` as the document root instead of `/sdcard/iptv`.

**Playlist loads but channels are dead.**
Geo-blocking or a dead stream. Test the URL with `curl` from the projector's own network; if it
returns 403 there, the channel is not available in your region.

## Power and recovery

**The projector turned off after `adb reboot`.**
By design. Press the power button. It also sleeps off the network when idle; do not treat it as an
always-on server.

**It will not boot past the logo (bootloop).**
You edited `/vendor` or `/system` incorrectly, or flashed a bad boot image. Recovery path:

1. Extract `release/xgimi-new-z6x-stock-undo-v12.7.115.zip` to the root of a FAT32 USB stick
   (`XGIMI_IRONMAN_XH25L.bin`, stock boot image). Do not use "Upgrade mboot".
2. Power the projector off, insert the stick in the USB 2.0 port, power on and run
   **Settings → System → USB flash disk upgrade** (U盘升级) — or use the power-button force-refresh
   method from [02-root.md](02-root.md) if the menu is unreachable. This restores the stock boot
   partition; userdata, `system`, `vendor` and `mboot` are untouched by this kit's bin.
3. If the system/vendor edits are still causing problems, follow XGIMI's stock recovery instructions
   or flash the full v12.7.115 firmware (`XGIMI_IRONMAN_XH25L.bin`, 2.65 GB from XGIMI support).
4. Re-run [01-preflight.md](01-preflight.md) and restore your backup.

**Factory reset.**
It removes the launcher, the debloat and Kodi, but not the `/vendor` hook (that is a system partition
edit). After a reset, re-run 03–07. `apks.tar` from your backup is what makes this quick.

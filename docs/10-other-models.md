# 10 — If your XGIMI is not an XH25L on v12.7.115

> **Do not flash the release zips on any other model or firmware build.** They write the `boot`
> partition of a **New Z6X, model code XH25L, firmware v12.7.115** only. On a different model or
> build a mismatched boot image can leave the projector stuck at the logo. Recovery then needs that
> model's own stock firmware and recovery/USB-upgrade path.

XGIMI projectors are **not all the same inside**. The brand, remote feel, and launcher look are
shared; the firmware, boot image, partition layout, and preinstalled package list are not. XGIMI has
shipped models on different SoC families and Android versions, and even the Z6X name covers at least
two hardware codes (the older **XH20L** and the **XH25L** this kit was tested on). "It's an XGIMI"
is not enough to pick a boot image.

Use this page to work out what does carry over to your unit and what would be guesswork.

---

## What carries over, and what does not

| Part of this kit | On another XGIMI model |
|---|---|
| **CleanYourTV launcher** (`apk/cleanyourtv-xgimi.apk`, `launcher/`) | **Usually portable.** It is a normal Android TV launcher (minSdk 26, Android 8.0+). Install it, set it as Home, and keep the stock launcher until the new one survives a reboot. The XGIMI HDMI intent (`com.xgimi.action.hdmiPlayer`) is XGIMI-specific; if the Inputs menu does not switch sources on your model, check which action your stock shell uses. |
| **Debloat method** (`pm disable-user --user 0`, reversible) | **Portable.** The **package list is not.** `config/debloat.txt` is the 33 packages verified on v12.7.115 only; package names and which ones are safe differ by build. Audit your own list first. |
| **Backup, wallpaper, Kodi, TiviMate docs** | Mostly portable. Backup is root-only as written; the launcher, wallpaper pipeline, Kodi add-ons and local playlist server do not depend on the model. |
| **Root pattern** (vendor `sshd` started by a property, `/vendor` init hook, `su`) | **Only if your unit ships the same vendor `sshd` and a property/service that starts it.** Check first (Step 3). If the names differ, adapt only what you can verify. |
| **Release boot zips** (`release/*.zip`) and `scripts/boot-patch/` | **Not portable.** Slot size, header offsets, ramdisk, USB upgrade header, model string and hashes are specific to v12.7.115 / XH25L. Never flash them on anything else. |
| **`docs/02-root.md` commands** | The **method** carries; the **files and names** do not. Do not paste the XH25L boot bin anywhere else. |

---

## Step 1 — Write down what you actually have

On the projector: **Settings → About / System information**, and the label on the underside.

Record the marketing name, the **model code** on the label, the **firmware/build version**, and the
Android version. If you already have some kind of shell (Step 2), capture the machine-readable
version too:

```bash
adb shell getprop ro.product.model
adb shell getprop ro.product.device
adb shell getprop ro.product.board
adb shell getprop ro.board.platform
adb shell getprop ro.build.display.id
adb shell getprop ro.build.version.release
adb shell getprop ro.build.fingerprint
adb shell getprop ro.boot.verifiedbootstate
adb shell getprop ro.boot.flash.locked
```

If the model is not New Z6X **XH25L** or the firmware is not **v12.7.115**, the release zips are
closed to you. Everything below is the safe way forward.

## Step 2 — Try the no-root path first

Most of the "clean home" result does not need root.

1. **See whether your firmware exposes ADB.** Check Developer options for USB debugging / network
   debugging, then from your PC:

   ```bash
   adb connect <PROJECTOR_IP>:5555
   adb devices
   adb shell id          # uid=2000(shell) means you have ADB; accept any on-screen prompt
   ```

   Some builds show the prompt only over USB; some do not expose network ADB at all.

2. **If ADB works, stay unprivileged and reversible:**
   - Save a baseline first — `pm list packages -f`, `-e`, `-d`, `dumpsys package`, settings, `wm size`,
     `wm density` (the commands in [01-preflight.md](01-preflight.md) section 4).
   - Install the launcher and make it Home, following [04-launcher.md](04-launcher.md). Keep the
     stock launcher enabled until CleanYourTV has survived a reboot.
   - Audit packages on **your** unit:

     ```bash
     adb shell pm list packages | grep -i xgimi
     adb shell pm list packages -d
     ```

     Disable **one package at a time**, reboot, and check Home, remote, Wi-Fi and HDMI input. Undo
     with `pm enable --user 0 <package>`. `scripts/debloat.sh` works on any list file you pass it,
     but `config/debloat.txt` is not a validated list for your model.
   - Never disable the setup wizard, `systemui`, `settings`, Wi-Fi/Bluetooth, the remote/TV-input
     services, or the cast stack unless you have a tested way back. Never use `pm uninstall` on a
     preinstalled app.

3. **If ADB cannot be enabled on your firmware:** leave system-level changes alone. You may still be
   able to install the launcher from a file manager and disable some stock apps in Settings, but this
   kit has no verified root path for you without ADB.

## Step 3 — Check whether your unit has XGIMI's vendor `sshd` (root path)

This only applies once you have an ADB shell (`uid=2000(shell)`). What made root possible on the
XH25L was **XGIMI's own SSH daemon**, which starts as root when a vendor property is set. Inspect
your unit instead of assuming the names:

```bash
adb shell 'getprop | grep -iE "xgimi|remoteDebug|adb" | head -30'
adb shell 'ls -l /system/bin/sshd /system/xbin/sshd /system/etc/ssh/sshd_config 2>&1'
adb shell 'grep -R "remoteDebug\|xgimi_ssh\|sshd" /vendor/etc/init /system/etc/init 2>/dev/null | head -20'
adb shell 'ls -ld /data/ssh 2>&1'
```

- **If you find a vendor `sshd` and the property that starts it:** the approach in
  [02-root.md](02-root.md) Step 2 may work with the names actually present on your unit. Generate
  your own RSA key, set the property, start the service, and put your public key where the daemon
  reads `authorized_keys`. If `ssh -i <key> root@<PROJECTOR_IP> id` prints `uid=0(root)`, you have
  root.
- **If your unit has no vendor `sshd`, or its service cannot be started from the shell:** this kit
  has no verified root path for it. Do not guess a property or paste XH25L names.
- **Persistence** (`/vendor/etc/init/zz_root.rc`) is a second step that only makes sense after root
  is confirmed. Make a backup of the original file before touching `/vendor`, and test a real power
  cycle. On the XH25L an `on early-init` hook worked while custom `service` blocks did not; that
  quirk may differ on another build.

## Step 4 — Building a root boot image for your own model (advanced)

Only consider this if **all** of these are true:

- you have the exact official full firmware for your model and build, plus that model's stock
  recovery/USB-upgrade path and its stock boot image;
- the bootloader allows an unsigned boot image (on the XH25L: `ro.boot.verifiedbootstate=orange`,
  `ro.boot.flash.locked=0`); if your bootloader is locked or verifies boot, stop;
- you can unpack and repack your firmware's boot image with tools for **that** SoC.

[`scripts/boot-patch/README.md`](../scripts/boot-patch/README.md) and `build_boot_v6.py` document the
method and are useful as a reference. They are **not a universal patcher**:

- `SLOT = 0x119a800` is this model's boot slot size;
- the header offsets (page size at offset 36, header SHA-1 at 580) match this MStar boot image;
- the script expects a gzip'd cpio ramdisk containing `init.rc` and a usable `/sbin/busybox`;
- the USB upgrade wrapper names our model's file (`XGIMI_IRONMAN_XH25L.bin`), addresses and boot
  partition, and is written by the vendor's own `pack.py` configuration.

Your model may have different partition offsets, a different boot image format (AOSP header
versions, vendor headers, Amlogic signing, and so on), and a different USB-upgrade syntax. A guessed
header or wrong offset is a brick. Do not "just change the model name" in our file. And remember: a
boot patch that only opens ADB still leaves you at `uid=2000(shell)` — it does not by itself create
root. The root step still depends on something like Step 3.

If you are not confident doing all of that, the honest answer is: **use the no-root parts** (launcher
and careful, reversible debloat), or add a certified HDMI stick for DRM services, and leave the boot
partition alone.

## Step 5 — Ask for help or contribute model support

Open an issue at <https://github.com/hakatu/xgimi-new-z6x-toolkit/issues>. For an "add support for
model X" request, include only what you can get (never post serial numbers, keys, or full vendor
firmware):

- marketing name, **model code from the label**, firmware version, exact firmware filename/URL from
  XGIMI support, and its SHA-256 if you can download it;
- the `getprop` lines from Step 1;
- `pm list packages -f` and `pm list packages -d` if you have ADB;
- the Step 3 output (does the vendor `sshd` exist? which property?);
- a photo or screenshot of the Settings/About screen;
- what you already tried and what happened.

Only tested guides are accepted: state the exact model code, build, and firmware hash. A guide that
says "should work on all XGIMI" will not be merged.

## Step 6 — If anything goes wrong

- Keep the **stock firmware for your exact model and build** on your PC before you start.
- Use only the official USB upgrade / recovery path for your model. **Never use "Upgrade mboot"** —
  that writes the bootloader.
- A bootloop after flashing a boot image is recovered with the model's stock boot image or full stock
  firmware, not with another model's file.
- Do not erase partitions or relock the bootloader while troubleshooting.

## Summary

- **Same brand, different hardware and firmware.** Only New Z6X XH25L on v12.7.115 should touch
  `release/*.zip`.
- **CleanYourTV and careful, reversible debloating** are the portable part of this kit.
- **Vendor `sshd` root** may transfer only if your unit has the same daemon and property; check with
  the commands above.
- **The boot patch is device-specific.** Rebuild it from your own firmware or skip root.

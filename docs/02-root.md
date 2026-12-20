# 02 — Root: USB boot patch → ADB → persistent root SSH + `su`

> **This is the riskiest step.** It writes the `boot` partition through the projector's USB upgrade
> path. Read the whole page first and keep the stock undo zip (or full v12.7.115 firmware) within
> reach. No opening the projector, no UART, no soldering is required.

## How it works

1. **Stock v12.7.115 has no network ADB and no `su`.** Port 5555 is closed and `/sbin` is not
   readable by the `shell` user.
2. The **root release** is a boot-partition-only USB upgrade image built from the official v12.7.115
   `boot.img`. The kernel is untouched; the ramdisk `init.rc` adds `adbd` on TCP 5555, sets
   `persist.sys.usb.config adb`, and opens `/sbin` permissions. After flashing it, ADB connects as
   `uid=2000(shell)` with SELinux **Permissive**.
3. The stock firmware already ships XGIMI's own SSH daemon, launched as **root** by the vendor init
   script when the property **`xgimi.remoteDebug.on=true`**. From ADB shell we set that property,
   add our own public key to `/data/ssh/authorized_keys` (that directory is `0777` on this firmware),
   and SSH in as `uid=0(root)`.
4. To make root survive reboots, install `/vendor/etc/init/zz_root.rc` containing
   `on early-init → setprop xgimi.remoteDebug.on true`. Init runs that on every boot; the vendor
   script starts `sshd` before something later resets the property to `false` (the daemon stays up).
5. Optionally install busybox as `/system/xbin/su` (setuid root) for quick root commands from
   `adb shell`.

`adb root` never works on this user build. Root = SSH (port 22) or `adb shell su -c …`.

---

## Step 1 — Flash the root release via USB

1. Extract `release/xgimi-new-z6x-root-v12.7.115.zip` to the **root** of a FAT32 USB stick. You should
   have `XGIMI_IRONMAN_XH25L.bin` at the stick's root and nothing else with a similar name.
2. **Safely eject** the stick in Windows/macOS (FAT32 write caching can leave the old file on disk).
3. Power the projector off. Insert the stick into its **USB 2.0** port.
4. Power on and go to **Settings → System → USB flash disk upgrade** (U盘升级).
   - **Do not use "Upgrade mboot"** — that writes the bootloader, which this image does not contain.
   - If the menu entry is missing, use XGIMI's force-refresh method: power off, insert stick, hold
     the physical power button for 3–5 seconds until the fan spins up loud, then release.
5. Let it finish and reboot on its own. The screen may go dark with the LED on for a while — **do
   not cut power** during the flash.
6. If it simply boots normally or returns instantly with no progress:
   - Confirm the file is named exactly `XGIMI_IRONMAN_XH25L.bin` at the USB root.
   - Confirm the model is XH25L and build is v12.7.115 (see [01-preflight.md](01-preflight.md)).
   - Eject safely, reinsert, and try the Settings menu path again. Don't flash random other files.

### Verify ADB

Find the projector's IP in **Settings → Network**, then:

```bash
adb connect <PROJECTOR_IP>:5555
adb devices                             # <IP>:5555   device
adb shell id                            # uid=2000(shell) ... context=u:r:shell:s0
adb shell getenforce                    # Permissive
adb shell getprop service.adb.tcp.port  # 5555
```

If `adb devices` is empty/offline, see [09-troubleshooting.md](09-troubleshooting.md).

---

## Step 2 — Start the vendor `sshd` as root and authorise your key

The vendor `sshd` only offers `ssh-rsa`, so generate an **RSA** key (not ed25519):

```bash
ssh-keygen -t rsa -b 2048 -f xgimi_root_key -N ""
adb shell 'setprop xgimi.remoteDebug.on true; setprop ctl.start xgimi_ssh'
adb push xgimi_root_key.pub /data/local/tmp/id.pub
adb shell 'cat /data/local/tmp/id.pub > /data/ssh/authorized_keys; chmod 644 /data/ssh/authorized_keys'
```

Check that port 22 is open and connect as root:

```bash
ssh -i xgimi_root_key \
    -o HostKeyAlgorithms=+ssh-rsa \
    -o PubkeyAcceptedAlgorithms=+ssh-rsa \
    root@<PROJECTOR_IP> 'id'
```

Expected:

```text
uid=0(root) gid=0(root) groups=0(root), context=u:r:xgimi_ssh:s0
```

Notes:

- `xgimi.remoteDebug.on` is non-persistent and something later resets it to `false`; `sshd` stays
  running once started. Step 3 makes this happen at every boot.
- The `/data/ssh` directory is world-writable (`0777`) on this firmware, which is what lets the
  unprivileged `shell` user write `authorized_keys`. Use this only on a trusted LAN, keep
  `xgimi_root_key` private, and remove `/data/ssh/authorized_keys` if you no longer want passwordless
  root SSH.
- `pm`, `dumpsys`, `logcat` and `settings` misbehave in this vendor SSH environment — run those via
  `adb shell`. For file operations on `/vendor`, `/system` or `/sdcard`, root SSH is the reliable path.
  `adb shell su -c` gives `uid=0` but with SELinux context `u:r:shell:s0`; use root SSH for
  privileged file work.

---

## Step 3 — Install the persistent root hook

`scripts/zz_root.rc` sets the vendor SSH property in `early-init` on every boot. It can also start
the optional playlist server after boot (see [07-live-tv.md](07-live-tv.md)).

```bash
adb push scripts/zz_root.rc /data/local/tmp/zz_root.rc
ssh -i xgimi_root_key -o HostKeyAlgorithms=+ssh-rsa -o PubkeyAcceptedAlgorithms=+ssh-rsa \
    root@<PROJECTOR_IP> '
      mount -o rw,remount /vendor &&
      cp /data/local/tmp/zz_root.rc /vendor/etc/init/zz_root.rc &&
      chown 0:0 /vendor/etc/init/zz_root.rc &&
      chmod 644 /vendor/etc/init/zz_root.rc &&
      sync &&
      mount -o ro,remount /vendor &&
      ls -l /vendor/etc/init/zz_root.rc'
```

Why only `on early-init`? Custom `service …` blocks in `/vendor/etc/init/*.rc` did not register on
this build (a vendor init quirk), while `on early-init` and other `on` sections run fine. XGIMI's own
`xgimi_ssh` service is what actually starts `sshd`; our hook just fires the property it watches.

---

## Step 4 — Install `su` (optional but convenient)

As root over SSH, copy the device's own busybox to `/system/xbin/su`, set the setuid bit, and add an
empty-password root entry:

```bash
ssh -i xgimi_root_key -o HostKeyAlgorithms=+ssh-rsa -o PubkeyAcceptedAlgorithms=+ssh-rsa \
    root@<PROJECTOR_IP> '
      mount -o rw,remount /system || exit 1
      mkdir -p /system/xbin
      chmod 755 /system/xbin
      cp -f /sbin/busybox /system/xbin/su
      chown 0:0 /system/xbin/su
      chmod 4755 /system/xbin/su
      ln -sf /system/xbin/su /system/bin/su
      printf "root::0:0:root:/data:/system/bin/sh\n" > /system/etc/passwd
      chmod 644 /system/etc/passwd
      sync
      mount -o ro,remount /system
      ls -l /system/xbin/su /system/bin/su /system/etc/passwd'
```

Then test from the unprivileged ADB shell:

```bash
adb shell id              # uid=2000(shell)
adb shell su -c id        # uid=0(root) ... context=u:r:shell:s0
```

The `chmod 755 /system/xbin` step matters: root's umask creates the directory as `0700`, which blocks
the shell user from executing `su`.

> **Security caveat:** with an empty password, any app on the projector can take root silently.
> A prompt-based root would require Magisk or a different boot patch; this kit trades that for
> simplicity. Remove `/system/xbin/su`, `/system/bin/su` and restore `/system/etc/passwd` (or flash
> the stock undo zip) if you want it gone.

---

## Step 5 — Optional: mark the build debuggable

Not required for root SSH. On our unit we also edited `/system/etc/prop.default` as root:

```text
ro.secure=0
ro.adb.secure=0
ro.debuggable=1
persist.sys.usb.config=adb
```

A backup was kept at `/data/local/tmp/prop.default.bak`. `adb root` still refuses on this user build;
these props mainly stop "unauthorized" annoyances. Skip this if you don't need it.

---

## Step 6 — Reboot and verify persistence

```bash
adb reboot
```

The projector **powers off instead of rebooting**, and does not auto power-on. Press the power
button, wait for it to rejoin Wi-Fi (~1–2 minutes), then:

```bash
adb connect <PROJECTOR_IP>:5555
adb shell su -c id                       # uid=0(root)
ssh -i xgimi_root_key -o HostKeyAlgorithms=+ssh-rsa -o PubkeyAcceptedAlgorithms=+ssh-rsa \
    root@<PROJECTOR_IP> 'id'             # uid=0(root)
```

If root SSH is refused or port 22 is closed after reboot:

- Re-apply the live property to check the key works: `adb shell 'setprop xgimi.remoteDebug.on true; setprop ctl.start xgimi_ssh'`.
- Confirm `/vendor/etc/init/zz_root.rc` exists with mode `644`, owner `root:root`, and contains
  the `on early-init` / `setprop xgimi.remoteDebug.on true` lines.
- Confirm `adb shell getenforce` says `Permissive`.

---

## Undo

Remove the persistence hook and SSH key, then reboot (press power):

```bash
ssh -i xgimi_root_key -o HostKeyAlgorithms=+ssh-rsa -o PubkeyAcceptedAlgorithms=+ssh-rsa \
    root@<PROJECTOR_IP> '
      mount -o rw,remount /vendor &&
      rm -f /vendor/etc/init/zz_root.rc &&
      sync && mount -o ro,remount /vendor &&
      rm -f /data/ssh/authorized_keys'
adb reboot
```

To remove `su` as well, delete `/system/xbin/su` and `/system/bin/su` and restore the original
`/system/etc/passwd` (or flash the stock undo zip below). `adb shell su` will stop working while root
SSH is gone too.

**Worst case (won't boot / black screen):** recover with the **stock undo zip**
(`release/xgimi-new-z6x-stock-undo-v12.7.115.zip`) via the same USB upgrade path — extract its
`XGIMI_IRONMAN_XH25L.bin` to a FAT32 USB root, boot, **Settings → System → USB flash disk upgrade**.
The bootloader (`mboot`) and userdata are untouched by this kit's bin.

---

## Fallback / rebuilding the boot patch yourself

If your build differs or you want to understand the release image, read
[scripts/boot-patch/README.md](../scripts/boot-patch/README.md). It documents how the v12.7.115 boot
image was patched and repacked, with the exact hashes. Do not flash a boot image built from another
firmware version — kernels and ramdisks differ between builds.

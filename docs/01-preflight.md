# 01 — Preflight: identify, verify, back up

Do this **before** flashing anything. The first two sections need no ADB — the stock projector does
not expose ADB over the network.

## 1. Identify the unit (required)

On the projector: **Settings → About / System information**, and the label on the underside.

| Property | Required value |
|---|---|
| Marketing name | XGIMI **New Z6X** |
| Model / board code | **XH25L** (firmware file `XGIMI_IRONMAN_XH25L.bin`, internal name `IRONMAN`) |
| Firmware | **v12.7.115** |
| Android | **8.0.0** (API 26) |
| SoC | MStar 6A848 / `MSD848` |
| Display | 1920×1080 @ 240 dpi |
| RAM | 1680 MB (no swap) |

**Stop if** the model code is **XH20L** (the older Z6X — not cross-flashable), the build is not
v12.7.115, or you cannot confirm the model code. Do not flash anything from `release/` on a different
model or build; [10-other-models.md](10-other-models.md) lists the portable parts (launcher,
careful debloat) and how to check another unit for a root path.

## 2. Files and hashes

| File | Size | SHA-256 |
|---|---|---|
| `release/xgimi-new-z6x-root-v12.7.115.zip` → `XGIMI_IRONMAN_XH25L.bin` (patched boot) | 18,477,088 B | `F067EB0D4E3F57D7528B66869A59F0B30C08F119250966E8A8C58B410383C78E` |
| `release/xgimi-new-z6x-stock-undo-v12.7.115.zip` → `XGIMI_IRONMAN_XH25L.bin` (stock boot) | 18,477,088 B | `AAC89509DCD1E30703DD9F2DABA44037A1CCA17E033EF2FA2A2FA44FB52D5FA1` |
| Full v12.7.115 firmware `XGIMI_IRONMAN_XH25L.bin` (official XGIMI download, 2.65 GB) | 2,651,402,272 B | `47C00346B7FDDF23AAC73EB823D02F703D4C6CD8298C918671F6D5C5A2CDD253` |

Verify after extracting the zip:

```powershell
Get-FileHash .\XGIMI_IRONMAN_XH25L.bin -Algorithm SHA256      # Windows
```

```bash
sha256sum XGIMI_IRONMAN_XH25L.bin                              # macOS / Linux
```

The small `XGIMI_IRONMAN_XH25L.bin` is **not** a full system image. Its header is a boot-partition
only flashing script:

```text
# Device : ironman
# File Partition: boot
filepartload 0x20200000 XGIMI_IRONMAN_XH25L.bin 0x4000 0x119A800
mmc erase.p boot
mmc write.p 0x20200000 boot 0x119A800 1
```

It writes the `boot` partition and nothing else — no repartition, no userdata wipe, no `mboot`
touch. The patched release changes the ramdisk `init.rc` to start `adbd` on TCP 5555 and make
`/sbin/busybox` usable; the kernel is byte-identical to stock. See
[02-root.md](02-root.md) and [scripts/boot-patch/README.md](../scripts/boot-patch/README.md).

Keep the **stock undo zip** on your PC or a second USB stick. Never put both files together at the
USB root — both are named `XGIMI_IRONMAN_XH25L.bin`.

## 3. After flashing the root release — connect ADB

The patched boot image enables unauthenticated ADB on port 5555 at every boot.

```bash
adb connect <PROJECTOR_IP>:5555      # replace with the projector's IP
adb devices                           # must say "device"
adb shell id                          # uid=2000(shell)
adb shell getprop ro.build.display.id # OPR5.170623.014 dev-keys (or check build version)
adb shell getprop ro.build.version.release  # 8.0.0
adb shell getprop service.adb.tcp.port      # 5555
adb shell getenforce                  # Permissive
```

Practical notes:

- Wireless ADB is flaky. If `adb devices` says `offline`, run `adb kill-server`, wait five seconds,
  `adb connect <PROJECTOR_IP>:5555` again.
- The projector sleeps aggressively and drops off Wi-Fi when idle. Keep it awake while working.
- Find the IP in **Settings → Network** on the projector, or from your router's client list.

## 4. Back up

After step 3 (and ideally after root is set up in [02-root.md](02-root.md) so `su` works), save the
baseline on the PC:

```bash
mkdir -p backup
adb shell getprop                          > backup/props.txt
adb shell pm list packages -f              > backup/packages_paths.txt
adb shell pm list packages -e              > backup/enabled.txt
adb shell pm list packages -d              > backup/disabled.txt
adb shell dumpsys package                  > backup/packages_dump.txt
adb shell settings list global             > backup/settings_global.txt
adb shell settings list secure             > backup/settings_secure.txt
adb shell settings list system             > backup/settings_system.txt
adb shell wm size                          > backup/display.txt
adb shell wm density                      >> backup/display.txt
```

`packages_dump.txt` is several MB and records versions, install paths and enabled state for every
package.

### Back up the APKs and package database

After root is installed:

```bash
bash scripts/backup_apks.sh backup
```

That script tars every installed APK on the device into `backup/apks.tar`, pulls
`packages.xml`, `packages-backup.xml`, `packages.list` and `runtime-permissions.xml` from
`/data/system/`, and saves the settings dumps. Check its output lists a sensible tar entry count and
non-zero files.

## Checklist

- [ ] Model code confirmed **XH25L** and build **v12.7.115** / Android **8.0.0**
- [ ] Root release extracted to the USB root; SHA-256 matches
- [ ] Stock undo zip stored on the PC (or a separate stick); SHA-256 matches
- [ ] USB stick safely ejected before unplugging
- [ ] After flashing: `adb devices` shows `device` and `adb shell id` shows `uid=2000(shell)`
- [ ] Backup saved to PC; `apks.tar` and `packages.xml` present

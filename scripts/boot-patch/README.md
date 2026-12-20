# boot-patch — getting a root shell when `su` does not exist

> **Danger.** This writes the `boot` partition. A bad image leaves the projector stuck at the logo.
> Recover with the stock boot bin and the USB upgrade path described in
> [../../docs/02-root.md](../../docs/02-root.md). Do not start unless you have that stock bin.

## What this does

`build_boot_v6.py` patches the Android boot image's ramdisk:

1. parse the Android boot header (kernel size, ramdisk size, page size);
2. decompress the gzip'd cpio ramdisk;
3. append a root block to `init.rc`:

```text
# --- root patch v6 ---
service xroot /sbin/busybox nc -ll -p 4242 -e /sbin/busybox sh
    class core
    user root
    group root shell
    oneshot

service xroot2 /sbin/busybox telnetd -p 4243 -l /sbin/busybox
    class core
    user root
    group root shell

on early-init
    setprop xgimi.probe6 early
    setprop service.adb.tcp.port 5555
    setprop service.adb.root 1
    chmod 0755 /sbin
    chmod 0755 /sbin/busybox
    start xroot
    start xroot2

on boot
    setprop xgimi.probe6 boot
    setprop persist.service.adb.enable 1
    setprop persist.sys.usb.config adb
    start adbd
    start xroot
    start xroot2
```

4. rebuild the cpio, gzip it, write the new sizes into the header, recompute the header's SHA-1
   (`offset 580`, 8 bytes), and pad the result to the boot slot size `0x119A800`.

The resulting image is 18,477,088 bytes, the same size as the stock boot USB bin. Our patched build
hashes to `F067EB0D4E3F57D7528B66869A59F0B30C08F119250966E8A8C58B410383C78E`; the stock one is
`AAC89509DCD1E30703DD9F2DABA44037A1CCA17E033EF2FA2A2FA44FB52D5FA1`.

## Requirements

- the **v12.7.115** firmware package (2,651,402,272 B, SHA-256
  `47C00346B7FDDF23AAC73EB823D02F703D4C6CD8298C918671F6D5C5A2CDD253`);
- Python 3;
- [`mstar-bin-tool`](https://github.com/linux-jin/mstar-bin-tool) — `unpack.py`, `pack.py`,
  `aescrypt2` — for unpacking the vendor package and repacking the boot image;
- a boot partition that is not enforcing verified boot. This unit reports
  `ro.boot.verifiedbootstate=orange` and `ro.boot.flash.locked=0`, so an unsigned boot image boots.

## Pipeline we used

```bash
# 1. unpack the firmware package
python unpack.py v12.7.115.bin unpacked/

# 2. decrypt boot.img if the vendor encrypts it (aescrypt2 with the AES key from extract_keys.py)
#    bin/win32/aescrypt2.exe 1 unpacked/boot.img boot.dec.img keys/AESBootKey

# 3. patch the ramdisk; writes out/boot.img and prints verification
python build_boot_v6.py unpacked out/

# 4. repack with mstar-bin-tool (pack.py + the vendor's .ini), then wrap the result in the
#    boot-only USB upgrade script:
#
#    #-------------USB Upgrade Bin Info----------------
#    # Device : ironman
#    # File Partition: boot
#    filepartload 0x20200000 XGIMI_IRONMAN_XH25L.bin 0x4000 0x119A800
#    mmc erase.p boot
#    mmc write.p 0x20200000 boot 0x119A800 1
```

The script prints a verification line when it is done:

```text
verify: size=18477088 ks=… rs=… cpio_ok=True kernel_ok=True nc=True telnetd=True probe=True
```

All checks must be `True` before you go anywhere near the projector.

## Flashing

The bin is applied through the projector's USB upgrade/recovery path (the header above is the flashing
program). We did **not** use `dd` from a running system: overwriting the live boot partition while
Android is running is how you end up with a half-written image.

After the upgrade, on first boot:

```bash
adb connect <PROJECTOR_IP>:5555     # adb tcp is enabled by the patch
adb shell id                          # uid=2000(shell) — not root yet
```

Then follow [../../docs/02-root.md](../../docs/02-root.md) to start the vendor `sshd` as root with
your own key, install the persistent `/vendor` hook, and add `su`. The boot patch only opens the
door (ADB shell); the `/vendor/etc/init/zz_root.rc` hook is the cleaner, persistent root mechanism.

## The release image

This repo ships a prebuilt root bin for **New Z6X XH25L / v12.7.115 only** in
[`release/xgimi-new-z6x-root-v12.7.115.zip`](../../release/) (SHA-256
`F067EB0D4E3F57D7528B66869A59F0B30C08F119250966E8A8C58B410383C78E`), with the matching stock boot
image in `xgimi-new-z6x-stock-undo-v12.7.115.zip`. It contains XGIMI's boot image and vendor keys;
all firmware rights remain with XGIMI (see [NOTICE.md](../../NOTICE.md)).

**Never flash it on another model or firmware revision** — a boot image from a different build is a
guaranteed brick. If your build is not v12.7.115, rebuild from your own firmware package and verify
the hash before flashing.

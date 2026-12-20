# XGIMI New Z6X — Clean & Debloat Toolkit

Turn a stock **XGIMI New Z6X (XH25L)** projector on firmware **v12.7.115** into a clean, ad-free
media box: **CleanYourTV** launcher, persistent root + `su`, a reversible 33-package debloat, and
optional Kodi / TiviMate setup.

Everything here was tested on a real New Z6X (Android 8.0.0, MStar 6A848). Nothing is theoretical.

![CleanYourTV home screen on the XGIMI New Z6X](screenshots/home.jpg)

> **Use it yourself or hand it to an AI agent.** Manual steps are in this README and [`docs/`](docs/).
> A copy-paste agent prompt is in [Use it with an AI agent](#use-it-with-an-ai-agent). The flashable
> USB release is in [`release/`](release/) and on the
> [Releases](https://github.com/hakatu/xgimi-new-z6x-toolkit/releases) page.

---

## Read this first — compatibility & risk

| | Requirement |
|---|---|
| **Model** | XGIMI **New Z6X** — model/board code **XH25L** (internal name `IRONMAN`, firmware `XGIMI_IRONMAN_XH25L.bin`) |
| **Firmware** | **v12.7.115**, Android **8.0.0** (API 26) |
| **SoC / display** | MStar 6A848 (`MSD848`), 1920×1080 @ 240 dpi, 1680 MB RAM |
| **Not supported** | Old Z6X **XH20L**, Z6, H-series, or any other firmware build — read [docs/10-other-models.md](docs/10-other-models.md) before touching anything |

> [!WARNING]
> **Do not flash this on a different model or firmware version.** The release only rewrites the
> `boot` partition via XGIMI's own USB upgrade menu, but a mismatched boot image can leave the
> projector stuck at the logo. Keep the [stock undo zip](release/) on your PC and confirm your
> model/build before touching anything.
>
> **XGIMI models are not all the same inside.** The launcher and the reversible debloat method
> usually carry over; the boot image, package list and partition layout do not. If your model code is
> not **XH25L** or your firmware is not **v12.7.115**, do not flash the release — read
> [docs/10-other-models.md](docs/10-other-models.md) for what is portable and how to check for a root
> path safely.
>
> This kit is **not affiliated with or endorsed by XGIMI**. Rooting and editing system partitions is
> at your own risk. No DRM circumvention is included.
>
> **No Widevine / no GMS.** Netflix and Apple TV+ cannot play natively in HD (or at all) on this
> hardware, and there is no Google Play Services. A cheap certified HDMI stick is the fix for those
> services — see [docs/08-limits.md](docs/08-limits.md).
>
> **OTA updates undo this.** Keep `com.xgimi.xrmservice` disabled if you want the setup to stay.

---

## What you get

| Result | Detail |
|---|---|
| **Clean home screen** | [CleanYourTV](https://github.com/Gathin23/cleanyourtv) launcher (`com.gathin.tvhome`), Apple-TV-style dock + app grid, XGIMI HDMI-input intent configured |
| **Persistent root** | Vendor `sshd` started as root at boot via `/vendor/etc/init/zz_root.rc` + your own SSH key; busybox `su` with setuid bit |
| **Debloat** | **33 packages** disabled with `pm disable-user --user 0` — reversible, nothing uninstalled |
| **More free RAM** | Stock XGIMI home used ~229 MB and left ~224 MB free; after cleaning the launcher boots with **~325 MB free**, and a live capture shows **528 MiB `Free RAM` / 805 MiB `MemAvailable`** |
| **Backup & restore** | Backup scripts + `restore.sh`; stock boot image undo zip |
| **Optional extras** | Dune/photo wallpaper pipeline, clean launcher theme, Kodi 21 + legal add-ons, local IPTV playlist server for TiviMate |

### Performance after cleaning

Live capture from the projector on **20 Dec 2026** (CleanYourTV running, ADB + root active):

| Metric | Value |
|---|---|
| Total RAM | 1,680 MiB (1,720,532 kB) |
| `MemAvailable` (`/proc/meminfo`) | **805 MiB** (824,112 kB) |
| `Free RAM` (`dumpsys meminfo`) | **528 MiB** (540,508 kB) |
| Disabled packages | **35** on our unit (33 core + optional `katniss` + old Projectivy launcher) |
| Home app | `com.gathin.tvhome` / CleanYourTV |
| Display | 1920×1080 @ 240 dpi, Android 8.0.0, firmware v12.7.115 |

![Share card: Clean home. Real numbers. 805 MiB MemAvailable, 528 MiB Free RAM, 35 packages disabled, boot-time free RAM 224 to 325 MB](screenshots/performance-after-cleaning.png)

Memory numbers vary with what is running; read the exact commands used in
[docs/performance.md](docs/performance.md). Earlier boot-test measurements: **~224 MB free before →
~325 MB free after** with the stock launcher gone. `dumpsys` and `/proc/meminfo` count RAM
differently — both are shown above.

---

## The fast path (USB release)

You need: a Windows/macOS/Linux PC on the same Wi-Fi/LAN, a **FAT32 USB stick**, `adb`
(Android platform-tools), and an SSH client (`ssh`, `scp`). The whole process takes about an hour,
most of it waiting for the projector to reboot and rejoin Wi-Fi.

### 1. Confirm compatibility

On the projector: **Settings → About / System information** and the label underneath.

- Model code must be **XH25L** (not XH20L).
- Build must be **v12.7.115**, Android **8.0.0**.

If either is different, stop — do not flash these files. [docs/10-other-models.md](docs/10-other-models.md)
covers what may still carry over on your unit and how to check for a root path safely.

### 2. Download the release zip

From the [Releases](https://github.com/hakatu/xgimi-new-z6x-toolkit/releases) page or
[`release/`](release/):

| File | What to do with it | SHA-256 |
|---|---|---|
| [`release/xgimi-new-z6x-root-v12.7.115.zip`](release/xgimi-new-z6x-root-v12.7.115.zip) | Extract to the **root** of a FAT32 USB stick → gives `XGIMI_IRONMAN_XH25L.bin` (patched boot, enables ADB on port 5555) | `F067EB0D4E3F57D7528B66869A59F0B30C08F119250966E8A8C58B410383C78E` |
| [`release/xgimi-new-z6x-stock-undo-v12.7.115.zip`](release/xgimi-new-z6x-stock-undo-v12.7.115.zip) | Keep on your PC (or a **second** USB stick) as recovery; same filename, stock boot image | `AAC89509DCD1E30703DD9F2DABA44037A1CCA17E033EF2FA2A2FA44FB52D5FA1` |

Verify the bin after extracting:

```powershell
Get-FileHash .\XGIMI_IRONMAN_XH25L.bin -Algorithm SHA256      # Windows
```

```bash
sha256sum XGIMI_IRONMAN_XH25L.bin                              # macOS / Linux
```

Never put the root and stock bins together at the USB root — both must be named
`XGIMI_IRONMAN_XH25L.bin`.

### 3. Flash the root bin via USB

1. Safely eject the USB stick (FAT32 write caching matters).
2. Power the projector off; insert the stick into its **USB 2.0** port.
3. Power on and open **Settings → System → USB flash disk upgrade** (U盘升级).
4. Let it run to completion and reboot. **Do not use "Upgrade mboot".** The projector may stay dark
   with the LED on during the flash — do not cut power.
5. If nothing happens, verify the filename is at the USB root and try the force-refresh method
   (power off, insert stick, hold the physical power button 3–5 s until the fan spins up loud).

### 4. Connect ADB

The patched boot image starts unauthenticated ADB on port 5555 on every boot:

```bash
adb connect <PROJECTOR_IP>:5555      # find the IP in Settings → Network
adb devices                          # must show "device"
adb shell id                         # uid=2000(shell)
```

### 5. Get persistent root

The stock firmware ships XGIMI's own SSH daemon, started as **root** when
`xgimi.remoteDebug.on=true`. We authorise our key and make that property fire at every boot:

```bash
ssh-keygen -t rsa -b 2048 -f xgimi_root_key -N ""
adb shell 'setprop xgimi.remoteDebug.on true; setprop ctl.start xgimi_ssh'
adb push xgimi_root_key.pub /data/local/tmp/id.pub
adb shell 'cat /data/local/tmp/id.pub > /data/ssh/authorized_keys; chmod 644 /data/ssh/authorized_keys'
ssh -i xgimi_root_key -o HostKeyAlgorithms=+ssh-rsa -o PubkeyAcceptedAlgorithms=+ssh-rsa \
    root@<PROJECTOR_IP> 'id'          # uid=0(root)
```

Then install `/vendor/etc/init/zz_root.rc` and busybox `su` as described in
[docs/02-root.md](docs/02-root.md). Keep `xgimi_root_key` private — never commit or share it.

### 6. Back up, debloat, and install the launcher

```bash
# Backup (after root)
bash scripts/backup_apks.sh backup

# Debloat — 33 packages, reversible
bash scripts/debloat.sh config/debloat.txt            # or: .\scripts\debloat.ps1 -List config\debloat.txt
# reboot (press power), let it settle

# Launcher
adb install -r apk/cleanyourtv-xgimi.apk
adb shell am start -W -n com.gathin.tvhome/.MainActivity
adb shell cmd package set-home-activity --user 0 com.gathin.tvhome/.MainActivity
```

Reboot once more and confirm the projector boots straight into CleanYourTV. Then optionally:

- Wallpaper + theme overlay → [docs/05-theme-wallpaper.md](docs/05-theme-wallpaper.md)
- Kodi + legal add-ons → [docs/06-kodi.md](docs/06-kodi.md)
- TiviMate + local playlist server → [docs/07-live-tv.md](docs/07-live-tv.md)
- Restore/undo → [docs/09-troubleshooting.md](docs/09-troubleshooting.md)

> The projector **powers off instead of rebooting** on `adb reboot` and does not auto power-on.
> Press the power button each time; also wake it if it sleeps off Wi-Fi.

---

## Use it with an AI agent

Copy the prompt below into Claude Code, OpenCode, Codex, Cursor, or any agent with shell access.
Fill in the bracketed parts. The prompt points the agent at this repo and makes it verify every
step instead of guessing.

```text
You are helping me clean up and debloat my XGIMI New Z6X projector using the public repo:
https://github.com/hakatu/xgimi-new-z6x-toolkit

First read README.md, docs/01-preflight.md and docs/02-root.md. Follow those files and the other
docs in this repo. Do not invent commands, package names, file names, or firmware versions that
are not in the repo.

My goal: [all steps / only root + debloat + CleanYourTV launcher / only debloat + launcher]
Projector IP: [e.g. 192.168.1.50 — find it in Settings → Network; after the root bin boots, port 5555 is open]
My PC: [Windows / macOS / Linux] with [adb and ssh installed / tell me what to install]
Repo location: [this repo, or clone https://github.com/hakatu/xgimi-new-z6x-toolkit]

Safety rules — confirm these with me before changing anything:
1. The label/model code is XH25L (NOT XH20L) and the build is v12.7.115 / Android 8.0.0.
2. I have a FAT32 USB stick and have kept the stock undo zip on my PC or a second stick.
3. I understand rooting writes the boot partition through the USB upgrade menu and accept the risk.
4. My model really is XH25L on v12.7.115. If it differs, STOP: do not flash or install the release,
   read docs/10-other-models.md, and tell me what is and is not safe for my unit.
Never use "Upgrade mboot". Never flash a full
firmware or erase userdata. Never run `pm uninstall` on a preinstalled app. Only disable packages
from config/debloat.txt (plus optional extras listed in docs/03-debloat.md only if I agree).
The projector does NOT auto power on after reboot: tell me when to press the power button.
Never ask me to open the projector or use UART/soldering. Keep my SSH private key out of the repo.

Work through the steps in order, checking with me after each one:
1. Preflight and compatibility check (docs/01-preflight.md).
2. Guide me through flashing release/xgimi-new-z6x-root-v12.7.115.zip via USB, then connect ADB
   (docs/02-root.md).
3. Start the vendor sshd, authorise my local SSH key, SSH in as root, install the persistent
   /vendor/etc/init/zz_root.rc hook and su; verify root survives a reboot.
4. Back up APKs and the package database (scripts/backup_apks.sh).
5. Debloat with scripts/debloat.sh or scripts/debloat.ps1; reboot-check the projector.
6. Install apk/cleanyourtv-xgimi.apk, set it as Home, verify Home survives a reboot; then disable
   com.xgimi.home only after verification.
7. If I asked for it: wallpaper/theme, Kodi add-ons, TiviMate playlist server (docs/05–07).
8. Follow the undo/stock-recovery steps in docs/09-troubleshooting.md if anything breaks.

Before every reboot, USB flash, or write to /system or /vendor, ask me and wait. Run the exact
verification command from the docs after each step and show me the output. If a check fails, stop
and troubleshoot with docs/09-troubleshooting.md instead of retrying blindly. Keep a short
checklist of done / next steps, and tell me plainly when you are unsure.
```

---

## Manual guide (index)

| Step | What | Guide |
|---|---|---|
| 1 | Identify the unit, verify hashes, back up after ADB is up | [docs/01-preflight.md](docs/01-preflight.md) |
| 2 | USB boot patch → ADB → root SSH → persistent hook → `su` | [docs/02-root.md](docs/02-root.md) |
| 3 | Debloat 33 packages (reversible) | [docs/03-debloat.md](docs/03-debloat.md) |
| 4 | Install CleanYourTV and make it Home | [docs/04-launcher.md](docs/04-launcher.md) |
| 5 | Wallpaper and theme overlay | [docs/05-theme-wallpaper.md](docs/05-theme-wallpaper.md) |
| 6 | Kodi + official legal add-ons | [docs/06-kodi.md](docs/06-kodi.md) |
| 7 | TiviMate + local playlist server | [docs/07-live-tv.md](docs/07-live-tv.md) |
| 8 | Hardware limits (DRM, GMS, YouTube) | [docs/08-limits.md](docs/08-limits.md) |
| 9 | Troubleshooting and undo | [docs/09-troubleshooting.md](docs/09-troubleshooting.md) |
| 10 | Other XGIMI models or firmware: what carries over, what would brick | [docs/10-other-models.md](docs/10-other-models.md) |
| — | How the performance numbers were captured | [docs/performance.md](docs/performance.md) |
| — | Rebuilding the boot patch from official firmware | [scripts/boot-patch/README.md](scripts/boot-patch/README.md) |
| — | Share card source, render script and design rules | [scripts/share-card/README.md](scripts/share-card/README.md) · [DESIGN.md](DESIGN.md) |

### Screenshots

| CleanYourTV home | Performance after cleaning |
|---|---|
| ![Home](screenshots/home.jpg) | ![Performance](screenshots/performance-after-cleaning.png) |

More: [Kodi add-ons](screenshots/kodi-addons.jpg), [Red Bull TV in Kodi](screenshots/kodi-redbull.jpg),
[TiviMate](screenshots/tivimate.jpg).

---

## Repository layout

```text
xgimi-new-z6x-toolkit/
├─ README.md                  this guide + AI agent prompt
├─ PRODUCT.md / DESIGN.md     product truth + "Projection Room Slate" design system for imagery
├─ release/
│  ├─ xgimi-new-z6x-root-v12.7.115.zip       extract to FAT32 USB root → flash
│  ├─ xgimi-new-z6x-stock-undo-v12.7.115.zip stock boot image (keep aside for recovery)
│  └─ SHA256SUMS.txt
├─ docs/                      01 preflight, 02 root, 03 debloat, 04 launcher,
│                             05 wallpaper, 06 Kodi, 07 Live TV, 08 limits,
│                             09 troubleshooting, 10 other XGIMI models, performance
├─ scripts/
│  ├─ debloat.sh / debloat.ps1       disable or restore packages from a list
│  ├─ backup_apks.sh                 tar installed APKs + package DB
│  ├─ restore.sh                     re-enable debloated packages on device
│  ├─ zz_root.rc                     /vendor boot hook (starts vendor sshd as root)
│  ├─ start_httpd.sh                 local playlist server on port 8088
│  ├─ install_kodi_addons.sh         unzip Kodi add-ons + fix ownership
│  ├─ resolve_kodi_addons.ps1        resolve/download add-ons + deps from Kodi mirror
│  ├─ enable_kodi_addons.ps1         enable Kodi add-ons over JSON-RPC
│  ├─ make_wall.ps1                  crop/dim/vignette a photo to 1920×1080
│  ├─ boot-patch/                    how the release boot image was built (reference)
│  └─ share-card/                    card.html + render.ps1 for the performance share card
├─ config/
│  ├─ debloat.txt                    33 packages disabled by default
│  ├─ xgimi.json                     launcher theme overlay
│  └─ vn.m3u                         sample Vietnamese HLS playlist (geo-restricted)
├─ apk/cleanyourtv-xgimi.apk  prebuilt CleanYourTV launcher (v2.3)
├─ launcher/                  CleanYourTV source configured for this projector (MIT)
├─ screenshots/               home (network name redacted), share card, Kodi, TiviMate
├─ LICENSE                    MIT (CleanYourTV + this kit)
└─ NOTICE.md                  credits, firmware notice, what is not bundled
```

---

## Notes and honest limits

- **Root SSH only.** `adb root` never works on this user build; use `adb shell su -c …` for quick
  commands or root SSH with the repo's hook for privileged work. `su` has an empty password, so any
  local app can take root — this is a trade-off of not repacking a Magisk boot image.
- **Port 4242 / nc root shell is not reliable** on this init; use SSH on port 22.
- **`/vendor` and `/system` writes** should be done over root SSH; `/sdcard` FUSE writes also work
  better there. Run `pm`, `dumpsys`, `settings` through `adb shell`, not SSH.
- **No Widevine L1, no Netflix/Apple TV+ certification, no GMS.** See [docs/08-limits.md](docs/08-limits.md).
- **Projector power:** it sleeps aggressively, drops off Wi-Fi, and `adb reboot` leaves it powered
  off until you press the power button.
- **Voice remote:** the remote's mic is exposed only through XGIMI's vendor voice stack; disabling
  `voiceoffline`/`duertts` turns it off. The projector's own built-in mics remain available to apps.
- **Not affiliated with XGIMI. Other XGIMI models are not interchangeable.** The boot image and
  package list here are only for New Z6X **XH25L / v12.7.115**; see
  [docs/10-other-models.md](docs/10-other-models.md) for what does carry over.
- **Firmware redistribution:** release zips contain boot-partition images derived from XGIMI's
  official v12.7.115 firmware. All firmware rights remain with XGIMI; they are provided as-is for
  interoperability/recovery. If you are the rights holder and want them removed, open an issue.
- **Screenshots are redacted:** the home Wi-Fi network name in `screenshots/home.jpg` has been
  removed; no LAN IPs, MACs, serials or keys are in the repo.

---

## Credits

- [CleanYourTV](https://github.com/Gathin23/cleanyourtv) by Gathin (MIT) — launcher, theme format and
  upstream tooling. `launcher/` is the upstream source configured for the New Z6X; the prebuilt APK
  is built from it.
- Kodi add-ons are downloaded from Kodi's official mirror at install time; none are bundled here.
- The boot patch build reference uses [mstar-bin-tool](https://github.com/linux-jin/mstar-bin-tool)
  concepts; see [scripts/boot-patch/README.md](scripts/boot-patch/README.md).
- Share-card imagery follows [DESIGN.md](DESIGN.md) and was checked with
  [Impeccable](https://github.com/pbakaus/impeccable)'s detector (Apache-2.0; no Impeccable code is
  bundled).
- This kit's own docs, scripts and release packaging: MIT, see [LICENSE](LICENSE).

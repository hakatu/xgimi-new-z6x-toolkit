# 03 — Debloat: 33 packages, nothing uninstalled

XGIMI's Android 8 build runs a full ad/telemetry/content stack on top of AOSP. On this unit it cost
roughly 300 MB of RAM and put promotional rows on the home screen. All of it can be switched off with
`pm disable-user`, which is reversible and does not touch the APK on disk.

`config/debloat.txt` is the exact list we used (33 packages).

## How it works

`pm disable-user --user 0 <package>` marks the package disabled for the current user. It disappears
from the launcher and stops running, but the APK stays in `/system` or `/data`. Re-enable it with
`pm enable --user 0 <package>`.

Do **not** use `pm uninstall` on a preinstalled app: on this firmware it only removes updates and the
system copy comes back at the next boot, often in a half-broken state.

## The list, by group

### Ads, telemetry and accounts

| Package | What it is |
|---|---|
| `com.xgimi.adservice` | ad delivery |
| `com.xgimi.datareporter` | usage/telemetry uploader |
| `com.xgimi.msgcenter` | push/notification channel used for promos |
| `com.xgimi.account` | XGIMI account |

### Factory, diagnostics and remote management

| Package | What it is |
|---|---|
| `com.xgimi.burnin` | factory burn-in test |
| `com.xgimi.minitvfactory` | factory menu |
| `com.xgimi.instruction30` | first-run instructions |
| `com.xgimi.inuiserver` | UI server for the stock shell |
| `com.xgimi.xrmservice` | device management / remote config / OTA helper |
| `com.xgimi.appdb` | app catalogue database |

### Chinese content, stores and SDKs

| Package | What it is |
|---|---|
| `com.gitvjimi.video` | Gitv (iQiyi) video |
| `com.ktcp.tvvideo` | Tencent video |
| `com.hunantv.license` | Mango TV licence component |
| `com.tencent.qqmusicjimisdk` | QQ Music SDK |
| `com.xgimi.doubanfm` | Douban FM |
| `com.xgimi.newappmarket` | XGIMI app store |
| `com.dangbeimarket` | Dangbei app store |
| `cm.aptoidetv.pt` | Aptoide TV |
| `com.baidu.oases` | Baidu SDK |
| `com.jd.smart.tv.sdk` | JD Smart SDK |
| `com.xgimi.payview` | payment/paywall UI |

### Shell extras and stock apps

| Package | What it is |
|---|---|
| `com.xgimi.atmosphere` | ambient "atmosphere" mode |
| `com.xgimi.smartcurtain` | smart curtain integration |
| `com.xgimi.skinmanager` | stock theme store |
| `com.xgimi.activitypage` | promo activity pages |
| `com.xgimi.manager` | XGIMI manager/cleaner |
| `com.xgimi.filemanager` | stock file manager |
| `com.xgimi.stream.video` | stock video player service |
| `com.xgimi.stream.media` | stock media service |

### Voice and IoT

| Package | What it is |
|---|---|
| `com.xgimi.voiceoffline` | offline voice assistant (XGIMI remote mic stack) |
| `com.xgimi.duertts` | Baidu TTS / voice assistant |
| `com.xgimi.iot` | IoT hub |

### Stock launcher

| Package | What it is |
|---|---|
| `com.xgimi.home` | stock XGIMI home — disable **only after** CleanYourTV is installed and confirmed as Home |

## Optional extras (not in the default list)

| Package | When to disable |
|---|---|
| `com.google.android.katniss` | Google voice stub — dead without GMS; `pm disable-user --user 0 com.google.android.katniss` |
| `com.xgimi.screensaver` | Only if you use CleanYourTV's clock dream and don't want the XGIMI screensaver (we kept it **enabled**) |
| `com.xgimi.user` | XGIMI account plumbing, if you don't use an XGIMI account |
| Any third-party launcher you installed yourself (e.g. Projectivy `com.spocky.projengmenu`) | Uninstall it or disable it after CleanYourTV is set as Home |

On our unit `pm list packages -d` showed **35** disabled: the 33 above + `com.google.android.katniss`
+ old Projectivy.

## Keep these

- **Keep `com.xgimi.home` enabled until CleanYourTV is installed and verified as default Home.** It
  is your way back if the new launcher misbehaves.
- `com.android.setupwraith` — if you disable it after joining Wi-Fi in the setup wizard, Android may
  forget the saved network and the projector drops off Wi-Fi (and ADB). Do not disable it unless you
  re-join Wi-Fi first.
- Bluetooth, Wi-Fi, `systemui`, `settings`, the remote service, the cast/AirPlay stack
  (`wirelessscreen`, `miracast`, `mcast`, `smartconnect`, `xhplayer`) and HDMI/TvInput services —
  the remote, casting and HDMI inputs stop working without them.
- XGIMI OTA updates: `xrmservice` is disabled above, which helps keep the setup put. If you re-enable
  it and accept an OTA, the update will overwrite the `/vendor` hook and may restore packages (see
  [08-limits.md](08-limits.md)).

## Run it

```bash
# dry run first: print what would change
bash scripts/debloat.sh --dry-run config/debloat.txt

# apply
bash scripts/debloat.sh config/debloat.txt
```

On Windows:

```powershell
.\scripts\debloat.ps1 -List config\debloat.txt -DryRun
.\scripts\debloat.ps1 -List config\debloat.txt
```

Or by hand:

```bash
while read -r p; do
  [ -z "$p" ] && continue
  case "$p" in \#*) continue ;; esac
  adb shell pm disable-user --user 0 "$p"
done < config/debloat.txt
```

## Verify

```bash
adb shell pm list packages -d | wc -l          # 33 + any optional extras you added
adb shell pm list packages -d | grep xgimi
adb shell cat /proc/meminfo | grep -E 'MemTotal|MemAvailable'
```

Before/after on this unit: stock launcher used ~229 MB and left **~224 MB free**; after the debloat
and CleanYourTV boot test, **~325 MB free**. A later live capture with CleanYourTV running showed
**528 MiB Free RAM / 805 MiB MemAvailable** (see [performance.md](performance.md)). Use
`/proc/meminfo` plus `dumpsys meminfo` for comparisons.

Check the projector still works: home screen loads, HDMI input switches, remote responds, Wi-Fi
survives a reboot, AirPlay/casting still works if you use it.

## Restore

Re-enable everything from the list:

```bash
bash scripts/debloat.sh --restore config/debloat.txt
```

Or run `scripts/restore.sh` on the device:

```bash
adb push config/debloat.txt /data/local/tmp/debloat_list.txt
adb push scripts/restore.sh /data/local/tmp/restore.sh
adb shell sh /data/local/tmp/restore.sh
```

If `pm enable` is refused as `shell`, run it as root:

```bash
adb shell su -c 'sh /data/local/tmp/restore.sh'
```

Reboot afterwards (and press the power button — the projector does not come back on its own).

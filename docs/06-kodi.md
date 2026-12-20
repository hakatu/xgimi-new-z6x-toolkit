# 06 — Kodi and the add-ons that actually work here

Kodi turns the projector into a decent media player and gives you free, legal video: Internet Archive,
NASA, Red Bull TV, Arte, Plex. This page is the exact set we installed, how to install it without the
Kodi UI fighting you, and what does **not** work on Android 8.

![Kodi add-ons](../screenshots/kodi-addons.jpg)

## 1. Install Kodi

Kodi 21.3 "Omega", arm64. Get the official APK from <https://kodi.tv/download/android> (or the Play
Store if this firmware has it) and install:

```bash
adb install -r kodi-21.3-Omega-arm64-v8a.apk
adb shell dumpsys package org.xbmc.kodi | grep -E 'versionName|userId'
```

On this unit: `versionName=21.3`, `userId=10081`.

Start it **with `monkey`**, not with `am start -n org.xbmc.kodi/.Splash` — the splash activity does
not come up on this firmware:

```bash
adb shell "monkey -p org.xbmc.kodi -c android.intent.category.LAUNCHER 1"
```

## 2. Turn on the web server (JSON-RPC)

Kodi's UI is slow to drive with a remote; the JSON-RPC API is much faster from the PC.

**Settings → Services → Control → Allow remote control via HTTP**, port `8080`, username `kodi`,
password `kodi`. Also enable *Allow remote control from applications on other systems* if it is
offered.

The server needs **30–60 seconds** after launch before it answers. Test:

```bash
curl -u kodi:kodi -H 'Content-Type: application/json' \
     -d '{"jsonrpc":"2.0","id":1,"method":"JSONRPC.Ping"}' \
     http://<PROJECTOR_IP>:8080/jsonrpc
# {"id":1,"jsonrpc":"2.0","result":"pong"}
```

## 3. Get add-ons from the official mirror

Everything here comes from Kodi's own repository index — no third-party repos, no scrapers:

```text
https://mirrors.kodi.tv/addons/omega/addons.xml
```

Two details that trip people up:

- **Dependencies matter.** `plugin.video.youtube` needs `inputstream.adaptive`, `requests`, `six`,
  `pyxbmct`, `infotagger`, `xbmcswift2`… `scripts/resolve_kodi_addons.ps1` walks the `requires`
  graph from the index and downloads each add-on once.
- **Binary add-ons are per-platform.** `inputstream.adaptive` is not at
  `addons/omega/inputstream.adaptive/…`; the Android arm64 build lives under
  `addons/omega/inputstream.adaptive+android-aarch64/`. The resolver follows the path the index
  gives, so you get the right one.

```powershell
powershell -ExecutionPolicy Bypass -File scripts\resolve_kodi_addons.ps1 `
    -Roots plugin.video.youtube,plugin.video.composite_for_plex,plugin.video.nasa,plugin.video.redbull.tv,plugin.video.artemediathek `
    -OutDir .\kodi-zips
```

Result on this unit — 22 zips:

| Add-on | Version |
|---|---|
| `plugin.video.youtube` | 7.4.4 |
| `plugin.video.composite_for_plex` | 2.0.2 |
| `plugin.video.nasa` | 3.0.3+matrix.1 |
| `plugin.video.redbull.tv` | 3.2.2+matrix.1 |
| `plugin.video.artemediathek` | 2.0.1 |
| `inputstream.adaptive` | 21.5.25 (android-aarch64) |
| plus modules | requests, certifi, chardet, idna, urllib3, six, pyxbmct, infotagger, xbmcswift2, dateutil, routing, libarte, libmediathek4, pysocks, inputstreamhelper |

## 4. Install the zips

Kodi 21's JSON-RPC has no `Addons.InstallAddon`, and driving *Install from zip file* on the projector
is painful. Install by unpacking into the add-ons directory as root instead:

```bash
adb push kodi-zips /data/local/tmp/kodi_zips/
adb shell su -c 'sh /data/local/tmp/install_addons.sh'
```

[`scripts/install_kodi_addons.sh`](../scripts/install_kodi_addons.sh) is the script:

```sh
D=/storage/emulated/0/Android/data/org.xbmc.kodi/files/.kodi/addons
for f in /data/local/tmp/kodi_zips/*.zip; do
  /sbin/busybox unzip -o -q "$f" -d "$D"
done
chown -R 10081:1015 "$D"
```

The `chown` is essential: files pushed by adb are owned by `shell`, and Kodi (uid 10081) silently
ignores add-ons it cannot read. Adjust `10081` to the uid from step 1.

## 5. Enable them

Unpacking is not enough; Kodi keeps an enable flag per add-on. Use JSON-RPC:

```bash
curl -u kodi:kodi -H 'Content-Type: application/json' -d '{"jsonrpc":"2.0","id":1,
  "method":"Addons.SetAddonEnabled","params":{"addonid":"plugin.video.nasa","enabled":true}}' \
  http://<PROJECTOR_IP>:8080/jsonrpc
```

`scripts/enable_kodi_addons.ps1 -TvHost <PROJECTOR_IP>` loops over the whole list and prints OK/FAIL
per add-on. Then check state:

```bash
curl -u kodi:kodi -H 'Content-Type: application/json' -d '{"jsonrpc":"2.0","id":1,
  "method":"Addons.GetAddons","params":{"properties":["enabled","version","name","broken"]}}' \
  http://<PROJECTOR_IP>:8080/jsonrpc
```

## What works, on this hardware

| Add-on | State | Notes |
|---|---|---|
| **Red Bull TV** | **works** | Live TV, Discover, Channels, Events, YouTube, Search all open. Verified on screen. |
| **Internet Archive** | works | comes with Kodi's official repo |
| **Arte Mediathek** | enabled | German/French public broadcaster; catalogue loads |
| **NASA** | enabled | `Addons.ExecuteAddon` returns to the Videos menu instead of opening a window, but the add-on is healthy; open it from the add-ons list |
| **Composite (Plex)** | enabled | needs your Plex server URL + credentials before it shows anything |
| **YouTube** | UI works, **playback fails** | see below |
| **Pluto TV** | **dead** | marked `broken="deprecated"` in the official repo; closes immediately |

![Red Bull TV](../screenshots/kodi-redbull.jpg)

### YouTube: use TizenTube, not the add-on

The YouTube add-on plays everything through `inputstream.adaptive`, a **binary** add-on. On this
Android 8 build Kodi's binary add-on loader fails: the add-on shows a dialog containing the literal
string `key.requirement` (a missing-string fallback) and playback never starts.

What we tried, all without success:

- enabled `inputstream.adaptive` via JSON-RPC (`enabled=true` confirmed);
- copied `libinputstream.adaptive.so` into
  `/data/app/org.xbmc.kodi-…/lib/arm64/` with `system:system` ownership and mode 755;
- reinstalled the aarch64 zip from the official mirror.

The APK itself ships only the `kodi.binary.instance.inputstream` stub, so there is no missing piece
to drop in. **TizenTube** (already in the dock, `io.gh.reisxd.tizentube.cobalt`) is the YouTube
client that works on this box, including 1080p and SponsorBlock.

### Pluto TV

`plugin.video.plutotv` is in the official repo but flagged deprecated. It is not worth debugging; if
you want Pluto, use their web app in a browser or a certified stick.

## Launching and quirks

```bash
# start
adb shell "monkey -p org.xbmc.kodi -c android.intent.category.LAUNCHER 1"
# stop (before editing its files)
adb shell am force-stop org.xbmc.kodi
```

- `am start -n org.xbmc.kodi/.Splash` hangs or bounces back to Home. Use `monkey`.
- The web server takes 30–60 s to answer after launch; scripts should retry rather than fail once.
- Add-ons that need playback components (YouTube) will keep failing until a Kodi build with working
  binary add-ons exists for this firmware.
- Kodi's data directory:
  `/storage/emulated/0/Android/data/org.xbmc.kodi/files/.kodi/` (`addons/`, `userdata/`).

## Remove an add-on

```bash
adb shell su -c 'rm -rf /storage/emulated/0/Android/data/org.xbmc.kodi/files/.kodi/addons/plugin.video.plutotv'
adb shell am force-stop org.xbmc.kodi
```

Or disable it without deleting: `Addons.SetAddonEnabled` with `"enabled": false`.

## Licensing note

No add-on zips are shipped with this kit. They are downloaded from `mirrors.kodi.tv` at install time
and each keeps its own licence. Nothing here points Kodi at a torrent index or a DRM circumvention
tool.

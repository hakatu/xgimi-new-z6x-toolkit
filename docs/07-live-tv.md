# 07 — Live TV: playlist server + TiviMate

TiviMate's free tier allows **one playlist and does not let you edit its URL later** (that is a
premium feature). That is a problem when the playlist is a moving target: channels die, streams change.

The workaround used here: put the playlist on the projector itself, serve it over HTTP on
`127.0.0.1:8088`, and give TiviMate that local URL. The URL never changes, so you can replace the
playlist file from the PC as often as you like.

![TiviMate](../screenshots/tivimate.jpg)

## 1. Build a playlist that survives

Any public HLS list works as a starting point. What matters is testing every entry, because a single
dead stream in an M3U can stall some players:

```bash
# a stream is usable if it answers 200 with an m3u8 body
curl -sS -o /dev/null -w '%{http_code} %{content_type}\n' --max-time 10 "$URL"
```

Keep entries that return `200` and an `#EXTM3U` body; drop `403`, `404`, timeouts and redirects to
HTML error pages. Geo-blocked channels often answer `403` only from outside their country, so test
from the network the projector will use.

Our curated list is `config/vn.m3u` — **50 Vietnamese channels, 9,644 bytes**. It is a sample, not a
promise: several of those streams are geo-locked to Vietnam, and they will not play elsewhere.

## 2. Put it on the device

```bash
adb shell mkdir -p /sdcard/iptv
adb push config/vn.m3u /sdcard/iptv/vn.m3u
adb shell ls -l /sdcard/iptv/vn.m3u
```

The directory name is up to you; keep it in sync with the server command below.

## 3. Serve it

The firmware ships busybox with `httpd`:

```bash
adb shell su -c '/sbin/busybox httpd -p 8088 -h /sdcard/iptv'
adb shell su -c '/sbin/busybox netstat -ltn | grep 8088'
curl -s http://<PROJECTOR_IP>:8088/vn.m3u | head -3
```

`httpd` binds all interfaces, so the playlist is also reachable from any PC on the LAN — convenient
for checking, and harmless because it contains nothing but public URLs. Do not put credentials in a
playlist served this way.

### Start it at boot

`/vendor/etc/init/zz_root.rc` (from [02-root.md](02-root.md)) runs
[`scripts/start_httpd.sh`](../scripts/start_httpd.sh) once `sys.boot_completed=1`:

```sh
#!/system/bin/sh
for i in 1 2 3 4 5 6 7 8 9 10; do
  [ -d /sdcard/iptv ] && break
  sleep 3
done
if ! /sbin/busybox netstat -ltn 2>/dev/null | /sbin/busybox grep -q ':8088 '; then
  /sbin/busybox httpd -p 8088 -h /sdcard/iptv
fi
```

Why a script instead of one `exec` line in the rc file: at `boot_completed` the external storage
mount may not be ready yet, and init's quoting mangles a `sh -c "…"` one-liner. The script waits up to
30 seconds for `/sdcard/iptv`, and refuses to start a second server if one is already listening.

Install it as root, executable, and reboot:

```bash
adb push scripts/start_httpd.sh /data/local/tmp/start_httpd.sh
adb shell su -c 'chown 0:0 /data/local/tmp/start_httpd.sh; chmod 755 /data/local/tmp/start_httpd.sh'
adb reboot      # then press the power button
```

> **Verification status.** Running the script by hand starts the server (checked: port 8088 listening,
> playlist served, 9,644 bytes). The `sys.boot_completed` hook is best-effort: on our unit it was not
> confirmed to start `httpd` after a clean power-cycle (port 8088 was closed when last checked).
> Treat a closed port as "run the script by hand", not as "TiviMate is broken". The projector powers
> off on reboot and has to be switched on manually.

After boot:

```bash
adb shell su -c '/sbin/busybox netstat -ltn | grep 8088'
curl -s http://<PROJECTOR_IP>:8088/vn.m3u | wc -c     # 9644
```

## 4. TiviMate

Install TiviMate (arm64 APK; the free version is enough), then:

1. **Add playlist → M3U playlist**.
2. URL: `http://127.0.0.1:8088/vn.m3u` (the projector's own server — no LAN round trip, no DNS).
3. Give it any name, finish, let it load the channels.

Free-tier limits, confirmed on this unit:

- **one** playlist;
- the playlist URL, EPG and update options are premium-locked;
- playback, channel list and favourites work.

Because the URL points at a file you control, the lock costs you nothing: replace
`/sdcard/iptv/vn.m3u`, then use TiviMate's *refresh playlist* action.

```bash
adb push new-list.m3u /sdcard/iptv/vn.m3u
adb shell su -c 'chown 0:0 /sdcard/iptv/vn.m3u'
```

If the refresh does not see it, restart TiviMate (`am force-stop ar.tvplayer.tv`).

## Why not IPTV in Kodi?

`pvr.iptvsimple` is not published on `mirrors.kodi.tv` for this Kodi/Android combination, and Kodi's
PVR add-ons need the matching binary build. TiviMate is the path of least resistance here, and it is
a far better TV UI than Kodi's PVR on a projector remote.

## Troubleshooting

| Symptom | Check |
|---|---|
| `curl` connection refused | `netstat -ltn \| grep 8088`; run the server command by hand and watch for an error |
| Works by hand, not after boot | script not executable, wrong owner, or `/sdcard/iptv` missing — `ls -lZ /data/local/tmp/start_httpd.sh`, and `dmesg \| grep start_httpd` |
| TiviMate says playlist empty | fetch the URL from the projector's own shell: `curl -s http://127.0.0.1:8088/vn.m3u \| head` |
| Channels load, playback 403 | geo-block; test the same URL from the projector's network with `curl` |
| Playlist loads but channels freeze | weak hardware + high-bitrate streams; try a lower-quality variant in the M3U |

For Vietnamese VTV content specifically, the broadcaster apps (FPT Play) are more reliable than
public HLS mirrors; the playlist is a convenience, not a replacement for a licensed service.

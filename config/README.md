# config/

| File | What it is |
|---|---|
| `debloat.txt` | The 33 XGIMI packages disabled by default, one per line. Read by `scripts/debloat.sh` and `scripts/debloat.ps1`. |
| `xgimi.json` | Launcher theme overlay for this projector. Copy to `/sdcard/Android/data/com.gathin.tvhome/files/config.json`. |
| `vn.m3u` | Sample Vietnamese HLS playlist. Geo-blocked outside Vietnam in places; replace with your own list. |

## debloat.txt

Format: one package name per line, `#` starts a comment, blank lines ignored. Keep it that way —
the scripts refuse to run if a line is not a valid package name, because the name is pasted into a
shell command on the device.

## xgimi.json

Only keys that differ from the launcher's built-in `config.xml`. `input_action` is the one that makes
the Inputs menu switch HDMI sources on XGIMI firmware. See
[../docs/05-theme-wallpaper.md](../docs/05-theme-wallpaper.md) for every key.

## vn.m3u

A curated list, not a directory. Streams die and regions change; test before you rely on a channel:

```bash
curl -sS -o /dev/null -w '%{http_code}\n' --max-time 10 "https://example/stream.m3u8"
```

Use only sources you have the right to access. The playlist is served on your LAN by the projector's
own `httpd`, so do not add tokens or credentials to it.

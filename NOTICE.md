# Notice

## CleanYourTV

`launcher/` and `apk/cleanyourtv-xgimi.apk` are from
[CleanYourTV](https://github.com/Gathin23/cleanyourtv), Copyright (c) 2026 Gathin, MIT licensed. The
full licence text is in `LICENSE`. The launcher's reference configuration already targets XGIMI
projectors; this kit adds the device-specific documentation, scripts and runtime config around it.

## This kit

The scripts, docs, configuration and release packaging in `docs/`, `scripts/`, `config/`, `release/`
and `README.md` are released under the same MIT terms as `LICENSE`, Copyright (c) 2026 the XGIMI New
Z6X kit authors.

## XGIMI firmware in the release zips

`release/xgimi-new-z6x-root-v12.7.115.zip` and `release/xgimi-new-z6x-stock-undo-v12.7.115.zip`
contain boot-partition-only USB upgrade images (`XGIMI_IRONMAN_XH25L.bin`) derived from XGIMI's
official v12.7.115 firmware for the New Z6X (XH25L). All firmware and vendor rights remain with
XGIMI. They are provided as-is for interoperability and recovery on the matching hardware/firmware
only. This project is not affiliated with or endorsed by XGIMI. If you are a rights holder and want
them removed, open an issue.

## Third-party material not included

- **Kodi add-ons** are downloaded at install time from Kodi's official mirror
  (`mirrors.kodi.tv`). Each add-on carries its own licence; none are redistributed here.
- **Wallpaper images** — the Dune still shown in the home-screen screenshots is a user-provided photo
  and is not shipped in this repository. `scripts/make_wall.ps1` turns a photo you own into a
  1920×1080 wallpaper.
- **SSH private keys** — never bundled. Generate your own (`docs/02-root.md`); `xgimi_root_key*` is
  git-ignored.
- **Playlist** — `config/vn.m3u` contains publicly published HLS URLs, no credentials and no keys.

## Screenshot redaction

The CleanYourTV home screenshot in `screenshots/` has the home Wi-Fi network name (SSID) in the
top-right network pill removed. No LAN IPs, MAC addresses, serial numbers, or SSH keys are present in
the repository. The performance share card is generated from the redacted screenshot.

## No DRM circumvention

Nothing in this kit bypasses Widevine, FairPlay, or any other content protection. The Netflix and
Apple TV limitations documented in `docs/08-limits.md` are hardware/certification limits, and the
recommended fix is a certified HDMI device.

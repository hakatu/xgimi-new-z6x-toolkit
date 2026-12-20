# Product

<!-- impeccable:product-schema 1 -->

## Platform

web

## Users

- **Primary:** XGIMI New Z6X owners (model code XH25L, firmware v12.7.115, Android 8.0.0) who want a clean, ad-free home screen and a documented, reversible path to root and debloat.
- **Secondary:** AI coding agents asked to apply the kit on a real unit, and owners of other XGIMI models looking for the parts that carry over.

## Product Purpose

Turn a stock XGIMI New Z6X into a clean media box: CleanYourTV as Home, persistent root over the
vendor `sshd`, a reversible 33-package debloat, and optional Kodi / TiviMate setup. Every number and
procedure in the repo comes from one real unit. Success means a reader can tell in under a minute
whether the kit fits their projector, and a careful owner can follow it without guessing.

## Positioning

One tested device, measured claims, and limits stated next to the wins. No "works on any XGIMI", no
DRM magic, nothing uninstalled. The repo also ships a copy-paste AI agent prompt so the same
documented path can be run with an assistant.

## Operating Context

- Repo is read on GitHub (README, `docs/`, `screenshots/`).
- Share card is posted on X at 16:9 and mostly seen as a ~360 px mobile thumbnail before tap-to-zoom.
- The product itself is a 1080p projector used in a dim room; the home screen uses a dark Dune still
  with an Apple-TV-style dock.
- Measurements come from ADB: `/proc/meminfo`, `dumpsys meminfo`, `pm list packages -d`.

## Capabilities and Constraints

- Only XGIMI New Z6X **XH25L** on firmware **v12.7.115**, Android **8.0.0** (MStar 6A848, 1680 MB
  RAM, no swap). Other models and builds are not supported; see `docs/10-other-models.md`.
- Live capture 20 Dec 2026 12:17: `MemAvailable` 805 MiB (824,112 kB); `Free RAM` 528 MiB
  (540,508 kB, `dumpsys meminfo`); Used RAM 908 MiB; 35 disabled packages (33 core + optional
  `katniss` + old Projectivy launcher). Earlier boot test: ~224 MB free with stock home → ~325 MB
  free with CleanYourTV.
- Memory figures vary with what has run since boot. Scopes and sources must stay attached.
- No Widevine L1, no GMS: Netflix and Apple TV+ need a certified HDMI stick. OTA updates undo the
  setup. The projector powers off on `adb reboot` and never auto power-ons.
- Never publish personal data: LAN IPs, MACs, serials, private keys, or the home Wi-Fi SSID (the
  network pill in `screenshots/home.jpg` is redacted).
- Release zips contain boot-partition images derived from XGIMI firmware; all firmware rights stay
  with XGIMI.

## Brand Commitments

- Voice: direct, specific, honest about failure modes; no hype superlatives.
- Name: XGIMI New Z6X — Clean & Debloat Toolkit.
- Visual assets: real device screenshot (`screenshots/home.jpg`), CleanYourTV (MIT, by Gathin),
  Outfit typeface bundled with the launcher's source (SIL OFL).

## Evidence on Hand

- `screenshots/home.jpg` — CleanYourTV on the unit (SSID redacted).
- `screenshots/performance-after-cleaning.png` — generated 16:9 share card (source in
  `scripts/share-card/card.html`).
- `docs/performance.md` — exact commands and captured values.
- `docs/08-limits.md`, `docs/09-troubleshooting.md`, `docs/10-other-models.md` — tested limits,
  recovery, and cross-model guidance.
- Release zips and `release/SHA256SUMS.txt` in `release/`.

## Product Principles

1. **Measured, not marketed.** Every figure on an image names its source or range.
2. **State the limits where the wins are shown.** DRM and model restrictions sit beside the RAM numbers.
3. **Reversible beats destructive.** `pm disable-user`, stock undo zip, and "keep the original launcher until the new one is Home".
4. **Show the real device.** Real screenshot, real capture time; no stock renders or invented dashboards.
5. **One model deep, honest about the rest.** Tell other XGIMI owners what transfers and what would brick.

## Accessibility & Inclusion

- Share-card text keeps 4.5:1 or better contrast against its field; key values stay legible at
  timeline thumbnail size (large display type, strong value/label contrast).
- Images posted to X need alt text; the card is designed so its message is still carried by the alt
  text and post copy.

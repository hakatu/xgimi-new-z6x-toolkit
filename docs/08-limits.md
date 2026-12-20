# 08 — Limits: what this projector cannot do

Everything below was tested on the unit, not inferred. Knowing these saves hours.

## DRM: no Netflix, no Apple TV+

The New Z6X has **no Widevine L1**. Netflix installs but refuses to play (the mobile build throws a
`-121` device error; the TV build is not offered at all), and Apple TV+ content is DRM-protected and
will not play either.

This is not an Android version problem. Two things are missing, and neither can be added by software:

- **Widevine keys** live in the SoC's TrustZone and are provisioned per device at the factory,
  together with Google. If the OEM did not provision them, no update can create them.
- **Netflix/Apple certification** is a per-model licence. The device must be on the service's list
  even when the hardware could technically decode it.

A newer Android build would not change either. This is exactly why a $25 certified stick works where
the projector does not: the stick was provisioned and certified at the factory.

**The fix is hardware:** an HDMI stick in the projector's input.

| Option | Why |
|---|---|
| **Onn Google TV 4K** (~$25) | cheapest certified Netflix/Apple TV/Disney+ box; 4K HDR |
| Fire TV Stick 4K | same idea, Amazon ecosystem |
| Chromecast with Google TV | same idea, Google ecosystem |

All three plug into HDMI, and the projector becomes a monitor. Keep this kit's launcher and Live TV
for the projector's own apps; switch to the stick's input for streaming services.

Do not expect a firmware update to fix this, and do not install "Netflix HD" APK mods — they do not
have keys either.

## YouTube

The Kodi YouTube add-on needs `inputstream.adaptive`, which does not load on this Android 8 build
(details in [06-kodi.md](06-kodi.md)). **TizenTube** works, including 1080p and SponsorBlock, and is
in the dock by default.

## Kodi binary add-ons

Anything that depends on a native playback component (`inputstream.adaptive`, and therefore most
DRM-free streaming add-ons that use it) is affected. Pure-Python add-ons — Red Bull TV, Internet
Archive, NASA, Arte, Composite — work fine.

## TiviMate free tier

One playlist, no URL editing, no EPG, no update scheduling. The local playlist server in
[07-live-tv.md](07-live-tv.md) makes the URL lock harmless. Premium is a one-time purchase if you
want EPG and multiple lists; it is not required for basic live TV.

## Performance

The Z6X has **1680 MB RAM and no swap**. It is fine for one app at a time and unpleasant when two
heavy ones compete.

- Keep `reduced_motion: true` in the launcher (already set).
- Four columns, not six.
- Do not leave Kodi running in the background while TiviMate plays; force-stop the one you are not
  using.
- After the debloat, expect roughly 325–528 MB `Free RAM` with the launcher running (a live capture
  showed 528 MiB `dumpsys` Free RAM and 805 MiB `MemAvailable`; see [performance.md](performance.md)).
- Animation scales are set to 0.5 in developer options; that is deliberate.

## Power and sleep

- The projector sleeps aggressively and drops off Wi-Fi when idle. ADB and SSH die with it.
- **`adb reboot` powers the device off.** The bootloader does not auto power-on; press the power
  button. Never schedule a remote reboot and walk away.
- Wake-on-LAN/CEC auto-on is not reliable on this model; treat it as a manual device.

## Updates

An OTA will:

- overwrite `/vendor/etc/init/zz_root.rc` (our root SSH persistence hook and playlist server autostart);
- restore `prop.default`;
- re-enable some of the 33 disabled packages;
- possibly change partition offsets used by the boot patch.

If you want the setup to stay put, keep `com.xgimi.xrmservice` disabled (it is in the debloat list)
and do not accept firmware updates. If you do update, re-run
[02-root.md](02-root.md) step 3 and [03-debloat.md](03-debloat.md).

## Things that are fine

For balance, these all work after the kit:

- HDMI input switching from the launcher (the `com.xgimi.action.hdmiPlayer` intent);
- the physical remote, including power and volume;
- Wi-Fi and the network pill;
- VLC, Spotify, TizenTube, Apple TV app (interface; playback needs DRM);
- 1080p HLS playback in TiviMate;
- casting from a phone (the receiver app is untouched by the debloat list).

## What we deliberately did not do

- No DRM circumvention, no Widevine spoofing, no "Netflix fix" modules.
- No torrent/scraper add-ons (Torrentio, Elementum and friends) — they distribute copyrighted
  material, and this kit is meant to be shareable.
- No custom ROM. The DRM keys would still be missing, and the risk of a brick is real.

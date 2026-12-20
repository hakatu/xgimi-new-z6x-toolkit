# share-card — source for `screenshots/performance-after-cleaning.png`

`card.html` is the 1920×1080 (16:9) source of the share card. Its rules live in
[`../../DESIGN.md`](../../DESIGN.md) and [`../../PRODUCT.md`](../../PRODUCT.md); the copy's numbers
come from [`../../docs/performance.md`](../../docs/performance.md).

- Typeface: `launcher/app/src/main/res/font/outfit.ttf` (Outfit, SIL OFL) plus Cascadia Mono or
  Consolas for device facts and sources.
- Photo: `screenshots/home.jpg` (the home Wi-Fi SSID is redacted in the file).
- Detector: `npx impeccable detect scripts/share-card/card.html` — expects 0 findings.

Render from the repo root on Windows (finds Chrome or Edge):

```powershell
.\scripts\share-card\render.ps1
```

Or directly with any Chromium browser:

```bash
chrome --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=1 \
  --window-size=1920,1080 --screenshot=screenshots/performance-after-cleaning.png \
  "file:///absolute/path/to/scripts/share-card/card.html"
```

If you change a figure, update `docs/performance.md`, `README.md` and `DESIGN.md` at the same time so
the card, docs and design record stay in agreement.

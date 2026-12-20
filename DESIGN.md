---
name: XGIMI New Z6X Toolkit
description: Share card and repo imagery for the XGIMI New Z6X clean & debloat toolkit
colors:
  night: "#0B0B0D"
  paper: "#F4F0E6"
  sand: "#C7C2B7"
  ash: "#9397A0"
  dune-amber: "#F0A35C"
  after-teal: "#58D6C2"
typography:
  display:
    fontFamily: "Outfit, sans-serif"
    fontSize: "116px"
    fontWeight: 250
    lineHeight: 0.98
    letterSpacing: "-0.02em"
  value:
    fontFamily: "Outfit, sans-serif"
    fontSize: "46px"
    fontWeight: 500
    lineHeight: 1.05
  body:
    fontFamily: "Outfit, sans-serif"
    fontSize: "30px"
    fontWeight: 400
    lineHeight: 1.42
  note:
    fontFamily: "Outfit, sans-serif"
    fontSize: "24px"
    fontWeight: 400
    lineHeight: 1.45
  label:
    fontFamily: "Cascadia Mono, Consolas, monospace"
    fontSize: "18px"
    fontWeight: 400
    lineHeight: 1.3
    letterSpacing: "0.01em"
  meta:
    fontFamily: "Cascadia Mono, Consolas, monospace"
    fontSize: "20px"
    fontWeight: 400
    lineHeight: 1.35
    letterSpacing: "0.04em"
spacing:
  margin: "96px"
  gap: "64px"
  row: "79px"
  rule: "1px"
rounded:
  none: "0px"
---

# Design System: XGIMI New Z6X Toolkit

## Overview

**Creative North Star: "The Projection Room Slate"**

The imagery behaves like a slate left on the seat after a screening: one real frame from the
projector (the CleanYourTV home screen with its Dune still and dock), and beside it a spec ledger
with the measured numbers. Warm near-black field, paper-white Outfit Light display type, sand and
ash for secondary reading, Dune amber reserved for identity lines and the "after" value.

Rejected visual worlds: SaaS dashboard cards, four equal metric tiles, progress bars, rounded
panels, gradient text, glossy glass, fake device frames, and system-font "tech" costume.

**Key Characteristics:**
- Near-black, warm field (`#0B0B0D`) with one faint amber light spill behind the photo.
- Real device screenshot at its native 16:9 crop; the only shadow is a soft drop under the still.
- Oversized light display headline on the left; measurements in a hairline-ruled ledger, not cards.
- Monospace only where it does a job: device identity, source commands, capture timestamp, URL.
- Square corners throughout; the only rounded shapes are the UI inside the screenshot.

## Colors

One dark field, warm paper text, a single amber accent, and a single teal reserved for the "after"
state in the before/after ledger row.

### Primary
- **Dune Amber** (`#F0A35C`): device identity line, the arrow and "after" value in the boot-memory
  row, and the URL in the footer. Never used as a background fill.
- **After Teal** (`#58D6C2`): the single "after" figure (`325 MB`) in the boot-memory row only.

### Neutral
- **Night** (`#0B0B0D`): canvas field.
- **Paper** (`#F4F0E6`): display headline, values, primary reading text.
- **Sand** (`#C7C2B7`): body copy and verified notes.
- **Ash** (`#9397A0`): sources, captions, footer metadata. Use only on Night; never smaller than 18 px
  in the 1920×1080 source.

## Typography

**Display / Body / Label-Mono Fonts:** Outfit (variable, bundled with the launcher source at
`launcher/app/src/main/res/font/outfit.ttf`, SIL OFL) for everything human; Cascadia Mono / Consolas
for device facts, sources, captions, and timestamps.

### Hierarchy
- **Display** (weight 250, 116 px, line-height 0.98, tracking -0.02em, two lines): "Clean home. /
  Real numbers." The only oversized element.
- **Value** (weight 500, 46 px, tabular numerals): measured values in the ledger; right-aligned.
- **Body** (weight 400, 30 px, line-height 1.42): one short deck under the headline; max 3 lines.
- **Note** (weight 400, 24 px, line-height 1.45): verified lines and the honest DRM footnote.
- **Meta / Label** (mono, 20 px, tracking 0.04em for the single identity strip): ledger sources and
  captions at 18–19 px Ash, 0.01em tracking.

## Layout

1920×1080 canvas. 96 px outer margins. Two columns: 800 px editorial column on the left, 64 px gap,
864 px media column on the right (starts at x = 960, ends at 1824).

- Left: identity strip at y = 92; headline from y = 136; deck from y = 396; then the four-row ledger
  from y = 584 with 79 px rows separated by 1 px hairlines.
- Right: 864×462 photograph (16:9 source, bottom edge trimmed so no partial app tiles show)
  at y = 96 with a 1 px edge; caption under it; verified lines and the honest footnote sit between the
  caption and the footer.
- Footer: full-width hairline at y ≈ 992, URL left, capture metadata right, text baseline near
  y = 1030.

## Elevation & Depth

Flat editorial surface. The photograph carries one soft structural shadow
(`0 36px 70px rgba(11, 11, 13, 0.72)`) to lift it off the field, plus a 1 px `rgba(244, 240, 230, 0.12)`
edge. A single low-opacity amber radial spill (`rgba(240, 163, 92, 0.085)`) sits behind the photo.
No glow, glass, or gradient behind text or data.

## Shapes

Square corners on every element (0 px radius). Hairline rules (`1px solid rgba(244, 240, 230, 0.14)`)
do the grouping work. No pills, chips, badges, cards, or accent strips.

## Components

- **Photo still:** `screenshots/home.jpg`, native 16:9 source cropped at the bottom edge,
  square corners, 1 px edge, soft drop shadow. Alt text names the visible content (Dune wallpaper,
  clock, dock apps).
- **Spec ledger:** four rows, each `label + source` on the left and a right-aligned value. Hairline
  above each row, plus a closing hairline. No boxes, no fills.
- **Identity strip:** one mono line: `XGIMI NEW Z6X · XH25L · ANDROID 8.0.0 · v12.7.115` in Dune Amber.
- **Footer:** hairline, repo URL in amber on the left, live capture timestamp in Ash on the right.
- **Honest footnote:** one sentence on DRM limits in Sand directly under the verified lines; it is
  not hidden in small print.

## Do's and Don'ts

- **Do** keep all four live figures tied to their source (`/proc/meminfo`, `dumpsys meminfo`,
  `pm list packages -d`, boot before/after test).
- **Do** keep the headline two lines; if the deck wraps past three lines, shorten the deck.
- **Do** redact personal network names in any screenshot used in the repo or on social.
- **Don't** reintroduce dashboard cards, progress bars, pill chips, or the old four-metric grid.
- **Don't** use amber or teal as large fills; they are ink, not backgrounds.
- **Don't** rotate the card's copy into claims that are not in `docs/performance.md` or `PRODUCT.md`.
- **Don't** let the photo sit on a bright wallpaper; the current Dune still is dark by design.

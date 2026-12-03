# DESIGN.md: Fieldkey "Quiet fern" (v4)

**Precedence [P5-13]:** `DESIGN_ETHOS.md` > `design-brief.md` (plan folder, constraints C-1..C-24) > this file > `design-tokens.json`. This file describes components; where it disagrees with the brief, the brief wins and this file gets fixed.

Visual system summary for impeccable and the `/design-*` pipeline. Values: `design-tokens.json` (OKLCH + hex fallback). Decisions, contrast table, v1 → v4 history: `.impeccable.md`. Specimen: `docs/packet/design-language.html`. Industry study: `docs/packet/research-industry-taste.md`.

## Direction

Calm, relaxing, spacious, and recognizably in the family of native-plant and conservation products (Native Plant Trust, iNaturalist, Xerces, NPS, Wildflower Center). Warm off-white paper, soft ink, one muted fern green that marks the action, pale fern plates behind the drawings, lots of room. v4 answers the owner on v3: "wrong green shade, too busy, should feel relaxing, spacious, and have similar tastes to the industry it fits into". Owner taste overrides impeccable's category-reflex rule for this project: looking like the family is the goal.

## Color strategy: Restrained

One green, used for the choose icon on each lead card, links, the path, drawing linework and the switch. Pale fern tint for drawing plates and the likely chip. Everything else is paper and ink. Goldenrod only for "From your photo". No green bands, no green rules.

| Token | Light | Dark | Use |
|---|---|---|---|
| bg | #F9FAF4 | #141815 | page paper |
| surface | #FEFEFB | #1B211C | lead cards, sheets |
| surface-sunken | #F1F4EC | #0F130F | banners, wells |
| text / text-muted / text-subtle | #212923 / #494F47 / #696E65 | #EAECE6 / #BBBFB7 / #969A92 | ink |
| primary (fern A) / on-primary | #315E3E / #F9FBF4 | #9ACCA6 / #111A12 | Choose button fill + label (7.2 / 9.8:1) |
| primary-strong (fern ink) | #1F4A2D | #A4DAB1 | links, icons, linework (9.6 / 11.3:1) |
| primary-tint (plate) | #E1F4E5 | #203325 | drawing plates, likely chip |
| accent / on-accent | #F8EBC2 / #593C08 | #493B1C / #F4E4B8 | "From your photo" chip (8.5 / 8.6:1) |
| border / border-strong | #E0E2DB / #83887F | #2F3530 / #6D746C | card edges / control outlines (3.5 / 3.7:1) |

Green candidates shown to the owner (all oklch L 0.44, C 0.072): **A Fern #315E3E (recommended, live)**, B Eucalyptus #1E5F4E, C Moss #475A2D. Swapping is a token change in `color.candidates`.

## Typography

Atkinson Hyperlegible Next for everything you read and tap; Literata (book serif, weight 450-500) for titles only. Both SIL OFL, Google Fonts, bundled on iOS. Atkinson Mono dropped. Phone: lead 18/1.5, plain 17, button 17 semibold, caption 15, couplet title 24 serif. Desktop (team console now; public web keying Later, D-32): lead 19/1.6, title 32 serif, display 36 serif. Lead measure ≤ 62ch.

## Elevation and shape

Soft cards (1px `border` edge + a barely-there two-layer shadow in light), radius 16 phone / 24 desktop; drawing plates 12-16; buttons and chips are pills. No ink rules, no grids, no tape shapes, no gradients.

## Components

- **Couplet step, compact (< 600px container).** Top row: back chevron (icon) + quiet path of plant names (e.g. Asteraceae › *Solidago*, tap to open the full path) + More (⋯); offline icon only when the download is stale; no couplet number, no "of N" count, no "Beta". A tiny marker icon by the title: person-check = read by a person, cpu-check = checked by machine (accessible labels). Serif title (the plant question); one-line ask only if it helps. Two lead cards: lead text full width + 72 × 64 drawing on a pale fern plate (tap to enlarge, never chooses). The whole card chooses (fern check/arrow icon); glossary terms have their own ≥48pt hit areas that never choose; a quiet undo toast follows each choice. "I can't tell" / "Neither fits" as quiet text buttons. More holds Photo help, Plain words, This step looks wrong. (Suggest a fix is team-only and lives in the team web console; the iOS app has no sign-in, D-32.) Unverified groups show one quiet national-fallback notice (globe icon + one line). Both leads end above the pinned bar at 375 × 812.
- **Couplet step, regular** (iPad; the desktop web keying layout is Later, D-32). Top row: back + breadcrumb of plant names + More; offline icon only when stale; marker icon by the 32 serif title; two cards side by side (190px drawing plate on top, lead text; whole card chooses, terms and drawings excepted); undo toast after choosing; quiet text buttons below.
- **Glossary.** Phone: bottom sheet, 24 top radius, visible Close, light scrim. Desktop web: opens in place under the paragraph (Later, D-32).
- **Chips.** Status: soft wash + icon + word. Likely: pale fern pill + filled circle. Possible: dashed outline + half circle. From your photo: camera icon on the suggested lead (goldenrod), no text.
- **Buttons.** Primary = fern pill, near-white label (use only where a text label is needed per DESIGN_ETHOS.md; otherwise an icon). Secondary = 1px `border-strong` outline. Quiet = text only. All ≥ 48pt.

## Motion

Ceiling 200ms, ease-out only (out-quint, out-expo, out-quart). Press = scale 0.98 at 140ms. Switch/chip 160ms. Choose: other lead to 40%, next couplet fades in from 6px, 200ms. Sheet 200 in / 160 out. Keyboard focus 0ms. Hover only on fine pointers. Reduced motion: nothing moves; color/opacity at 120ms.

## Ethos
See DESIGN_ETHOS.md (owner rule): text only where an icon cannot convey it, or it is human-readable information about the plant. Everything else is an icon or is cut.

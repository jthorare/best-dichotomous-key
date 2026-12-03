---
description: Design — DESIGN_ETHOS.md wins, tokens to CSS, the text rule, Quiet fern components, mockups and checks
globs:
  - "DESIGN_ETHOS.md"
  - "DESIGN.md"
  - "PRODUCT.md"
  - "design-tokens.json"
  - ".impeccable.md"
  - "planning/DESIGN_SYSTEM.md"
  - "**/*.razor"
  - "**/*.css"
  - "src/Fieldkey.Web.Host/wwwroot/**"
  - "mockups/**"
paths:
  - "DESIGN_ETHOS.md"
  - "DESIGN.md"
  - "PRODUCT.md"
  - "design-tokens.json"
  - ".impeccable.md"
  - "planning/DESIGN_SYSTEM.md"
  - "**/*.razor"
  - "**/*.css"
  - "src/Fieldkey.Web.Host/wwwroot/**"
  - "mockups/**"
alwaysApply: false
---

# Design Rules

## Precedence

**DESIGN_ETHOS.md > design-brief.md > DESIGN.md > design-tokens.json.** DESIGN.md describes components;
DESIGN_ETHOS.md decides what text is allowed on them. Read DESIGN_ETHOS.md before touching any screen.

## The text rule (DESIGN_ETHOS.md)

Text appears only when (1) no well-known icon conveys it, or (2) it is information about the plant (lead wording,
glossary, names, habitat, look-alikes, status). Everything else is an icon with an accessibility label, or cut.
No counts, ids, system state, or labels that restate the layout. No em dashes in UI copy.

## Tokens to code

- `design-tokens.json` is the only source of values. Web: CSS custom properties on `:root` in
  `src/Fieldkey.Web.Host/wwwroot/app.css`, dark values under `prefers-color-scheme: dark`. No hard-coded hex, px font
  sizes or radii in components: add a token first.
- Green: `primary #315E3E` (fern A) for the one filled action per lead, `primary-strong` for links/icons/linework,
  `primary-tint` for drawing plates. Goldenrod accent only for "from your photo".
- Type: Atkinson Hyperlegible Next (everything read or tapped), Literata 450-500 (titles only). Both SIL OFL,
  self-hosted in `wwwroot/fonts/` (no third-party font request).
- Motion ≤ 200 ms, ease-out only; `prefers-reduced-motion` stops movement; keyboard focus never animates.

## Accessibility and field use

- Lead text ≥ 7:1 contrast, body ≥ 17 px phone, targets ≥ 48 px, Dynamic Type / zoom never clamped.
- Status, likelihood and selection carry icon + shape + color, never color alone.
- Every icon-only control has an accessible name; every drawing has a `<title>` or `aria-label`.
- Both leads visible together at 375 × 812.

## Process

- New screen: `/design-mockup` (web or ios) -> owner approves -> `/design-implement` -> `/design-verify` against the
  approved baseline at 375 px and 1440 px, light and dark. iOS mockups live in `mockups/ios/`.
- A PR that changes a page includes screenshots and the DESIGN_ETHOS check (DESIGN_ETHOS.md "Check before shipping").
- Specimen and decisions: `docs/packet/design-language.html`, `.impeccable.md`, `planning/DESIGN_SYSTEM.md`.

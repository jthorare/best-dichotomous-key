# Design System

> Strategic design decisions and component catalog for this project.
> Token values live in `design-tokens.json`; brand personality in `.impeccable.md`; visual summary in `DESIGN.md`; product context in `PRODUCT.md`.
> Direction v4: **"Quiet fern"**: calm, spacious, in the family of native-plant and conservation products. Warm paper, soft ink, one muted fern green (#315E3E, candidate A of three) for the one action per lead. Owner taste overrides impeccable's category-reflex rule for this project (see `.impeccable.md`). Industry study: `docs/packet/research-industry-taste.md`.

## Design Principles

- Calm over clever: generous space, few labels, soft cards; cut a label before adding one.
- In the family: muted deep green, pale sage plates, warm paper, humanist sans + book-serif titles, like the reference sites, without copying any one of them.
- One green action per lead: the fern Choose pill. Everything else is quiet text or a thin outline.
- Two leads, one glance: both leads and both Choose buttons in a 375 × 812 phone view at default text size (C-1); thumbnail lives in the action row so text gets the full width.
- Picture beside the words: every lead that names a visible feature carries a drawing on a pale fern plate; tap to enlarge.
- Terms explain themselves in place: sheet on phone, inline on desktop, never navigation (C-2).
- Always a next move: "I can't tell" and "Neither fits" pinned, quiet.
- Honest about certainty: likely / possible / From your photo, never a bare percentage.
- Never color alone: status, likelihood, diff, selection carry icon + word + shape (C-9, C-10).
- Field-ready: text 14:1, lead ≥ 7:1, 48pt targets, lead 18pt on phone, Dynamic Type never clamped, dark mode for dawn and dusk.
- Soft motion: ≤ 200ms, ease-out only, Reduce Motion honored, keyboard never animated.

## Component Catalog

| Component | Status | Notes |
|-----------|--------|-------|
| Couplet step (compact + regular) | Specified in specimen | Container query at 600px; compact = text-first card, action row with Choose + count + 72 × 64 plate, pinned quiet bar |
| Green picker (A / B / C) | Specimen only | Owner decision; tokens in `color.candidates` |
| Path | Specified in specimen | Phone: back link to the previous step; desktop: quiet breadcrumb. Rewind behavior per C-12, visuals to be redrawn in v4 style |
| Glossary sheet (phone) / in-place (desktop) | Specified in specimen | Close button + drag; focus returns to term |
| Status chips | Specified in specimen | Native / Non-native / Invasive / Protected, pill, icon + word |
| Likelihood chips | Specified in specimen | likely / possible / From your photo |
| Buttons (primary fern pill, secondary outline, quiet text) | Specified in specimen | ≥ 48pt |
| Offline banner | Specified in specimen | C-8 |
| Filter chips, ways-forward sheet, stale-region banner | Not yet in v4 style | Redraw from v3 behavior with v4 tokens |
| Everything else in the brief's scope | Not yet | Populated via /design-mockup and /design-implement |

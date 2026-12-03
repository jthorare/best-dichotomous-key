# Fieldkey design ethos

The app should be as clean and simple as possible. The plant is the subject; the interface gets out of the way.

## Precedence

When docs disagree: **DESIGN_ETHOS.md > design-brief.md > DESIGN.md > design-tokens.json**. DESIGN.md describes components; this file decides what text is allowed on them.

## The text rule

Text appears on screen only when one of these is true:

1. **An icon cannot convey it.** If a well-known icon says it (back, offline, camera, close, more, download, settings), use the icon with an accessibility label and no visible text.
2. **It is human-readable information the person cares about for the plant.** Lead wording, glossary definitions, species names, the "confirm it" features, habitat, look-alikes, where it grows, its status (native, invasive, protected).

Everything else is cut: system state, counts, IDs, labels that restate what's obvious, instructions the layout already makes clear.

| Instead of | Do |
|---|---|
| "Offline" text badge | offline icon (accessible label "Offline") |
| "Couplet 4 of 11 · 19 spp left · Northeast" | nothing, or a quiet progress mark; the region is already chosen |
| "Choose 4a" button label | the whole lead card is the tap target (fern check/arrow icon marks it, accessible label "Choose 4a"); glossary terms inside have their own ≥48pt hit areas that never choose; drawings enlarge and never choose; after choosing, a quiet undo toast (icon) appears for a few seconds |
| "I can't tell" / "Neither fits" | **keep as words**: no icon conveys them (D-15) |
| "From your photo" chip | camera icon on the suggested lead |
| "Plain words" toggle label | one icon toggle (accessible label "Plain words") |
| "Key generated from Gray's Manual (1908) · reviewed by New England team, Oct 2027" on every screen | one info icon on the species page that opens it |
| "3 species" under each lead | keep only if it helps the choice; otherwise drop |
| Lead text, species name, "leaves opposite", "found in wet meadows" | **keep**: this is plant information |

## Principles

- **One thing per screen.** Each screen answers one question (Which lead? What is this word? Is this my plant?).
- **Plant first.** Drawings and photos carry the screen; chrome is quiet and sparse.
- **Space is a feature.** Generous margins and line height; when in doubt, remove rather than shrink.
- **One action per lead.** No secondary buttons competing with the choice.
- **Icons need labels for assistive tech, not for sight.** Every icon-only control has an accessibility label and a ≥48pt target, and has a visible text alternative only when testing shows the icon is misread.
- **Status needs icon + color, never color alone**, but no extra words unless they're about the plant.
- **Calm, familiar, in-family** with native-plant and conservation products (see DESIGN.md "Quiet fern").

## Check before shipping a screen

- Can any visible word be replaced by a standard icon? Replace it.
- Is any visible word not about the plant and not replaceable by an icon? Delete it.
- Is there more than one primary action? Remove one.
- Would someone with gloves, in sun, find the choice in under 2 seconds?

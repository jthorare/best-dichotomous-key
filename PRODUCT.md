---
register: product
---

# Fieldkey

Free, nonprofit, national US dichotomous plant key. A native iOS app (SwiftUI) is the public product, iOS only for now (D-32); a team-only web console handles team editing and the review queue. Public web keying (desktop keying, species pages, web photo help) is Later (D-32). Working name.

## Users

The Go Botany dkey crowd: native-plant society members, master naturalists, botany students and teachers, land stewards and restoration crews, serious native gardeners. Mostly adults, some school use. Nobody signs in to key or use photo help, and Fieldkey keeps nothing about them (D-29); the iOS app has no accounts at all, and only regional team members sign in, on the team web console (D-32). Photo help runs on the phone, so the photo and its location never leave it (D-30, D-32). They already read keys and own a hand lens. They are not beginners to be cheered along, and they are not botanists who need no help: they are careful people who want to get a name right and know why.

### The scene

A land steward kneeling at a roadside ditch at noon in July, sun straight overhead, polarized sunglasses and work gloves on, phone in one hand tilted against the glare, a goldenrod stem in the other, one bar of signal or none. That scene sets the rules: light theme by default because a bright screen beats glare; near-black ink on near-white so contrast survives sun and sunglasses; meaning never carried by pale tints or hairlines; big targets for gloved thumbs; both choices on one screen because scrolling one-handed with a stem in the other hand is how people lose their place. Dark mode exists for dawn and dusk surveys, not for looks.

## Product purpose

Get a person from "what is this plant?" to a confirmed name through a couplet key, in the field, offline, with the reasoning visible. The couplet step is 90% of the time in the product. Photo help is an on-ramp that ends in the key, never a verdict.

## Brand and tone

Three words: **patient, exact, calm**.

**Visual taste (owner, v4):** "it should feel relaxing, spacious, and have similar tastes to the industry it fits into." Fieldkey should look like it belongs with Native Plant Trust / Go Botany, iNaturalist, Xerces, NPS and the Wildflower Center. **Owner taste overrides impeccable's category-reflex rule for this project:** being recognizably in the native-plant / conservation family is the goal, not something to avoid. See `docs/packet/research-industry-taste.md`.

A botanist who has done this a thousand times and doesn't mind doing it with you. Plain sentences. Uses the real term, then explains it in place. Never cute, never cheers. Never hides uncertainty: photo results say "likely" / "possible". Copy names the feature, not the feeling: "Look at where the leaves attach to the stem", not "Let's explore leaves!". No em dashes in UI copy.

## Anti-references

- Consumer photo-ID apps (PictureThis and kin): one confident answer, upsell banners, glossy gradients.
- Gamified nature apps: badges, streaks, confetti, challenges.
- Bright lime or neon green (v3's #75D96B was "the wrong green shade"), and muddy army green. The green is a muted fern.
- Busy spec-sheet UI (v3 was "too busy"): mono data labels, measuring-board grids, tape flags, ink rules everywhere.
- Dark, heavy chrome: graphite or navy fills and dark bars (v2 was "too dark"). Light, airy paper.
- Coffee-table botanical editorial: engraved plates and swashy serifs that look precious and wash out in sun.
- Generic SaaS: mint #10B981, heavy drop shadows, gradient buttons.
- Book text pasted onto a web page (Go Botany dkey today, FNA): no pictures, undefined terms, one lead under the fold.

## Strategic principles

1. Two leads, one glance: both leads visible together on a 375pt phone at default text size.
2. Picture beside the words: every lead that names a visible feature carries a picture of it.
3. Terms explain themselves in place (sheet or popover, never navigation).
4. Always a next move: "I can't tell" and "Neither fits" on every couplet, quiet but reachable.
5. Respect the expert: original key wording always shown; plain language is an add-on line.
6. Never color alone: status, likelihood, diff and selection carry icon + word + shape.
7. Field-ready: AAA lead text, 48pt targets, body ≥ 17pt on phone, Dynamic Type never clamped, motion ≤ 200ms.
8. Calm over clever: generous space, one green action per lead, few labels; cut a label before adding one.

Full constraints: `~/.agentic-workflow/jthorare-best-dichotomous-key/plans/2026-11-05-national-dkey-redesign/design-brief.md` (C-1 to C-16).

## Ethos
See DESIGN_ETHOS.md (owner rule): text only where an icon cannot convey it, or it is human-readable information about the plant. Everything else is an icon or is cut.

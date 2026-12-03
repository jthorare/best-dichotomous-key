# Industry taste study: native-plant and conservation products

For Fieldkey design language v4. Captured 2026-11-05 with a Playwright pass over each home page at 1280 px (computed colors weighted by painted area, text colors and font families by count, plus a screenshot). The `design-analyze-web` skill's Dembrandt step failed on this machine (`--out` is not a valid flag in the installed version), so the numbers below come from that script. Screenshots and the script: the session scratchpad (not kept in the repo).

## What each one does

| Site | Greens (hex) | Neutrals | Type | Density / whitespace | Photos |
|---|---|---|---|---|---|
| Native Plant Trust (nativeplanttrust.org) | deep teal-green #05484B (bands), #016F5F, lime highlight #D2F167 for one CTA | cream #FCFFF2, celery #EDF5DB | Basetica (humanist grotesk) + Newsreader serif for quotes / italics | Big hero, one message per screen | Full-bleed landscape under a dark scrim |
| Go Botany dkey (gobotany.nativeplanttrust.org) | soft leaf fill #BEDC8F for each lead box, text green #27610A, teal #016F5F nav | celery paper #EDF5DB, white | system-ui 14px, Basetica logo | Dense: small text, rust #BB582A pill buttons, no pictures on the key | None on the key |
| iNaturalist (inaturalist.org) | leaf #74AC00 (logo, one button), sage band #EBF2E1, #D5E2C3 | white, gray text #454545 | Lato + Libre Baskerville headings | Very airy; centred copy, generous section padding | One big hero photo, rest is icons |
| Lady Bird Johnson Wildflower Center (wildflower.org) | olive-lime #B2C93E header, olive #899E2F, #60721D | white, warm brown #382F2D | Open Sans, Helvetica Neue | Airy, image-led | Large photo cards |
| Xerces Society (xerces.org) | deep green #005B2A / #00382E, teal #007079, pale sage #D5E9DB | white, warm off-white #F5F6EE, #333 text | Open Sans + Raleway headings | Lots of white, thin rules | Wide editorial photos |
| National Park Service (nps.gov) | sage-forest #446443 (buttons, both filled and outlined) | white, #F0F0F0, #1B1B1B | Inter | Moderate; black hero band | Full-bleed hero, photo cards |
| Audubon (audubon.org) | almost none; deep navy #171D2C chrome, gold #FEAB01 CTA | cream #FFF9F0 | Gotham Narrow + Abril Text serif | Heavy dark sections | Hero bird photography |
| Merlin Bird ID (merlin.allaboutbirds.org) | blocked the headless browser (served unstyled HTML). From memory, not measured: white pages, black app chrome, photos do the work | | | | |

## What they share (and why they feel calm)

1. **One green, muted and fairly deep, used for action and identity**, not as a fill everywhere. #446443, #005B2A, #016F5F, #05484B sit around oklch L 0.35-0.45 with low-to-medium chroma. Nobody uses a bright lime as the main color; lime / olive-lime shows up only as a small highlight (NPT, Wildflower Center).
2. **Pale sage washes for bands and plates**: #EDF5DB, #EBF2E1, #D5E9DB, #D5E2C3. Very low chroma, very light.
3. **Warm or neutral paper**, never pure cold white everywhere: #FCFFF2, #F5F6EE, #FFF9F0.
4. **A humanist sans for reading** (Open Sans, Lato, Gotham, Basetica, Inter) and, in three of seven, **a book serif for headings** (Newsreader, Libre Baskerville, Abril Text). No mono, no data-sheet labels.
5. **Whitespace is the main tool.** Section padding of 64-120 px, one message per block, thin or no rules.
6. **Photos or drawings get room**: full-bleed or big cards; text is never set over them without a scrim.
7. **A warm earthy second color** appears once if at all: rust #BB582A / #BB501F, gold #FEAB01.
8. Go Botany's dkey is the outlier: dense, small type, no pictures. It's what our users know, and the thing we are improving on.

## What Fieldkey takes (without copying any one brand)

- Green: a muted fern between NPT's teal and NPS's sage. Candidates: A Fern #315E3E (recommended), B Eucalyptus #1E5F4E, C Moss #475A2D; all oklch L 0.44, C 0.072, hue 152 / 172 / 128. Used for the one action per lead, links and drawings. Not NPT's #016F5F, not NPS's #446443.
- Paper #F9FAF4 (warm off-white), white-ish cards #FEFEFB, pale fern plates #E1F4E5 behind drawings.
- Atkinson Hyperlegible Next stays for reading (legibility in glare beats Open Sans / Lato for this job); Literata (OFL, Google Fonts) added for titles only, in the family's serif-heading habit, and a different face from Newsreader / Libre Baskerville. Atkinson Mono dropped.
- Spacing and rounding from the family: 12-24 px card radii, pill buttons, 64-88 px section rhythm on the web.
- Goldenrod stays as the one warm note, only for "From your photo".

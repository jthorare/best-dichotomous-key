# Go Botany dichotomous key: research notes

## TL;DR
1. The Go Botany dkey is *Flora Novae Angliae* (Haines 2011) put on the web: 10 groups -> 185 families -> genera -> about 3,500 taxa. Each key is one long page of nested couplets.
2. A lead is one line of technical text, with inline `[Fig. N]` drawings and terms that a script probably turns into glossary tooltips. Each lead ends in "CHOOSE THIS LEAD" (a jump link to the next couplet on the same page) or "Choose this species".
3. It is clunky in five ways: no visible path or back step, nesting up to about 9 levels deep, every option shown at once ("Show All Couplets"), no photo next to each lead, and no idea of region. Genus keys like *Solidago* have 28 couplets.
4. The Simple Key (about 1,200 species) and the Full Key (3,500) are photo-and-filter keys where you answer questions in any order. The dkey is the "experienced botanists" mode, and the three barely link to each other.
5. Each species page has photos by plant part, a facts paragraph, habitat, a New England county map and a North America map, a table of traits, wetland indicator, status by state, its own couplet, "Sometimes confused with", and a PlantShare prompt.

## 1. How the dkey is built
**Page levels** (from the breadcrumbs):
- `/dkey/` -> 10 Major Groups (`/dkey/group-1/` … `group-10/`), which split on spores vs seeds, monocot, woody + leaf arrangement, ovary position and flower symmetry ([dkey home](https://gobotany.nativeplanttrust.org/dkey/))
- -> family (`/dkey/equisetaceae/`) -> sometimes a family subgroup (`Asteraceae Group 4`) -> genus (`/dkey/solidago/`) -> species page `/species/solidago/nemoralis/?key=dichotomous#dkey`
- *Carex* gets an extra level: `/dkey/carex/` splits into `/dkey/carex-group-1…7/`, with a "Jump to a Carex section" menu ([Carex](https://gobotany.nativeplanttrust.org/dkey/carex/))
- Every page has "Jump to" menus for group, family, genus and Carex section

**One couplet** (from the [Solidago](https://gobotany.nativeplanttrust.org/dkey/solidago/) HTML):
- Each pair is a `ul.couplet#cN` with two `div.lead` entries. Each lead has a letter (`1a.`), one sentence of text, and inline `[Fig. 452]` links to `newfs.s3.amazonaws.com/dkey-figures/figure-452.png`, each with a caption.
- Each lead has buttons. "See list of 14 species in 1a" opens a JS pop-up built from a `data-taxa` JSON array (its href is `.`). Then either "CHOOSE THIS LEAD" (`#c2`) or "Choose this species" plus an italic name button.
- Example leads: "Aerial stems monomorphic, unbranched, persisting more than one year (i.e., evergreen)" ([Equisetaceae](https://gobotany.nativeplanttrust.org/dkey/equisetaceae/)) and "Leaf blades triple-veined (i.e., with 3 conspicuous, parallel veins—a midrib and 2 evident and prolonged, lateral veins)" (Solidago 9a)
- Glossary: the breadcrumbs carry `class="nogloss"`. **Guess:** a script wraps glossary terms in the lead text in tooltips. Checking in a browser would prove it. The glossary itself is A–Z pages (`/glossary/a/`, 73 entries under A), many with GIF drawings ([glossary](https://gobotany.nativeplanttrust.org/glossary/))
- *Flora Novae Angliae* notes (hybrids, references) go above the couplets.

**Source and upkeep:** "based on … *Flora Novae Angliae*" (Haines 2011) ([help/dkey](https://gobotany.nativeplanttrust.org/help/dkey/)). Pages, leads, figures and hybrids are Django admin records, edited in a "D. Key Editor". An hourly `sync.py` rebuilds the caches ([DKEY.md](https://github.com/newfs/gobotany-app/blob/master/docs/DKEY.md)).

**What's clunky** (all seen on live pages):
- **The whole tree is on one page.** *Solidago* has 28 couplets and 56 leads nested about 9 deep (1b->16b->20b->…->28). "CHOOSE THIS LEAD" only scrolls to an anchor, so you lose your place on a phone.
- **No path trail.** Nothing says "you picked 1b, 16b, 20b". Going back means scrolling or using the browser Back button. The breadcrumb only shows the page level (family/genus), not the leads you picked.
- **The key starts far down the page.** The group list, the family/genus/Carex menus and the long *Flora Novae Angliae* intro all come before couplet 1 ([Carex](https://gobotany.nativeplanttrust.org/dkey/carex/)).
- **Drawings are separate.** Figures are PNG pop-ups linked by number, and there is no photo for each lead. "Show photos of" picks one photo per taxon, not a photo of the trait in the lead.
- **The same taxon sits behind several leads.** That's on purpose, to catch variable plants, but you can't tell. *Solidago ulmifolia, uliginosa, leiocarpa* and *speciosa* each show up twice. Dennstaedtiaceae and Pteridaceae show up more than once in [Group 1](https://gobotany.nativeplanttrust.org/dkey/group-1/).
- **New England only.** There's no "show only taxa in my state" filter, though the species pages already have the per-state data.

## 2. The other modes
- **Simple Key:** about 1,200 common species. Pick a group, then a subgroup (each with "Key characteristics" and "Exceptions" plus a video), then answer questions while the set of thumbnails shrinks ([about](https://gobotany.nativeplanttrust.org/about/), [help/start](https://gobotany.nativeplanttrust.org/help/start/)).
- **Full Key:** the same interface over all 3,500 taxa. It starts at the same 6 groups (Woody, Aquatic, Grass-like, Orchids, Ferns, Other) and has a "Map to groups" shortcut ([full](https://gobotany.nativeplanttrust.org/full/)). Its help page just says it "works like the Simple Key only with more plants" ([help](https://gobotany.nativeplanttrust.org/help/)).
- **How they connect:** loosely. The Simple and Full Key groups (6 of them) don't line up with the dkey groups (10). Species pages remember which key you came from (`?key=dichotomous`), but nothing lets you move a half-finished ID from one key to another.

## 3. Users
- Stated audience: "students and informal learners age 15 and older, from beginners to professionals", plus educators ([about](https://gobotany.nativeplanttrust.org/about/)). The dkey is labeled "designed for experienced botanists" ([help/dkey](https://gobotany.nativeplanttrust.org/help/dkey/)).
- Usage: the only number I found is "over 1.5 million page views" since the 2012 launch, from the grant record ([grantome](https://grantome.com/grant/NSF/DRL-0840186)). There's no current traffic data. An NSF Year 3 evaluation ([informalscience](https://archive.informalscience.org/go-botany-integrated-tools-advance-botanical-learning-year-3-evaluation-report)) found the Simple Key engaging for amateurs. I couldn't open that page (connection refused).
- Reading level: **guess**, about college or technical level. The hard part is the vocabulary (capitulescence, secund, cypsela, apiculus), not long sentences. Leads are usually one sentence with "i.e." explanations.
- What serious amateurs value (**guess** from how keys are usually written, not from Go Botany user research): leads that make the same comparison side by side, measurements with units, a drawing or photo of the trait for each lead, a visible path with one-tap backtracking, a "not sure, show both" option, notes on traits that only show in some seasons (fruit, flowers), and the authority of the printed flora's wording.

## 4. Species page content
From [*Equisetum hyemale*](https://gobotany.nativeplanttrust.org/species/equisetum/hyemale/?key=dichotomous):
- Name with authority, common name, synonyms, subspecies/variety
- About 10 photos grouped by plant part (form, leaves/nodes, cones, cross-section), each credited
- Facts paragraph and habitat
- BONAP maps: New England by county (native/non-native) and North America
- Traits table (short list plus expandable full list) with mm ranges, counts and colors
- Wetland indicator (FAC), state presence (6 states), conservation rank by state (S2 RI, S5 MA) or invasive status
- Its *Flora Novae Angliae* couplet with hybrid notes, "Sometimes confused with" (*E. variegatum*: 3–12 vs 14–50 ridges), and a PlantShare sighting prompt

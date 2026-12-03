# Open-licensed regional data per region (D-24)

_2026-11-06, pass 5. Research only. Feeds TASK-34 (open-licensed import, PR 26), TASK-20 (fallback trait assignment from PD floras: JEV typed classification + Claude quotes / numerics), the throughput model in TASKS.md (φ multiplier `m` and uncovered taxa `U` per region) and TASK-19 (which measures the real coverage first)._

Labels: **[V-file]** = already in `research/data-sources.md` or `research/open-key-sources.md`; **[V-web]** = checked for this note (source linked); **GUESS** = not sourced, with what would prove it. Every coverage number in this note is GUESS unless marked otherwise.

## TL;DR
1. Open regional data gives **checklists + presence almost everywhere** and **character data in only a few places**. The Symbiota portals are mostly specimen databases. Their character data lives in the "Identify" key module, which is not switched on in every portal [V-web] and which is richest in SEINet for Arizona / New Mexico (GUESS).
2. National open character sources are thin: USDA PLANTS characteristics cover about 2,500 species with ~100 characteristics each, most of them agronomic, not key characters [V-web]; FNA vol. 10 (454 spp., reported CC BY) [V-file]; PhytoKeys revisions genus by genus (CC BY) [V-file]; TRY open subset (CC BY, mostly quantitative ecology traits) [V-file].
3. So the fallback from PD floras (JEV classifies the typed trait values, Claude finds the quote and does numeric traits) still fills **most cells in most regions**: about 90 % of matrix cells in the East, ~70-75 % in the Southwest (GUESS). Open data's real win is the **Southwest** and fewer `single_source` flags on common widespread taxa, not Hawaii or Alaska.
4. Hawaii and central / west Texas stay the gap: no open character set and no usable PD flora for many taxa, so reviewers fill cells from specimens / photos (`U` in the model: Hawaii ~400 taxa, Texas ~250, GUESS).
5. **Check before import:** some SEINet / Symbiota character rows may be keyed in from copyrighted floras (e.g. *Arizona Flora*, Jepson eFlora, *Vascular Plants of Arizona* treatments). A CC0 / CC BY label on the portal doesn't clear the underlying text if the rows copy it. TASK-34 gates every Symbiota character source on a provenance check (below).
6. Out, no permission asks (D-24): Go Botany, Flora of Virginia, Minnesota Wildflowers, Jepson eFlora, Calflora's own descriptions, Wagner et al. *Flora of the Hawaiian Islands* website text, FNA volumes other than vol. 10.

## Datasets

| Dataset | Region(s) | What it gives | License | Character data? | Estimated taxa with ≥ 1 usable key character | Evidence |
|---|---|---|---|---|---|---|
| **SEINet** (swbiodiversity.org/seinet) | Southwest (AZ, NM core); some checklists for UT, CO, TX trans-Pecos | Specimens, checklists, "Identify" interactive keys | Per collection: CC0 / CC BY / CC BY-NC [V-file]; key-module data has no per-record license shown (GUESS: portal-level terms; ask the portal managers for the terms + a dump) | **Yes** for AZ / NM; categorical states only [V-web] | ~3,000-3,500 AZ / NM taxa, ~20-40 characters each in keyed groups (GUESS; prove with a key-module dump row count) | [Symbiota ID keys](https://docs.symbiota.org/User_Guide/Identification_Keys/) |
| **SERNEC** (sernecportal.org) | Southeast | Specimens (incl. images), checklists | Per collection CC0 / CC BY / CC BY-NC [V-file] | GUESS: key module off or near-empty | ~0 characters; checklist presence for most of the Southeast (GUESS) | data-sources.md |
| **Consortium of Pacific NW Herbaria** (pnwherbaria.org) | Pacific NW (WA, OR, ID, w. MT) | Specimens, checklists | Per collection (GUESS: mostly CC BY / CC BY-NC) | GUESS: none (the PNW keys people use are Hitchcock & Cronquist 2nd ed. 2018, copyrighted, out) | presence only | GUESS; check the portal's data-use page |
| **CCH2** (cch2.org) | California | Specimens, checklists | Per collection CC0 / CC BY / CC BY-NC (GUESS) | None usable: Jepson eFlora and Calflora descriptions are copyrighted, out | presence only | GUESS |
| **Consortium of Northern Great Lakes Herbaria** | Great Lakes (MI, WI, MN) | Specimens, checklists | Per collection (GUESS) | GUESS: small key module; Minnesota Wildflowers and the Wisconsin flora site stay out | presence; characters for < 5 % of taxa (GUESS) | GUESS |
| **Consortium of Northeastern Herbaria** (neherbaria.org) | New England, NY | Specimens, checklists | Per collection (GUESS) | GUESS: none (Go Botany out) | presence only | GUESS |
| **Mid-Atlantic Herbaria** (midatlanticherbaria.org) | Mid-Atlantic | Specimens, checklists | Per collection (GUESS) | GUESS: none | presence only | GUESS |
| **Consortium of Midwest Herbaria** (midwestherbaria.org) | Great Plains east edge, Midwest | Specimens, checklists | Per collection (GUESS) | GUESS: none | presence only | GUESS |
| **Intermountain Region Herbarium Network** (intermountainbiota.org) + SoRo (Southern Rocky Mtn Herbaria) | Rockies, Great Basin | Specimens, checklists; some keys (GUESS) | Per collection (GUESS) | GUESS: partial key data for some Utah / Colorado groups | characters for ~10-15 % of Rockies taxa (GUESS) | GUESS |
| **TORCH** (Texas Oklahoma Regional Consortium of Herbaria) | Texas / Gulf, OK | Specimens, checklists | Per collection (GUESS) | GUESS: none | presence only; SEINet keys reach trans-Pecos taxa that also grow in NM (GUESS ~10 % of TX taxa) | GUESS |
| **Arctos / UAM Herbarium** (arctos.database.museum) | Alaska | Specimens | Per collection (GUESS: CC0 / CC BY) | None | presence only | GUESS |
| Flora of Alaska checklist (alaskaflora.org) | Alaska | Names checklist | No license stated [V-file] | None | names only; ask-free use limited to facts | open-key-sources.md |
| **Bishop Museum (BISH) via GBIF**; Smithsonian US National Herbarium specimen images (Smithsonian Open Access, CC0 where marked) | Hawaii | Specimens, images | Per dataset; SI Open Access items are CC0 only where marked (GUESS which); Wagner et al. website text is "non-commercial, rights reserved", not CC [V-file] | None | presence only | open-key-sources.md |
| **USDA PLANTS characteristics** | National (all regions) | ~100 characteristics per plant for ~2,500 conservation species (2013 NRCS figure; 2008 page: 2,185 species + 398 cultivars) | US federal, PD; asks for citation [V-file] | Yes, but mostly agronomic (growth rate, drought tolerance); key-usable ones: growth habit, duration, leaf retention, flower color, fruit color, foliage texture (~8-10, GUESS) | ~2,500 species nationally, skewed to widespread natives + grasses; ~8 % of US species | [PLANTS archive](https://webarchive.library.unt.edu/web/20090813050949/http:/plants.usda.gov/whats_new.html), [PLANTS help](https://plants.usda.gov/assets/docs/PLANTS_Help_Document.pdf) |
| **USDA PLANTS distribution** | National | State-level native / introduced status | PD [V-file] | No | presence for ~38k accepted taxa [V-web] | PLANTS help doc |
| **FNA vol. 10** (Onagraceae, Lythraceae, Myrtaceae, Haloragaceae + 8 small families) | National | Descriptions + keys, 454 spp. | Reported CC BY 4.0 [V-file, secondhand; confirm on the OUP / FNA pages before import] | Yes, from description text (structured rows = `origin='open_import'`; values read from the description text by JEV / Claude = `llm_extract` with license `cc_by`) | ~450 species, ~2 % of US species | open-key-sources.md |
| Other FNA volumes | National | Descriptions + keys | Copyrighted [V-file] | Out | 0 | data-sources.md |
| **PhytoKeys / Pensoft** revisions | Scattered genera | Descriptions + keys as TaxPub XML | CC BY 4.0, journal policy [V-file] | Yes, genus by genus | a few hundred US taxa total (GUESS; prove by a TaxPub search for US genera) | open-key-sources.md |
| **TRY open-access subset** | National | Plant traits (height, woodiness, growth form, leaf type, SLA...) | CC BY 4.0 per dataset; restricted datasets excluded [V-file] | A few key-usable traits (woodiness, growth form, leaf compound / simple, max height) | ~30-50 % of US species have ≥ 1 of those (GUESS) | open-key-sources.md |
| BIEN | National | Traits + ranges | Mixed per source (GUESS mostly CC BY) [V-file] | Few key traits | GUESS | open-key-sources.md |
| GBIF / iNaturalist | National | Occurrences, photos | Per dataset / photo; CC0 / CC BY / CC BY-NC | No characters. Presence + photo-check pool only; localities never imported | n/a | data-sources.md |

## Coverage per region

`Open cells` = share of the region's matrix cells (taxa × ~14-25 characters) an open source fills before any model call. `Gap` = what TASK-20's fallback (JEV typed classification + Claude quote / numerics) must fill from PD floras. `U` = taxa no open source **and** no PD flora covers, so a reviewer fills cells from a specimen or photo (throughput model input). The matrix is per taxon nationally, so `U` counts only taxa no other region's sources cover (mostly endemics and recent introductions). All GUESS; TASK-19 measures the first real numbers for NE, central Texas and Hawaii.

| Region | Open sources that apply | Characters or checklists only? | Open cells (GUESS) | φ multiplier `m` (GUESS) | Fallback must fill (JEV + Claude from PD floras) | `U` reviewer-filled taxa (GUESS) |
|---|---|---|---|---|---|---|
| New England | CNH checklists; USDA PLANTS; FNA vol. 10; PhytoKeys; TRY | checklists + thin national characters | ~8 % | 0.90 | ~92 % of cells: Gray 1908, B&B 1913, Hitchcock & Chase 1950 | 50 |
| Mid-Atlantic + Great Lakes | Mid-Atlantic Herbaria, CNGLH, Midwest Herbaria checklists; small CNGLH key data; national sets | mostly checklists | ~9 % | 0.90 | ~91 %: Gray, B&B, Hitchcock | 80 |
| Southeast | SERNEC checklists; national sets | checklists only | ~7 % | 0.90 | ~93 %: Small 1903 / 1913, Chapman 1897, Hitchcock | 200 (Florida tropical aliens) |
| Great Plains | Midwest Herbaria checklists; national sets | checklists only | ~8 % | 0.90 | ~92 %: B&B, Rydberg 1917 / 22, Hitchcock | 40 |
| Texas / Gulf | TORCH checklists; SEINet keys for trans-Pecos taxa shared with NM; national sets | mostly checklists | ~10 % | 0.90 | ~90 %: Small 1913 (east), Coulter 1891-94 (west), Hitchcock | 250 (central / west TX endemics) |
| Southwest | **SEINet AZ / NM character keys**; national sets | **characters** | ~25-30 % | 0.70 | ~70-75 %: Kearney & Peebles 1942, Wooton & Standley 1915, Tidestrom 1925 | 80 |
| Rockies | IRHN + SoRo checklists, partial key data; SEINet for southern Rockies; national sets | some characters | ~12-15 % | 0.85 | ~85 %: Rydberg, Coulter & Nelson 1909, USFS sedge / rush GTRs (byline-checked) | 60 |
| California | CCH2 checklists; national sets (Jepson eFlora / Calflora out) | checklists only | ~8 % | 0.90 | ~92 %: Jepson 1925, Abrams vol. 1 | 250 (post-1925 splits, endemics) |
| Pacific NW | CPNWH checklists; national sets | checklists only | ~8 % | 0.85 (USDA PLANTS covers many conifers / shrubs, GUESS) | ~92 %: Piper 1906, Piper & Beattie 1915, Abrams vol. 1 | 100 |
| Alaska | Arctos specimens; Flora of Alaska names; national sets (circumboreal taxa shared with the lower 48) | presence only | ~5 % | 0.95 | ~95 %: borrowed from Rydberg / B&B for shared taxa | 150 |
| Hawaii | BISH / GBIF presence; SI Open Access CC0 images where marked; national sets for naturalized weeds | presence only | ~4 % | 0.95 | ~96 %: Hillebrand 1888 (natives), Small / federal fact sheets for weeds | 400 (natives with concepts since 1888 + naturalized no source covers) |
| National backbone (family / genus) | USDA PLANTS growth habit / duration; TRY growth form; FNA vol. 10 family descriptions | thin | ~10 % at genus level | 0.90 | genus descriptions from PD floras | 0 |

## What this changes in the plan
- φ falls modestly (× 0.70 Southwest, × 0.85-0.95 elsewhere), and JEV couplet verification adds its own flags (low confidence or JEV / Claude disagreement: +0.02, GUESS), so for most regions φ barely moves. The throughput model in TASKS.md uses these `m` and `U` values.
- TASK-34 (PR 26) imports what exists; TASK-20 (PR 7) classifies / extracts only the (taxon, character) cells TASK-34 left empty.
- Presence improves more than characters: Symbiota checklists give county / portal-level presence that USDA PLANTS state data lacks. Import presence only, never specimen localities or coordinates (D-24).

## Checks before import (TASK-34 gate per source)
1. **Provenance of Symbiota character rows.** Open question: are some SEINet / Symbiota character rows themselves derived from copyrighted floras? Check per key project: who entered it, from which source (portal "about this key" pages, the key project's metadata, the portal managers). Import only projects whose source is the editors' own observation, a PD flora or a CC-licensed source. Until checked, `source.provenance_checked = false` and the importer refuses the source.
2. **License of the key module.** Per-collection licenses cover specimen records; the key-module data may sit under portal terms. Record the actual terms per portal in `config/sources.json`.
3. **CC BY-NC in the App Store and in the Apache-2.0 repo.** NC is fine for a nonprofit (D-24), but two open points: free App Store distribution of NC content (GUESS fine, non-commercial use), and committing NC rows as test fixtures in a public Apache-2.0 repo. Default (mine): committed fixtures use PD / CC0 / CC BY only; NC rows only in the production DB and bundles, with attribution.
4. **FNA vol. 10 license** confirmed on the publisher page, not only the secondhand review.
5. **Attribution:** every CC BY / BY-NC source goes on the region's attribution page and in the bundle (REQ-O5, AC-51).

## Verified vs guessed
- From the two existing research files: Symbiota license per collection (CC0 / CC BY / CC BY-NC) and the existence of character-matrix "Identify" keys; USDA PLANTS is PD and asks for citation; FNA vol. 10 reported CC BY (secondhand); PhytoKeys CC BY by journal policy; TRY open subset CC BY; Smithsonian Hawaii flora not CC; Flora of Alaska has no license and no keys; KeyBase skipped.
- Checked for this note: Symbiota keys use categorical states only and are not enabled in every portal ([docs.symbiota.org](https://docs.symbiota.org/User_Guide/Identification_Keys/)); USDA PLANTS characteristics ≈ 2,185 species + 398 cultivars (2008) and ≈ 2,500 species × ~100 characteristics (2013 NRCS presentation), ~38k accepted taxa overall ([PLANTS archive](https://webarchive.library.unt.edu/web/20090813050949/http:/plants.usda.gov/whats_new.html), [PLANTS help](https://plants.usda.gov/assets/docs/PLANTS_Help_Document.pdf)).
- Everything else (which portals run key modules, open-cell shares, `m`, `U`, portal licenses for CPNWH / CCH2 / CNGLH / CNH / IRHN / TORCH / Arctos) is GUESS. Proof: TASK-34's `fk import coverage --region` report on real dumps, and TASK-19's per-genus open-data coverage.

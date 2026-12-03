# National dichotomous key: data sources, licensing, scale

Researched 2026-11-05. "GUESS" = not confirmed from a primary source; the line says what would confirm it.

## TL;DR
1. Backbone: WFO (CC0) or WCVP/POWO (CC BY 4.0), with ITIS (public domain) as fallback. iNat follows POWO, so WCVP keeps photo-ID and the key on the same names.
2. No national US couplet key exists. FNA's continental keys are split by family in print order. FloraQuest (Weakley, UNC) is closest: geo-pruned couplets, but about a third of the states, paid and copyrighted.
3. Key text is the licensing wall. FNA, Weakley, Flora of Virginia, Go Botany and Minnesota Wildflowers are copyrighted, so couplets get newly authored by editor teams or licensed per flora. Facts are free; wording isn't.
4. Photo-ID: iNat's vision model has no public API or license, and its terms bar commercial AI training on iNat data. Train our own on CC0/CC-BY images (iNat AWS open data, GBIF) or negotiate a partnership.
5. Scale: ~17k native + ~3.8k naturalized US vascular species, so ~21k species and ~25–30k taxa (GUESS). Today that's covered by ~50 state floras + 6–8 multi-state ones (GUESS).

## Sources

| Source | Coverage | License | Access | Use for |
|---|---|---|---|---|
| [USDA PLANTS](https://plants.usda.gov) | US + territories, symbols, native/introduced status by state | US gov. Asks for citation ([conditions PDF](https://plants.usda.gov/assets/docs/ConditionsofImageandDataUse.pdf)); photos are mixed copyright | Bulk text download, no documented API | State native/introduced flags, the "symbol" crosswalk ID. Don't use it as the taxonomy: [Weakley says it's frozen and out of date](https://lists.ku.edu/pipermail/taxacom/2021-February/134897.html) |
| [Flora of North America](http://floranorthamerica.org) | N. America north of Mexico, ~30 vols, couplet keys to genus/species/infra | Copyright FNA Association / OUP. One volume reportedly CC BY 4.0 ([review](https://canadianfieldnaturalist.ca/index.php/cfn/article/download/3223/2993/15015)), GUESS that the rest is not; confirm with FNA Assoc. | Website (bot-protected), no API. Grass keys mirrored on [KeyBase](https://keybase.rbg.vic.gov.au/projects/show/30) | Character vocabulary and a reference for authoring. Reusing the key text needs a license |
| [BONAP / NAPA](http://bonap.org) | County-level distribution maps, Kartesz checklist | No explicit license found; assume all rights reserved | Website only | Range filter ("does it occur in my county"). License it or rebuild from GBIF |
| [SEINet](https://swbiodiversity.org/seinet/) / [Symbiota](https://symbiota.org/data-sharing-policy/) portals | 13+ regional portals; specimens, checklists, character-matrix "Identify" keys | Per collection (CC0 / CC BY / CC BY-NC) | Darwin Core export, per-portal APIs (poorly documented) | Regional checklists and voucher evidence. Their keys are multi-access matrices, not couplets |
| [GBIF](https://www.gbif.org) | Global occurrences + images | Per dataset: CC0 / CC BY / CC BY-NC | Full API + bulk DwC downloads | Distribution, training images. Note: GBIF's default taxonomy switched to [Catalogue of Life XR](https://data-blog.gbif.org/post/catalogue-of-life-taxonomic-backbone/), with a mapping file from the old integer taxonKeys |
| [iNaturalist](https://www.inaturalist.org) | Research-grade observations + photos | Per photo (CC0/BY/BY-NC/all rights). Terms bar commercial AI training ([forum quote](https://forum.inaturalist.org/t/can-i-use-inaturalist-aws-open-data-to-train-commercial-ai-model/77663)) | API v1. [Open data on AWS](https://registry.opendata.aws/inaturalist-open-data) (~70M+ photos). The vision endpoint is [not public](https://forum.inaturalist.org/t/hidden-computer-vision-api/41775) | Training images (CC0/BY only if we're commercial), occurrence data. The vision model only through a partnership |
| [ITIS](https://itis.gov/web_service.html) | N. America-weighted, names + synonyms | US gov / public domain (CC0) | SOAP + JSON web services, download | Fallback synonym lookup |
| [WCVP](https://www.catalogueoflife.org/data/dataset/2232) / [POWO](https://powo.science.kew.org) | Global accepted names, synonyms, native ranges (TDWG regions) | CC BY 4.0 (WCVP). POWO API undocumented | Versioned download (`rWCVP`) | **Recommended backbone.** Same names as iNat ([iNat follows POWO](https://inaturalist.mma.gob.cl/posts/108035-curator-guide-update-one-month-flagging-period-for-vascular-plants-before-taxon-changes)) |
| [World Flora Online](https://about.worldfloraonline.org/faqs) | Global; built on WCVP + expert networks; FNA is a consortium member | Backbone CC0. Contributed content is licensed per element | Releases every 6 months on [Zenodo](https://zenodo.org/records/14538251), stable WFO-IDs | Alternative backbone with the cleanest license |
| [NatureServe Explorer](https://explorer.natureserve.org) | G/S conservation ranks, US/Canada | Attribution required; [no commercial redistribution](https://natureserve.org/nsexplorer/about-the-data/use-guidelines-citation); Pro data is CC BY-NC | REST API | Rarity badges. Commercial use needs a license |
| [Flora of Virginia app](https://floraofvirginia.org/flora-app) | VA | Copyrighted, $19.99 app | None | UX reference (couplet-at-a-time + graphic key) |
| [FloraQuest / FSUS](https://fsus.ncbg.unc.edu) | SE US + Northern Tier (~5–6k spp per app) | Copyrighted. PDFs + web app free to read | None | Closest competitor. Possible licensing partner for the Southeast |
| [Go Botany](https://gobotany.nativeplanttrust.org/about/) | New England. Dichotomous key from Flora Novae Angliae | Code open source on GitHub. Key text and photos copyrighted, mixed (GUESS on the text; check the repo LICENSE + Native Plant Trust) | Code only | Pilot region; Native Plant Trust is already an editor team |
| [Minnesota Wildflowers](https://minnesotawildflowers.info/page/terms-of-use) | MN | Copyrighted; app use needs permission | None | Don't reuse |
| [Lucid](https://www.lucidcentral.org) | Matrix keys, incl. USDA-APHIS (idtools.org) | Proprietary player; gov keys maybe public domain (GUESS) | Per key | Not couplets |

## Taxonomy reconciliation
- **Same plant, different names.** Japanese knotweed is *Polygonum cuspidatum* in USDA PLANTS, *Fallopia japonica* in FNA (2005) and *Reynoutria japonica* in POWO. USDA lags 10+ years, FNA lags POWO, and Weakley splits more finely.
- **Same name, different concept.** One flora's species can cover what another splits into two. A name-only crosswalk silently merges them, so store `(name, sec. source)`: the name plus which flora's definition is meant.
- **What people use:** iNat follows POWO with deviations (~8% of iNat taxa per one curator count, GUESS). GBIF now uses COL XR. Regional floras follow their own authors.
- **How regional keys disagree:** different splits; different characters (a northern couplet may not separate southern congeners); and different scope, so a plant at a region's edge falls through a key that doesn't list it.
- **My take:** one WCVP/WFO ID per taxon, plus a per-region "accepted here as" mapping. Keys point at regional concepts, and those map to backbone IDs.

## Does a national US couplet key exist?
No. The closest:
- **FNA**: continental couplets, but split family → genus → species by volume. No root-to-species path in an app, slow taxonomy updates, restrictive license.
- **FloraQuest**: prunes the key by geography and builds a custom key at ≤10 candidates. SE + mid-Atlantic only, separate paid apps, no photo-ID ([infographic](https://ncwildflower.org/wp-content/uploads/floraquest_infographic-3.pdf)).
- **KeyBase**: couplet-key aggregator, Australia-focused, only fragments of North America.
- **Go Botany / Jepson eFlora / Flora of Virginia**: strong, but one region each.

Missing everywhere: a cross-region key with geographic pruning, a shared taxonomy, a distributed-editor workflow, and photo-ID that hands off into the key.

## Licensing risks
- **Free:** facts and character data; US-gov works (ITIS, USDA); CC0 (WFO backbone); CC BY with attribution (WCVP, many GBIF/iNat images).
- **Non-commercial only:** CC BY-NC images (most iNat photos), NatureServe Pro data. Off-limits if the iOS app is paid or carries ads.
- **License or newly author:** couplet wording from FNA, FSUS, Flora of Virginia, Flora Novae Angliae and Jepson, plus their illustrations, BONAP maps and Minnesota Wildflowers photos.
- **Close-paraphrase risk:** rewriting from a copyrighted key can produce a derivative work, so each couplet needs a provenance field.
- **Vision:** no public license to the iNat model, and its terms bar commercial training on iNat data.

## Scale
- Native US vascular species: about 17,000 ([Wikipedia](https://www.Wikipedia.com/wiki/Flora_of_the_United_States), Kartesz-based). Naturalized non-native: about 3,800. That's roughly 21k species, or about 25–30k taxa with subspecies and varieties (GUESS; a PLANTS checklist row count would confirm).
- Regional floras: about 50 state floras plus 6–8 multi-state ones (FSUS, Gleason & Cronquist, Jepson, Intermountain, Great Plains, Pacific NW, Hawaii, Alaska) (GUESS; check the HSU bibliography of N. American floras).
- A national key is roughly 4× the biggest regional app (FloraQuest holds 5–6k species per app).

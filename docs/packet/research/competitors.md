# Competitor survey: plant ID + key apps (2026-11-05)

## TL;DR
1. Photo-ID apps (iNaturalist/Seek, PlantNet, PictureThis, Flora Incognita) own "what is this?" but none hand off to a key; they stop at a ranked guess with no way to confirm it.
2. Key apps with real couplets (Flora of Virginia, FloraQuest, Go Botany dkey) are single-region, paid ($19.99) or web-only, and use the printed-book text as-is: glossary terms are a separate lookup, couplets have few or no images.
3. The best "what's left" UX lives in multi-access keys (Go Botany Full Key, Lucid, Minnesota Wildflowers): a live count of remaining species plus best-next-character suggestions. Nobody runs that inside a couplet.
4. Offline is table stakes for field users: every paid regional app sells on "works with no signal", Seek runs its model on the phone, Lucid lets users download media up front.
5. The gap nobody fills: national coverage + photo-ID shortlist that jumps into a couplet key + inline term help + per-couplet filtering, all offline. That is our wedge.

## Per-app survey
Prices are from store listings indexed 2025-26; re-check before quoting.

| App | Keying / ID | Offline | Term help | Media | Model | Complaints |
|---|---|---|---|---|---|---|
| [iNaturalist](https://www.inaturalist.org) | Computer-vision (CV) suggestions + crowd IDs; "expected nearby" filter by location | New app has a smaller on-device model, updated less often ([forum](https://forum.inaturalist.org/t/seek-vs-inaturalist-app-suggested-id/68938/4)) | None | Community photos | Free, nonprofit | CV over-trusted by newcomers -> bad IDs pile up ([forum](https://forum.inaturalist.org/t/computer-vision-identifications-are-hurting-the-reputation-of-inaturalist/18482)); weak where few observations ([help](https://help.inaturalist.org/en/support/solutions/articles/151000170369)) |
| [Seek](https://www.inaturalist.org/pages/seek_app) | Live camera, on-device CV; shows the rank it's sure of (family -> genus -> species) | Yes, fully | None | Few | Free | Stalls at genus, no path to finish the ID ([blog](https://inaturalist.ala.org.au/posts/23075-real-time-computer-vision-predictions-in-seek-by-inaturalist-version-2-0)) |
| [PlantNet](https://plantnet.org) | Photo per organ (leaf/flower/fruit/bark), pick a regional flora | Partial, sources disagree (unverified) | None | Community photos | Free, research consortium | Odd guesses, clunky UI (low-quality sources only) |
| [PictureThis](https://www.picturethisai.com) | Photo -> one confident answer + care tips | No | None | Stock + user | Subscription, trial auto-renews | Billing dominates 1-3 star reviews (surprise ~$44 renewal) ([kimola](https://kimola.com/reports/insightful-user-feedback-report-on-picturethis-app-google-play-150977)); toxic-plant misIDs in a case report ([PMC](https://pmc.ncbi.nlm.nih.gov/articles/PMC8938528)) |
| [Flora Incognita](https://floraincognita.com) | Asks for 2-3 photos of different organs before answering | Records offline, IDs later ([post](https://floraincognita.com/?p=5366)) | Trait lists in profiles | Good | Free, no ads, university-funded | Europe-centric; US coverage thinner |
| [Flora of Virginia](https://apps.apple.com/us/app/flora-of-virginia/id1150081157) | Graphic key (answer traits in any order) + full book dkeys | Fully offline (praised in reviews) | Glossary, but separate | ~1 state's photos | $19.99 one-time | Wants definitions inline; no count of species with/without photos ([store](https://apps.apple.com/us/app/flora-of-virginia/id1150081157)) |
| [FloraQuest](https://apps.apple.com/us/app/id1552447057) (Weakley, SE US) | Hyperlinked dichotomous keys + photos | Yes | Glossary | Photos | $19.99 per region edition; free [FSUS web app](https://fsus.ncbg.unc.edu) | Split into 3+ paid regional apps; being phased out for a new app ([NCBG](https://ncbg.unc.edu/?p=20168)) |
| [Minnesota Wildflowers](https://apps.apple.com/us/app/id1219664572) | Multi-access key + side-by-side compare | Yes | Some | 16,000+ images, 1,861 species | $24.99 one-time | No national range maps (web has them) |
| [Lucid / Lucid Mobile](https://www.lucidcentral.org/lucid-mobile-faqs/) | Multi-access: features chosen / entities remaining / discarded panes; also pathway (couplet) keys | Download media up front or stream ([FAQ](https://www.lucidcentral.org/lucid-mobile-faqs/)) | Per-feature notes + images | Strong per-state illustrations | Authors pay per app build; users often free | One app per key, UI dated, each key looks different |
| [FNA](http://floranorthamerica.org) | Full North America dkeys, text only | No | No | Few line drawings | Free | Static web, no app, key UX is a book page |
| [Go Botany](https://gobotany.nativeplanttrust.org) Simple / Full / dkey | Simple: pick group; Full: multi-access with suggested next questions + live species list; dkey: ~3,500 New England taxa from Flora Novae Angliae ([help](https://gobotany.nativeplanttrust.org/help/dkey/)) | No | Illustrated glossary, term pop-ups | Photos per answer value in Full Key | Free, nonprofit | New England only; dkey is expert-only, no bridge from Full Key |
| [Wildflower Search](https://wildflowersearch.org) | Location-first filters (map click, color, bloom, elevation) on herbarium data | Some state apps offline | None | Photos | Free | Hides results until you've filtered enough ("not displaying 10,636 plants") |

## Patterns worth stealing
1. **Remaining-count chip** (Go Botany Full Key, Lucid): "47 species left" after every answer. Put it on every couplet: "lead 1 -> 12 spp, lead 2 -> 31 spp".
2. **Best next question** (Go Botany Full Key): rank characters by how evenly they split the remaining set. That's our "filter what's left" on a hard couplet.
3. **Photo per answer value** (Go Botany Full Key, Lucid features): show a picture of "opposite" vs "alternate" next to the choice, not in a glossary.
4. **Multi-organ capture** (Flora Incognita, PlantNet): ask for leaf + flower + habit before ID. Better shortlist, and it primes the user to look at what the key will ask.
5. **Rank-honest results** (Seek): say "confident to genus *Carex*" instead of faking a species. Our version: drop into the *Carex* key at that node.
6. **Side-by-side compare** (Minnesota Wildflowers): two finalists, traits diffed. Use at the end of a key and on a shortlist from photo ID.
7. **Location prefilter** (Wildflower Search, iNat "expected nearby"): cut the candidate set by county/region before step 1.
8. **Answer in any order** (Flora of Virginia graphic key): let users skip a couplet they can't see (no fruit yet) and come back.
9. **Whole-region download** (Lucid, Seek): one tap, size shown, works with no signal.

## Anti-patterns to avoid
1. **One confident answer, no confidence** (PictureThis): UWA study says apps should show confidence ([UWA](https://research-repository.uwa.edu.au/en/publications/application-and-pitfalls-of-the-use-of-plant-id-apps-for-urban-fl/)). Photo-ID must show a ranked shortlist, and the key decides.
2. **Paywall on the trial** (PictureThis): billing complaints swamp accuracy complaints. One clear price or free.
3. **Glossary as a separate screen** (Flora of Virginia reviewers asked for this to change): the term must open in place, mid-couplet.
4. **One app per region** (FloraQuest x3, Lucid one-app-per-key): splits users and editors; the national app should download regions, not sell them as SKUs.
5. **Refusing to show results** (Wildflower Search): hiding 10k species until you filter more feels broken; show the count and let the user decide.
6. **Book text pasted in** (FNA, Go Botany dkey): couplets with no images and undefined terms lock out everyone but experts.

## Gap: what nobody does for couplet-key users
- **Photo-ID -> key handoff.** Every CV app ends at a guess. Nobody says "it's probably one of these 4 *Solidago*, confirm at couplet 7".
- **Per-couplet help.** Multi-access keys have counts and best-next-question; couplet keys have neither. Nobody shows "if you pick lead 2, these 31 remain" or lets you filter when both leads are ambiguous.
- **Inline, illustrated terms in the couplet itself.** Go Botany comes closest (pop-ups); the paid apps link out.
- **National + offline + editable.** Regional apps are offline but frozen per region; FNA is national but static. Nobody has regional editor teams maintaining one national key that downloads per region.
- **Backtracking with memory.** No app shows the path taken with a "wrong turn? try the other lead" option at each step (unverified for Lucid's pathway player).

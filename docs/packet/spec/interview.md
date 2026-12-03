# Interview: national, modern dichotomous key

- **Target skill:** `system-design` (wrapped: officeHours first, then system-design packet, autoplan x3, design-language, design-mockup web + iOS)
- **Plan dir:** /Users/thor/.agentic-workflow/jthorare-best-dichotomous-key/plans/2026-11-05-national-dkey-redesign
- **Scope / time-box constraints captured:** none stated. User asked for "the entire packet in one place ... in html" for review + critique.

## Original prompt

> I want to build a web app that is a national, way more modern experience of this dichtomous key https://gobotany.nativeplanttrust.org/dkey/group-1/
>
> i want to put togethere a /system-design with /officeHours and /design-mockup for web + mobile
>
> I want this to be targeted at the same user segment as the users of the example site and you should do your best to build out the entire packet for me in one place for me to easily review it all in html and i'll provide critiques. come up with a /design-language that focuses on being plant focused and user friendly

## Round 1: high-level

| # | Theme | Question | Options |
|---|-------|----------|---------|
| 1 | scope | Which skill drives the run? `system-design` already writes product + design page, eng page, diagrams, mockups and a decisions log into one packet; officeHours spec, design-language and mockups would slot into it. | A: `system-design` as the umbrella, others feed it (recommended) / B: run officeHours -> design-language -> design-mockup -> system-design in sequence, stitched by one index.html |
| 2 | scope | Which GoBotany experience are we modernizing? The /dkey/ page is the expert couplet key (Flora Novae Angliae text). GoBotany also has Simple Key + Full Key (multi-access: filter by characters). | A: couplet key only, made friendly / B: couplet key + multi-access filtering, user can switch (recommended) / C: multi-access first, couplets as "expert mode" |
| 3 | scope | "National" = what coverage? GoBotany is ~1,200 New England species. US native vascular flora is ~17-20k species. | A: all US vascular plants / B: US natives only / C: design national, launch with 1-2 regions + region-scoped keys (recommended) |
| 4 | behavior | Camera / AI photo ID (iNaturalist-style) in scope, or stay key-first? | A: out, pure key / B: photo ID as a "suggest a starting couplet / shortlist" assist, key still confirms (recommended) / C: photo ID as a primary path |
| 5 | constraints | Mobile = responsive web/PWA (HTML mockups at phone width) or a native iOS app (SwiftUI mockups in simulator)? Field use means spotty signal. | A: responsive web + installable PWA w/ offline regions, all mockups HTML (recommended) / B: native iOS + web |

## Round 1 answers

- **1 (pipeline):** User-defined chain: I run officeHours myself and fold it into the `system-design` packet -> run `autoplan` 3x on the packet -> build mockups with `design-language` + `design-mockup` -> user reviews, then the user builds it. Target skill = `system-design` (with officeHours, autoplan x3, design-language, design-mockup around it).
- **2 (what to modernize):** "the dichotomous key aspect that makes it more national instead of independent data repositories". The couplet key is the core; the national value is one shared key/data layer instead of separate per-region repositories. (Trait filtering status: confirm in Round 3.)
- **3 (coverage):** "the entire US broken up by teams". All of the US, split by teams (meaning to confirm in Round 3: regional editor teams vs something else).
- **4 (photo ID):** yes (variant to confirm: shortlist/starting-couplet assist vs primary path).
- **5 (mobile):** B: native iOS + web.

## Round 2: subagent strategy

| # | Theme | Question | Options |
|---|-------|----------|---------|
| 1 | integration | Research at the start: one research agent reads GoBotany's /dkey/ structure + national data sources (USDA PLANTS, Flora of North America, SEINet/regional floras, iNaturalist API) while I start officeHours | yes (recommended) / no, use what I know |
| 2 | integration | officeHours + system-design packet writing: me directly, in sequence (one voice, the packet depends on the spec) | me directly (recommended) / split across agents |
| 3 | integration | autoplan x3: each pass fans out its 5 lens reviewers (product, arch, design, devex, security) in parallel; I apply fixes between passes. 3 passes = 15 reviewer runs, run as 3 batches of 5 | as described (recommended) / fewer lenses per pass |
| 4 | integration | Mockups: design-language by me first, then web and iOS screens drafted in parallel (one agent for web, one for iOS), then I stitch them into the packet | parallel web + iOS (recommended) / sequential, me only |

## Round 2 answers

- All four recommendations accepted, with a constraint: "you delegate research agents to do stuff without bloating up your context". All research and source-reading goes to subagents that return short written summaries (files in the plan dir), not raw page dumps; the main thread keeps conclusions only.

## Round 3: drill-down

| # | Theme | Question | Options |
|---|-------|----------|---------|
| 1 | scope | Trait filtering (leaf shape, flower color, Simple/Full Key style): gone, or a small helper inside the couplet key? | A: gone, couplet key only / B: helper: "not sure? filter what's left" on a hard couplet (recommended) |
| 2 | behavior | "Broken up by teams" = regional editor teams that own + review keys for their region? | A: regional editor teams (botanists/orgs like Native Plant Trust own a region; recommended) / B: something else |
| 3 | constraints | iOS mockups: real SwiftUI (scaffold Xcode project, simulator screenshots into HTML packet) or HTML at iPhone size styled to iOS? | A: SwiftUI + simulator / B: HTML phone frames, all in one place (recommended for review speed) |
| 4 | behavior | Photo ID role | A: shortlist + jump to the right couplet, key confirms (recommended) / B: primary path, key optional |
| 5 | testing | autoplan x3 loop: I apply fixes between passes on my own, or stop for you after each pass? | A: auto-apply, stop only on a real product call (recommended) / B: stop after every pass |

## Round 3 answers

- **1:** B. Trait filtering is a helper on hard couplets ("not sure? filter what's left"), not a separate key.
- **2:** A. Regional editor teams own + review keys for their region.
- **3:** A. Real SwiftUI mockups (Xcode project scaffold, simulator screenshots embedded in the HTML packet).
- **4:** A. Photo ID gives a shortlist + jumps to the right couplet; the key confirms.
- **5:** A. Auto-apply autoplan fixes between passes; stop only on a real product call.

## Final summary (confirmed by user: "go")

1. **Task understanding:** A design packet (not the app) for a national, modern dichotomous (couplet) key, targeted at GoBotany /dkey/ users (native-plant people, serious amateurs, students, land stewards). One shared national key + data layer instead of separate regional repositories. Regional editor teams own and review keys for their region. Trait filtering appears only as a helper on hard couplets. Photo ID gives a shortlist and jumps into the right couplet; the key confirms. Platforms: native iOS + web.
2. **Approach:** (1) 3 background research agents write summaries to `research/` (GoBotany structure + users; national data sources + licensing; competitor apps). (2) officeHours spec (plan.md, product.md, engineering.md, design-brief.md, TASKS.md). (3) system-design packet. (4) autoplan x3, fixes auto-applied between passes, stop only on product calls. (5) design-language tokens. (6) design-mockup web (HTML) + iOS (real SwiftUI, simulator screenshots) in parallel. (7) one index.html, also published as a private artifact.
3. **Subagent plan:** research x3 parallel at start (summaries only); main thread writes spec + packet; autoplan 5 lenses per pass x3 passes; web + iOS mockup agents in parallel after design-language.
4. **Scope:** In: packet, mockups (region pick, couplet step w/ history, hard-couplet filter helper, photo -> shortlist -> jump, species page, offline region download, editor review queue on web only), design tokens. Out: production code, real data ingest, CV model training, Android. Files: `docs/packet/` and `mockups/ios/` in the repo.
5. **Acceptance:** index.html opens spec, eng page, diagrams, decisions log, 3 autoplan passes + changes, design language, web + iOS mockups; SwiftUI mockups build in the simulator with screenshots in the packet.

Remaining ambiguities: none
- Round 1 resolved: pipeline, couplet key as core, whole US split by teams, photo ID in, native iOS + web
- Round 2 resolved: research delegated (summaries only), main thread writes spec/packet, autoplan 3 batches of 5, parallel web + iOS mockups
- Round 3 resolved: filter helper on hard couplets, regional editor teams, real SwiftUI, photo ID -> shortlist -> key confirms, auto-apply review fixes

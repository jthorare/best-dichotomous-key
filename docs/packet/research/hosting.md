# Hosting: cheapest workable setup (researched 2026-11-06)

Scope: ASP.NET Core Blazor web app + JSON API + background workers (extraction, bundle builds) + Postgres (5-20 GB) + object storage/CDN for versioned SQLite region bundles (50-500 MB each) and images (10-50 GB) + a small signer service holding an Ed25519 key. Invite-only beta (hundreds of users) first, ~10k users later.

Labels: **[V]** = checked on the vendor's own page today. **[3P]** = only third-party pages, which agree with each other. **[UNV]** = unverified or sources conflict. EUR->USD at ~1.16 **[UNV]**.

## TL;DR

- **Primary:** one **OVHcloud US VPS-2** (4 vCPU / 8 GB / 75 GB NVMe, unlimited traffic, daily backup included, "from $8.50/mo" **[V]**) running Docker Compose with Caddy, the .NET 10 app, a worker, the signer and Postgres. Bundles and images live on **Cloudflare R2** (egress $0 **[V]**), served through a custom domain on the Cloudflare free plan. Postgres WAL and dumps go to **Backblaze B2**. The signing key is an **AWS KMS Ed25519** key.
  - **Beta: ~$13/mo.** **~10k users: ~$32/mo** (move to VPS-4 at 8 vCPU / 24 GB, $23.37). Bundle egress stays $0 at either size.
- **Fallback:** **Azure paid for by the nonprofit grant** ($2,000/yr in credits, about $167/mo **[V]**): App Service B1, Postgres Flexible B1ms and Container Apps for the workers. That's roughly $35-60/mo of usage, $0 cash while the grant holds. **Bundles stay on R2**, because at 10k users Azure egress is about $1,700/mo. The signing key stays on AWS KMS, because Azure Key Vault has no Ed25519.
- **Why not Hetzner, the usual pick:** since 2026-06-26 Hetzner has blocked new cloud servers for new customers ("Limited availability of cloud instances", status "Identified", no end date) **[V]**. Every Cost-Optimized and Regular plan page says "currently unavailable" **[V]**. Prices went up twice in 2026 (Apr 1 and Jun 15) **[3P]**. If you already have a Hetzner account that can still order, a CX33 (4 vCPU / 8 GB) at €8.99 is EU-only. Hetzner's US plans now start at €17.99 for 2 GB **[V]**.
- **Render mode:** use **static SSR by default**, with `InteractiveServer` only on the editor and reviewer pages (a few dozen team members). Don't use global Interactive Server, where every anonymous visitor holds a SignalR circuit, and don't use WASM, which makes phones download the runtime. Static SSR is cheapest and its pages can be cached at Cloudflare.
- **Use .NET 10.** It's LTS: released 2025-11-11, supported to 2028-11-14. .NET 8 and 9 both reach end of support on **2026-11-10**, four days from now **[V, Microsoft support policy]**.
- **Bundle egress decides the vendor.** At 10k users x 500 MB x 4 downloads/mo = 20 TB/mo: R2 $0, fly.io $400, Railway ~$1,000, Azure ~$1,730, Render ~$3,000. Keep bundles off app-host bandwidth whichever host you pick.

## What drives cost here

1. **Bundle downloads.** These dwarf everything else. Builds run nightly, and engineering.md defers delta updates ("Delta db updates later"). So if the iOS client pulls a new 500 MB bundle whenever the manifest moves, one active user can fetch 30 full bundles a month. Worked example at 10k users and 500 MB:
   | fetch policy | egress / mo | R2 | fly.io ($0.02/GB) | Azure ($0.087/GB after 100 GB) |
   |---|---|---|---|---|
   | weekly, Wi-Fi only (4/mo) | 20 TB | $0 | $400 | ~$1,730 |
   | every nightly build (30/mo) | 150 TB | $0 | $3,000 | ~$11,000+ |
   R2 makes the fetch policy free to get wrong. Anywhere else it's the biggest line on the bill. Beta (300 users x 4 x 500 MB = 600 GB): R2 $0, fly $12, Azure ~$44.
2. **Interactive Blazor.** Each Interactive Server circuit is ~250 KB minimum per Microsoft, often far more in a real app **[V, learn.microsoft.com Blazor host-and-deploy/server]**. A circuit also pins a WebSocket to one instance, so scaling out needs sticky sessions, and scale-to-zero hosts (Container Apps, fly auto-stop) drop circuits. Static SSR has none of that.
3. **Postgres at 5-20 GB.** Free managed tiers are all far too small: Neon free is 1 GB per project **[V, Neon FAQ 2026-10-01]**, Supabase free is 500 MB and pauses after 7 idle days **[3P]**. Managed Postgres that fits costs $25-45/mo. Self-hosted on the app box costs $0 extra.
4. **Bundle build RAM and disk.** Building a 500 MB SQLite file wants about 1-2 GB of RAM plus a few GB of scratch disk. That rules out the 256-512 MB PaaS tiers for the worker.

## Comparison (monthly USD)

"Beta" = app + API + 1 worker + Postgres 20 GB, bundles and images on R2, 600 GB/mo of bundle egress. "10k" = ~10k users, 20 TB/mo of bundle egress. The "bundles on own egress" column shows what 20 TB would cost if bundles were served from that vendor instead of R2.

| Option | Beta $/mo | 10k $/mo | Bundles on own egress (20 TB) | Notes | Sources |
|---|---|---|---|---|---|
| **OVHcloud US VPS-2 + R2** (primary) | ~13 | ~32 (VPS-4) | unlimited traffic, but 1 Gbps port shared with the app | VPS-1 2c/4G $4.54, VPS-2 4c/8G $8.50, VPS-3 6c/12G $12.32, VPS-4 8c/24G $23.37, "from" prices; daily backup included **[V]**. The "from" price looks like a 12-month price: vpsbenchmarks shows VPS-1 at $5.35 month-to-month vs $4.54 committed, so expect VPS-2 ≈ $10 without commitment **[UNV]** | [OVH US VPS](https://us.ovhcloud.com/vps/), [vpsbenchmarks VPS-1](https://www.vpsbenchmarks.com/hosters/ovhcloud_us/plans/vps-1-2027) |
| Hetzner Cloud CX33 + R2 | ~14 (if orderable) | ~25 (CX43 €16.49) | 20 TB included, then €1/TB | **Can't be ordered by new customers since 2026-06-26.** EU only at this price; US CPX11 2c/2G €17.99 | [Hetzner cost-optimized](https://www.hetzner.com/cloud/cost-optimized), [regular](https://www.hetzner.com/cloud/regular-performance), [status incident](https://status.hetzner.com/incident/0a75c7ae-3377-41dc-aabe-601063724d24) |
| Netcup VPS 1000 G12.5 + R2 | ~19 (€14.50 on a 12-mo term) | ~34 (VPS 2000, €26.92) | traffic "included", fair-use terms **[UNV]** | 4c/8G/128G; Manassas (US) location offered **[V]** | [netcup VPS](https://www.netcup.com/en/server/vps) |
| DigitalOcean Droplet 4G/2c + R2 | ~27 | ~51 (8G $48) | 4 TB pooled transfer, overage ~$0.01/GB **[UNV]** | Basic 2G/1c $12, 4G/2c $24, 8G/4c $48 **[V]**; backups 20-30% of droplet price **[V]**; managed PG ~$15 **[UNV]** | [DO droplets](https://www.digitalocean.com/pricing/droplets) |
| fly.io (app + worker + self-run PG on a volume) + R2 | ~25 | ~60-90 | $0.02/GB NA/EU -> $400 | shared-cpu-1x 1 GB $6.70; volumes $0.15/GB; Managed PG from $38 + $0.28/GB; IPv4 $2; no free tier, $1 trial **[V]**. RAM price rose 20% on 2026-10-01 **[3P]** | [fly pricing](https://docs.fly.io/about/pricing) |
| Railway Hobby + R2 | ~30 | ~80+ | $0.05/GB -> ~$1,000 | RAM $10/GB-mo, volume $0.15/GB, $5 plan includes $5 of usage **[3P]** | [budgetforge](https://www.budgetforge.dev/tools/railway-pricing-2026), [temps.sh](https://temps.sh/blog/railway-pricing-2026) |
| Render + R2 | ~20-45 | ~100+ | ~$0.15/GB -> ~$3,000 **[UNV]** | Starter web $7 (512 MB); worker $7-25 (sources conflict); Basic PG ~$6 is too small for 20 GB **[UNV]**. The official page wouldn't render pricing | [render pricing](https://render.com/pricing), [livemy.app](https://livemy.app/blog/render-pricing) |
| **Azure on the nonprofit grant** (fallback) | ~35-50 billed / **$0 cash** | ~60-120 billed / $0 cash while the grant covers it | ~$0.087/GB after 100 GB -> ~$1,730 | App Service Linux B1 (1c/1.75G) ~$13 **[3P]**; F1 = 60 CPU-min/day, no SSL on custom domains, "not supported" for production **[V]**; PG Flexible B1ms ~$12 + storage **[3P]**; Container Apps free grant 180k vCPU-s + 360k GiB-s + 2M requests/mo per subscription **[3P, MS localized pages]** | [App Service Linux](https://azure.microsoft.com/en-us/pricing/details/app-service/linux/), [Bytebase B1ms](https://www.bytebase.com/dbcost/azure-flexible/instance/B1ms/), [Container Apps](https://azure.microsoft.com/en-us/pricing/details/container-apps/), [bandwidth](https://azure.microsoft.com/pricing/details/bandwidth/) |
| Oracle Cloud Always Free (Arm) | $0 | n/a | n/a | A1 free allowance **halved to 2 OCPU / 12 GB from 2026-08-18** **[3P]**; idle instances reclaimed (95th-pct CPU < 20% over 7 days) **[V]**; "out of host capacity" errors common. OK for a free staging box, not prod | [Oracle Always Free](https://docs.oracle.com/iaas/Content/FreeTier/resourceref.htm), [braindetox](https://braindetox.kr/en/posts/oracle_always_free_tier_reduced_2026.html) |
| Neon / Supabase free Postgres | $0 | n/a | n/a | Neon free 1 GB/project, 100 CU-h **[V]**; Supabase free 500 MB, pauses after 7 days **[3P]**. Neither fits 5-20 GB. Paid: Supabase Pro $25 (8 GB disk, then $0.125/GB) **[3P]**; Neon Launch ~$15-30 usage-based **[UNV]** | [Neon FAQ](https://neon.com/faqs/free-plan-limits-and-quotas), [Supabase KB](https://supabase.com/kb/faqs/platform/database-only-cost), [makerkit](https://makerkit.dev/blog/saas/supabase-pricing) |

### Storage and CDN

| Option | Storage | Egress | Ops | Notes | Source |
|---|---|---|---|---|---|
| **Cloudflare R2** | $0.015/GB-mo, first 10 GB free | **$0, all classes** | Class A $4.50/M, Class B $0.36/M; 1M A + 10M B free | Needs a custom domain for CDN caching (r2.dev isn't cached). **Presigned URLs only work on the S3 endpoint, not custom domains**, so invite-region bundles use 15-min presigned S3 URLs: uncached, still $0 egress **[V]**. Cache max file size is **512 MB** on Free/Pro/Business; larger objects are served from R2 uncached **[V]** | [R2 pricing](https://developers.cloudflare.com/r2/pricing/), [presigned](https://developers.cloudflare.com/r2/data-access/s3-api/presigned-urls/) |
| Backblaze B2 | $6.95/TB-mo (up from $6 on 2026-05-01), first 10 GB free | free up to 3x stored, then $0.01/GB; free to Cloudflare | API calls free since 2026-05 | Good second provider for backups | [Upstash B2 2026](https://upstash.com/blog/backblaze-b2-pricing-explained-2026) **[3P]** |
| Hetzner Object Storage | €6.49/mo base, includes 1 TB storage + 1 TB egress, then €1/TB | | | Degraded/timeouts reported in mid-2026 **[3P]** | [sliplane](https://sliplane.io/blog/cheap-object-storage-providers-europe) |

R2 at this app's sizes: bundles for 12 regions x 500 MB x the last 7 versions ≈ 42 GB, plus 50 GB of images ≈ 92 GB, so (92 - 10) x $0.015 ≈ **$1.25/mo**. Downloads: 10k users x ~10 GETs/mo = 100k Class B, inside the free 10M. Add a lifecycle rule that deletes bundle versions the API no longer keeps.

**Keep every bundle ≤ 512 MB** (ties to the Q-5 bundle size budget). That keeps all of them edge-cached on the free plan. Over 512 MB still works, but every download is served from R2 directly.

My reading of Cloudflare's CDN terms is that large binary downloads should come from R2 (or another Cloudflare storage product), not be proxied from the VPS through the free CDN. That's one more reason bundles go R2 -> custom domain and never through Caddy **[UNV, check the service-specific terms]**.

### Signing key options (Ed25519, ≤ 4 signs/day/region x 12 regions ≈ 1,500 signs/mo)

| Option | $/mo | Ed25519? | What a box compromise gets the attacker | Source |
|---|---|---|---|---|
| **AWS KMS** (`ECC_NIST_EDWARDS25519`, 2 keys: current + next for rotation) | ~$2 ($1/key) + well under $0.10 for signs | yes, since 2025-11-07, all regions **[V]** | Can sign while they hold the signer's AWS credential; **can't exfiltrate the key**; every Sign shows up in CloudTrail; revoke = disable the IAM key | [AWS announcement](https://aws.amazon.com/about-aws/whats-new/2025/11/aws-kms-edwards-curve-digital-signature-algorithm/) |
| Google Cloud KMS (software protection level) | ~$0.12 (2 key versions x $0.06) + ops | yes (EC_SIGN_ED25519) | Same as AWS | [GCP KMS pricing](https://cloud.google.com/kms/pricing) **[3P for the rates]** |
| Azure Key Vault | Standard tier is cheap, but... | **no.** Ed25519 was a 2022 Managed HSM preview that the stable SDK removed **[3P]**. Using it means re-specifying signatures as ECDSA P-256 across iOS and the API | n/a | [azure-sdk-for-net 4.5.0](https://github.com/Azure/azure-sdk-for-net/releases/tag/Azure.Security.KeyVault.Keys_4.5.0) |
| age/sops-encrypted key file on the VPS | $0 | yes | **The key itself**: root on the box = permanent forgery until every iOS client ships a new pinned key. The ADR-11 rule "only the signer role has `Sign`" collapses to Unix-user separation on the same machine | n/a |

Pick AWS KMS at ~$2/mo. It's the cheapest way to keep ADR-11's guarantee that the key can't leave. The signer authenticates either with an IAM access key mounted only into the signer container, or with IAM Roles Anywhere (an X.509 cert, no long-lived key). Honest limit: on one VPS, root can still read the signer's credential and sign until it's revoked. The upgrade later is to run the signer on its own box: an OVH VPS-1 at $4.54, or a fly.io 256 MB machine at $2.19. The signer re-downloading 500 MB from R2 costs nothing (R2 egress $0, fly ingress free), and the public-prefix copy is a server-side `CopyObject`.

### Nonprofit programs

- **Microsoft / Azure:** "$2,000 (USD) in Azure services credits per year" for eligible nonprofits **[V, microsoft.com/nonprofits/azure]**. Renewal terms aren't stated on the page, so treat it as yearly and re-confirmed. Requires registering and verifying the org.
- **GitHub for Nonprofits:** free GitHub Team plan for a 501(c)(3) or equivalent that is non-governmental, non-academic, non-commercial, non-political and has no religious affiliation. Support applies it by hand **[V, docs.github.com/en/nonprofit]**. The repo is public (D-14), so Actions minutes and GHCR are free regardless.
- **Cloudflare Project Galileo:** gives the Business plan to at-risk public-interest groups (human rights, civil society, journalism, democracy), approved through partner orgs **[V, cloudflare.com/galileo]**. A botanical key app probably doesn't qualify. It doesn't need to: the free plan plus R2 covers everything here.
- AWS and Google also run nonprofit credit programs (TechSoup, Google for Nonprofits) **[UNV, not checked]**. Worth asking about, since a small AWS credit would cover the KMS cost for years.

## Render mode for the Blazor app

| Surface | Mode | Why |
|---|---|---|
| Public keying pages, species pages, shareable couplet URLs | **Static SSR** + enhanced navigation + stream rendering; plain `<form>` posts for choosing a lead | No circuit, no WebSocket. Anonymous HTML can be cached at Cloudflare for 60 s. One 4-vCPU box serves thousands of req/s |
| Editor / reviewer tools (flag queue, matrix-cell editor, invites admin) | `@rendermode InteractiveServer` **per page** | Only team members (tens of people) hold circuits. Rich editing without shipping WASM |
| Anything else | Not WASM / Auto | WASM moves the runtime download to phones and adds a second build path; Auto mode needs both. Keyers mostly use the iOS app anyway |

Use `PersistentComponentState` on the interactive pages so prerender plus circuit start doesn't run `OnInitializedAsync` twice. With a single instance there are no sticky sessions to worry about. When scaling out later, the interactive pages need affinity (Caddy `lb_policy cookie`); the static pages don't.

## Recommendation: monthly total

| Line | Beta | ~10k users |
|---|---|---|
| OVH US VPS (VPS-2 4c/8G -> VPS-4 8c/24G) | $8.50 (≈$10 month-to-month **[UNV]**) | $23.37 |
| Cloudflare free plan (DNS, proxy, cache, TLS at the edge) | $0 | $0 |
| R2 (bundles + images; egress $0) | ~$0.50 | ~$1.25 |
| B2 (pgBackRest / WAL-G target, 30-day retention of ~20 GB DB) | ~$0.50 | ~$1 |
| AWS KMS Ed25519 x2 | ~$2 | ~$2 |
| Domain (amortized) | ~$1 | ~$1 |
| Uptime checks (UptimeRobot or Better Stack free tiers) | $0 | $0 |
| Optional: second VPS-1 as Postgres streaming replica / warm standby | n/a | $4.54 |
| **Total** | **≈ $13** | **≈ $29-34** |

At 10k users, sizing VPS-4's 24 GB of RAM leaves Postgres `shared_buffers` 6 GB, the effective cache holds the whole 20 GB DB, and there's headroom for 2 parallel bundle builds. If the box gets CPU-bound, move workers to their own VPS-2 (+$8.50) before splitting Postgres out.

## Fallback: Azure on the grant

Use this when the grant is approved and nobody wants to run Postgres, or when OVH has a bad stretch.

- App Service Linux B1 (~$13), one instance with Always On. Blazor static SSR + API.
- Azure Database for PostgreSQL Flexible B1ms (~$12 + ~32 GB storage). Managed PITR backups are included up to 100% of provisioned storage **[3P]**. Watch out: burstable CPU credits run out during long extraction jobs, so step up to B2s if they do.
- Container Apps consumption plan for the workers, scaled to zero between jobs. The 180k vCPU-s free grant covers ~50 h of 1 vCPU per month. Fine for workers, **not** for Blazor Server, where scale-to-zero kills circuits.
- **R2 stays the bundle and image store** (Azure egress ~$0.087/GB). AWS KMS stays the signer key (no Ed25519 in Key Vault).
- Cost: ~$35-50/mo billed at beta, ~$60-120 at 10k, all inside the $2,000/yr ≈ $167/mo grant. If the grant lapses, that's real cash, and 2-4x the primary.

The cash-cheapest *managed* alternative is fly.io: app + worker 1 GB machines + Postgres on a volume ≈ $25/mo, or ~$58 with Fly Managed Postgres Basic ($38). Bundles still go on R2.

## Deploy shape (primary)

```
                 Cloudflare (free): DNS, proxy, WAF, cache static SSR HTML 60s, assets 1y
   app.example.org ─────────┐                     bundles.example.org / img.example.org
                            v                                   │ (R2 custom domain, edge-cached ≤512 MB)
   OVH US VPS (Ubuntu 24.04, Docker Compose, ufw: 80/443 from Cloudflare IPs only, SSH via Tailscale)
   ┌───────────────────────────────────────────────────────────────────────────┐
   │ caddy        :443  TLS = Cloudflare Origin CA cert (or Let's Encrypt)      │
   │   └─> web    ASP.NET Core .NET 10: Blazor (static SSR + per-page           │
   │              InteractiveServer for editors) + /v1 JSON API                 │
   │ worker       .NET 10 BackgroundService jobs: imports, extraction,          │
   │              bundle builds -> writes R2 private prefix (no Sign)           │
   │ signer       own compose project + unix user; only container with the AWS  │
   │              credential (KMS Sign), R2 public-prefix write, CDN purge token │
   │ postgres:17  volume on NVMe; pgBackRest/WAL-G -> B2 (WAL + nightly full)   │
   └───────────────────────────────────────────────────────────────────────────┘
        OVH daily VPS backup (included) = second, coarse restore point
```

- **Build:** GitHub Actions builds `linux/amd64` images and pushes them to GHCR (free for a public repo). The deploy job SSHes in as a `deploy` user and runs `docker compose pull && docker compose up -d`.
- **Signer deploys** use the separate `signer-deploy` environment from ADR-11, which updates only the `signer` compose project. The `ops` environment has no access to that project's directory or its env file.
- **Job queue:** engineering.md assumes pg-boss (Node). A .NET app needs a Postgres-backed equivalent. Hangfire with Hangfire.PostgreSql, or a small `SELECT ... FOR UPDATE SKIP LOCKED` table, keeps "no Redis, no extra service". The signer's `pg_advisory_lock(hash(region_id))` works the same from Npgsql.
- **Memory plan on 8 GB:** Postgres 2 GB `shared_buffers`, web ~0.5-1 GB, worker 1-2 GB peak during a build, signer ~200 MB, Caddy ~50 MB. Set a container `mem_limit` on the worker so a runaway build can't OOM Postgres.
- **Restore drill:** monthly, restore B2 -> a throwaway VPS (or the Oracle free box) and run the app's smoke test against it. Backups that have never been restored don't count.
- **Location:** OVH US East (Vint Hill, VA). Users are US-wide, and bundles come from Cloudflare's edge anyway.

## Open questions

1. **Bundle fetch policy on iOS.** Weekly on Wi-Fi vs every manifest change. It's free on R2, but it's battery and cellular data for users, and the cost if bundles ever leave R2. Needs a call.
2. **Grant eligibility.** Is the org a registered 501(c)(3)? That decides whether the Azure $2k/yr and GitHub Team offers are real.
3. **Signer on its own box at beta?** +$2-5/mo buys real isolation from the app and workers.

# Deploy: one cheap VPS

Shape (full reasoning: the plan's `research/hosting.md`): one **OVHcloud US VPS-2** (4 vCPU / 8 GB / 75 GB NVMe, about
$8.50-10/mo) runs Docker Compose with **Caddy + web app + worker + Postgres** (+ the signer later). Region bundles and
images live on **Cloudflare R2** (egress $0) behind a custom domain; Postgres backups go to **Backblaze B2**; the bundle
signing key is an **AWS KMS Ed25519** key that never leaves KMS. Beta total about $13/mo.

```
Cloudflare (DNS, proxy, cache) ──► VPS :443 Caddy ──► app:8080 (Blazor static SSR + /api)
                                                   └─ worker (jobs) ─► signer (KMS Sign, later)
                                     postgres (internal only) ──► B2 (dumps, WAL)
bundles.example.org / img.example.org ──► R2 (never through the VPS)
```

## Files

| File | What |
|---|---|
| `compose.prod.yml` | Caddy, Postgres, one-shot `db-roles` then `migrate`, `app`, `worker`; images from GHCR by `FIELDKEY_IMAGE_TAG` |
| `Caddyfile` | TLS, security headers, cache headers, Cloudflare-only `trusted_proxies` (real client IP from `CF-Connecting-IP`), proxy to `app:8080` with `/readyz` health checks |
| `../db/roles/*.sql` | One Postgres role per service, applied by `db-roles` as the superuser on every `up` (idempotent) |
| `.env` (on the VPS only) | Real values for the variables in the repo's `.env.example` "Deploy" section. `chmod 600`, never in git |

## First deploy

1. VPS: Ubuntu 24.04, Docker Engine + compose plugin, a non-root deploy user; firewall per "Origin firewall" below.
2. `mkdir -p /srv/fieldkey/db && cd /srv/fieldkey`; copy `compose.prod.yml` and `Caddyfile` here and the repo's
   `db/roles/` to `/srv/fieldkey/db/roles/`.
3. Write `.env` from `.env.example` (Deploy + Database sections): `POSTGRES_PASSWORD` plus `FIELDKEY_DB_OWNER_PASSWORD`,
   `FIELDKEY_DB_WEB_PASSWORD`, `FIELDKEY_DB_WORKER_PASSWORD` (four different long random values), `FIELDKEY_DOMAIN`,
   `ACME_EMAIL`, `FIELDKEY_IMAGE_TAG` (a sha CI pushed to GHCR).
4. `docker compose -f compose.prod.yml --env-file .env up -d` then `curl -fsS https://$FIELDKEY_DOMAIN/readyz`.
5. Cloudflare: proxied A record to the VPS, SSL "Full (strict)", cache rule for HTML 60 s on anonymous pages.

## Origin firewall: 80/443 from Cloudflare only

Caddy trusts `CF-Connecting-IP` only from Cloudflare's ranges, but the origin should not answer anyone else on 80/443
at all: a direct hit skips Cloudflare's cache, WAF and rate limits. Allow 80/443 (TCP, and UDP 443 for HTTP/3) only
from <https://www.cloudflare.com/ips-v4> and <https://www.cloudflare.com/ips-v6>. Port 22 is not opened to the
internet at all: SSH listens only on the Tailscale interface (`ufw allow in on tailscale0 to any port 22`, no public
22 rule; in the OVH Edge Network Firewall, deny TCP 22).

- **Easiest: OVH's network firewall** (Control panel -> Bare Metal Cloud -> IP -> the VPS IP -> "Edge Network
  Firewall"): one "accept TCP 80,443 from <range>" rule per Cloudflare range, then a final "deny TCP 80,443". It
  filters before traffic reaches the VPS, so Docker can't bypass it.
- **On the VPS:** `ufw` alone does NOT cover these ports, because Docker publishes them with its own iptables rules
  ahead of ufw's. Filter in the `DOCKER-USER` chain instead, e.g. (as root, persisted with `iptables-persistent`):

  ```bash
  ipset create cf4 hash:net; for r in $(curl -fsS https://www.cloudflare.com/ips-v4); do ipset add cf4 "$r"; done
  iptables -I DOCKER-USER -p tcp -m multiport --dports 80,443 -m set ! --match-set cf4 src -j DROP
  iptables -I DOCKER-USER -p udp --dport 443 -m set ! --match-set cf4 src -j DROP
  # same with ipset `cf6 hash:net family inet6` + ip6tables for IPv6
  ```

When Cloudflare changes its ranges, update both the firewall and `trusted_proxies` in `Caddyfile`.

## Release and rollback

- Release: CI builds `fieldkey-web` and `fieldkey-worker` images tagged with the git sha (deploy workflow: deferred,
  see `docs/READINESS.md`). On the VPS: set `FIELDKEY_IMAGE_TAG`, run the `up -d` above. `migrate` runs first; the
  app starts only if it exits 0.
- Rollback: set `FIELDKEY_IMAGE_TAG` back to the previous sha, same command. Migrations are forward-only, so every
  migration must keep the previous release working for one release (add columns nullable, drop in a later release).

## Secrets: what goes where

| Secret | Where it lives | Who reads it |
|---|---|---|
| `POSTGRES_PASSWORD` (bootstrap superuser) | VPS `.env` | postgres, db-roles (and backups) only |
| `FIELDKEY_DB_OWNER_PASSWORD` / `_WEB_` / `_WORKER_` (roles `fieldkey_owner`, `fieldkey_web`, `fieldkey_worker`; none superuser) | VPS `.env` | db-roles (sets them), then migrate / app / worker, each only its own |
| `R2_ACCESS_KEY_ID` / `R2_SECRET_ACCESS_KEY` (scoped token: the two buckets only) | VPS `.env` | worker (uploads), later the API for presigned invite-region URLs |
| `B2_KEY_ID` / `B2_APPLICATION_KEY` (scoped: backup bucket, write-only if possible) | VPS `.env` | backup job only |
| `AWS_ACCESS_KEY_ID` / `AWS_SECRET_ACCESS_KEY` (IAM user allowed only `kms:Sign` + `kms:GetPublicKey` on the two key ARNs) | VPS `.env`, mounted into the **signer only** | signer |
| `OTEL_EXPORTER_OTLP_HEADERS` | VPS `.env` | app, worker |

Nothing secret is ever in git, an image, or a CI log. GitHub Actions needs no deploy secret while deploys are by hand.
Honest limit (hosting.md): root on the VPS can read the signer's AWS credential and sign until it's revoked, but can't
take the key itself; every Sign shows in CloudTrail.

## Backups (B2)

Nightly `pg_dump -Fc` from the postgres container, piped to B2 with 30-day retention (`rclone` or `b2` CLI in a cron
container), plus OVH's included daily VPS backup. The job and its restore drill are deferred until there's data worth
keeping (`docs/READINESS.md`); restore steps go in `docs/runbooks/` with it.

## Monitoring

- Liveness `/healthz` (process up), readiness `/readyz` (Postgres answers). Caddy and an external uptime check
  (UptimeRobot / Better Stack free tier) probe `/readyz`.
- Logs: JSON lines on stdout -> `docker compose logs`; set `OTEL_EXPORTER_OTLP_ENDPOINT` (+ headers) to ship logs,
  traces and metrics to Grafana Cloud's free tier.

# Deployment

One OVHcloud US VPS-2 running Docker Compose: Caddy, web app, worker, Postgres (signer later). Bundles and images on
Cloudflare R2, backups on Backblaze B2, signing key in AWS KMS. About $13/mo at beta (GUESS). Caddy fronts the API the
iOS app calls (`/v1`) and the team-only console (`/team`); the VPS serves no public keying pages and runs no photo
inference (iOS only for now; photo help runs on the phone, D-32).

Everything operational is in `deploy/README.md`: first deploy, release, **rollback** (set the previous
`FIELDKEY_IMAGE_TAG`, `docker compose up -d`), which secret goes where, backups, monitoring. Runbook:
`docs/runbooks/rollback.md`. Cost and vendor reasoning: the plan's `research/hosting.md`.

Release rules: images are immutable and tagged by git sha; migrations run first (`migrate` service) and must keep the
previous release working for one release.

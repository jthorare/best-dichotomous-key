# Runbook: roll back a bad release

Symptom: `/readyz` failing, error rate up, or a broken page after a deploy.

1. SSH to the VPS: `cd /srv/fieldkey`.
2. Find the previous tag: `grep FIELDKEY_IMAGE_TAG .env` (current) and the last good sha from the GHCR package page
   or `docker image ls ghcr.io/jthorare/fieldkey-web`.
3. Edit `.env`: `FIELDKEY_IMAGE_TAG=<previous sha>`.
4. `docker compose -f compose.prod.yml --env-file .env up -d` (the `migrate` step is a no-op for an older image:
   migrations are forward-only and the previous release still works on the newer schema).
5. Check: `curl -fsS https://$FIELDKEY_DOMAIN/readyz` and `docker compose -f compose.prod.yml logs --since 5m app`.
6. If a migration itself is the problem: don't hand-edit the schema; ship a new forward migration that undoes it.

Database restore (from B2 dumps) gets its own runbook with the backup job (deferred: `docs/READINESS.md`).

#!/usr/bin/env bash
# setup.sh — one-command setup from a fresh clone (the conventional root entry point). Delegates to scripts/dev-up:
# Docker only; starts Postgres, migrates, loads the synthetic fixture, runs web + worker. Flags pass through
# (--db-only, --check, --down).
exec "$(cd "$(dirname "$0")" && pwd)/scripts/dev-up" "$@"

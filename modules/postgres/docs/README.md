# PostgreSQL Infrastructure Module

This module provides a reusable PostgreSQL instance running in Docker with:

- Pinned PostgreSQL version (configured via `.env`).
- Local bind-mounted storage under `docker-volume/data`.
- Healthcheck configuration.
- Makefile-driven lifecycle (`init`, `up`, `test`, `down`, `clean`).
- Simple smoke test using `psql` (`SELECT 1`).

## Quick Start

```bash
# From repo root
cd modules/postgres

# Prepare env and pull images
make init

# Start PostgreSQL
make up

# Run health and smoke test
make test

# Optional: open psql shell into the DB
make psql

# Stop PostgreSQL
make down

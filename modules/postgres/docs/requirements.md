---

# PostgreSQL Module – Requirements

## Business / Functional Intent

- Provide a standalone PostgreSQL instance that can be:
  - Started and stopped via Makefile and Docker Compose.
  - Reused across multiple application projects.
  - Used as the source database for future modules (e.g., Debezium CDC).

- Keep the module self-contained so it can be cloned and used without the rest of the series.

## Non-Functional Requirements

- Deterministic setup:
  - Explicit PostgreSQL image version (no `latest`).
  - Single, documented port with override capability via `.env`.

- Persistence:
  - Data stored under `docker-volume/data` inside the module.
  - Safe cleanup via `make clean` only after explicit confirmation.

- Observability:
  - Docker healthcheck using `pg_isready`.
  - Smoke test using `psql` (`SELECT 1`).

- Security:
  - Credentials defined in `.env` (not committed).
  - `.env.example` provided for reference.

- Portability:
  - No external dependencies beyond Docker and Docker Compose.
  - No hard-coded host paths; everything relative to the module root.

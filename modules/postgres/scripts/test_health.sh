#!/usr/bin/env bash
set -euo pipefail

ENV_FILE="${1:-.env}"
MODE="${2:-health}"

if [ ! -f "$ENV_FILE" ]; then
  echo "Env file '$ENV_FILE' not found. Run 'make init' first."
  exit 1
fi

# shellcheck disable=SC2046
export $(grep -v '^\s*#' "$ENV_FILE" | xargs)

CONTAINER_NAME="${POSTGRES_CONTAINER_NAME:-infra_postgres}"

echo "Using container: ${CONTAINER_NAME}"
echo "Checking health status..."

HEALTH_STATUS=$(docker inspect \
  --format='{{.State.Health.Status}}' \
  "${CONTAINER_NAME}" 2>/dev/null || echo "not_found")

if [ "$HEALTH_STATUS" != "healthy" ]; then
  echo "Container health status: ${HEALTH_STATUS}"
  echo "Hint: check logs with 'make logs' or 'docker logs ${CONTAINER_NAME}'"
  exit 1
fi

echo "Container is healthy."

if [ "$MODE" = "--psql" ]; then
  echo "Opening psql shell..."
  docker exec -it "${CONTAINER_NAME}" \
    psql -U "${POSTGRES_USER}" -d "${POSTGRES_DB}"
  exit 0
fi

echo "Running smoke test: SELECT 1;"

docker exec -i "${CONTAINER_NAME}" \
  psql -U "${POSTGRES_USER}" -d "${POSTGRES_DB}" \
  -c "SELECT 1;" >/dev/null

echo "Smoke test passed."

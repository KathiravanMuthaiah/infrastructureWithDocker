#!/usr/bin/env bash
set -euo pipefail

ENV_FILE="${1:-.env}"

if [ ! -f "$ENV_FILE" ]; then
  echo "Env file '$ENV_FILE' not found. Run 'make init' first."
  exit 1
fi

# Load env (ignore comments / empty lines)
# shellcheck disable=SC2046
export $(grep -v '^\s*#' "$ENV_FILE" | grep -v '^\s*$' | xargs)

KAFKA_CONTAINER_NAME="${KAFKA_CONTAINER_NAME:-kafka-bank}"
ZOOKEEPER_CONTAINER_NAME="${ZOOKEEPER_CONTAINER_NAME:-zookeeper-bank}"
KAFKA_LISTENER_PORT="${KAFKA_LISTENER_PORT:-9092}"
ZOOKEEPER_CLIENT_PORT="${ZOOKEEPER_CLIENT_PORT:-2181}"

echo "Using containers:"
echo "  Kafka     : ${KAFKA_CONTAINER_NAME} (port ${KAFKA_LISTENER_PORT})"
echo "  Zookeeper : ${ZOOKEEPER_CONTAINER_NAME} (port ${ZOOKEEPER_CLIENT_PORT})"
echo

# -------- Healthcheck: container state --------
check_container_health() {
  local name="$1"
  local label="$2"

  local status
  status=$(docker inspect --format='{{.State.Health.Status}}' "$name" 2>/dev/null || echo "no_healthcheck")

  if [ "$status" = "healthy" ]; then
    echo "[OK] $label container health: $status"
  elif [ "$status" = "no_healthcheck" ]; then
    echo "[WARN] $label container has no Docker healthcheck. Skipping health status check."
  else
    echo "[ERROR] $label container health: $status"
    echo "Hint: docker logs $name"
    exit 1
  fi
}

echo "Checking Docker health status..."
check_container_health "$KAFKA_CONTAINER_NAME" "Kafka"
check_container_health "$ZOOKEEPER_CONTAINER_NAME" "Zookeeper"
echo

# -------- Kafka sanity: list topics --------
echo "Running Kafka topic list sanity check..."
docker exec -i "$KAFKA_CONTAINER_NAME" \
  kafka-topics.sh --bootstrap-server "localhost:${KAFKA_LISTENER_PORT}" --list || {
    echo "[ERROR] Failed to list Kafka topics."
    exit 1
  }

# -------- Zookeeper sanity: ruok --------
echo "Running Zookeeper sanity check (ruok)..."
docker exec -i "$ZOOKEEPER_CONTAINER_NAME" \
  bash -c "echo ruok | nc localhost ${ZOOKEEPER_CLIENT_PORT} || exit 1" | grep -q "imok" \
  && echo "[OK] Zookeeper responded with 'imok'" \
  || { echo "[ERROR] Zookeeper did not respond with 'imok'"; exit 1; }
echo


echo "[OK] Kafka topic list command executed successfully."
echo
echo "Health + smoke checks completed successfully."


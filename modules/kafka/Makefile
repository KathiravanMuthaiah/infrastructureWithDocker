# Kafka module Makefile

# ---- Config ----
ENV_FILE      ?= .env
COMPOSE_FILE  ?= docker-compose.kafka.yml
PROJECT_NAME  ?= kafka-module

DC            := docker compose --env-file $(ENV_FILE) -f $(COMPOSE_FILE)

# ---- Phony Targets ----
.PHONY: help init build up down restart logs ps test clean topics-init topics-list

help:
	@echo "Kafka module targets:"
	@echo "  init         - prepare env file, folders, and pull/build images"
	@echo "  build        - build Kafka and Zookeeper images"
	@echo "  up           - start Kafka + Zookeeper in background"
	@echo "  down         - stop containers"
	@echo "  restart      - restart stack"
	@echo "  logs         - follow logs for all services"
	@echo "  ps           - show container status"
	@echo "  test         - run health + smoke checks"
	@echo "  topics-init  - create standard test topics (init-topics.sh)"
	@echo "  topics-list  - list topics using kafka-topics.sh"
	@echo "  clean        - stop stack and delete data volumes (with confirmation)"

init:
	@if [ ! -f "$(ENV_FILE)" ]; then \
	  if [ -f ".env.example" ]; then \
	    echo "Creating $(ENV_FILE) from .env.example"; \
	    cp .env.example $(ENV_FILE); \
	  else \
	    echo "ERROR: .env.example not found. Create it first."; \
	    exit 1; \
	  fi \
	else \
	  echo "$(ENV_FILE) already exists, not overwriting."; \
	fi
		@echo "🔧 Creating folder for kafka and zookeeper"
	mkdir -p ./docker-volume/zookeeper/data
	mkdir -p ./docker-volume/kafka/data
	sudo sh -c 'chown -R 1001:1001 ./docker-volume/kafka'
	sudo sh -c 'chown -R 1001:1001 ./docker-volume/zookeeper'
	sudo sh -c 'chmod -R 775 ./docker-volume/zookeeper/'
	sudo sh -c 'chmod -R 775 ./docker-volume/kafka/'
	@echo "Pulling / building images (if required)..."
	@$(DC) pull || true
	@$(DC) build --pull

build:
	@$(DC) build --pull

up:
	@$(DC) up -d

down:
	@$(DC) down

restart: down up

logs:
	@$(DC) logs -f

ps:
	@$(DC) ps

test:
	@./scripts/test_health.sh $(ENV_FILE)

topics-init:
	@./init/init-topics.sh

topics-list:
	@if [ ! -f "$(ENV_FILE)" ]; then \
	  echo "Env file $(ENV_FILE) not found. Run 'make init' first."; \
	  exit 1; \
	fi; \
	. "$(ENV_FILE)"; \
	KAFKA_CONTAINER_NAME="$${KAFKA_CONTAINER_NAME:-kafka-bank}"; \
	KAFKA_LISTENER_PORT="$${KAFKA_LISTENER_PORT:-9092}"; \
	echo "Listing topics via $$KAFKA_CONTAINER_NAME on port $$KAFKA_LISTENER_PORT"; \
	docker exec -it "$$KAFKA_CONTAINER_NAME" \
	  kafka-topics.sh --bootstrap-server localhost:$$KAFKA_LISTENER_PORT --list || true

clean:
	@echo "WARNING: This will stop Kafka + Zookeeper and DELETE docker-volume data."
	@read -p "Continue? (y/N) " ans; \
	if [ "$$ans" = "y" ] || [ "$$ans" = "Y" ]; then \
	  $(DC) down; \
	  rm -rf docker-volume/kafka docker-volume/zookeeper; \
	  echo "Data removed."; \
	else \
	  echo "Aborted."; \
	fi


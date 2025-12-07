# PostgreSQL module Makefile

COMPOSE_FILE := infra/docker-compose.yml
DOCKER_COMPOSE := docker compose -f $(COMPOSE_FILE)
ENV_FILE ?= .env

.PHONY: help init up down logs test clean psql

help:
	@echo "PostgreSQL module"
	@echo "Targets:"
	@echo "  init  - prepare env and folders"
	@echo "  up    - start postgres container"
	@echo "  down  - stop postgres container"
	@echo "  logs  - tail container logs"
	@echo "  test  - run health/smoke test"
	@echo "  clean - stop and remove data after confirmation"
	@echo "  psql  - open psql shell into the database"

init:
	@if [ ! -f "$(ENV_FILE)" ]; then \
	  echo "Creating $(ENV_FILE) from .env.example"; \
	  cp .env.example $(ENV_FILE); \
	else \
	  echo "$(ENV_FILE) already exists, skipping copy."; \
	fi
	@mkdir -p docker-volume/data
	@echo "Pulling images..."
	@$(DOCKER_COMPOSE) --env-file $(ENV_FILE) pull

up:
	@$(DOCKER_COMPOSE) --env-file $(ENV_FILE) up -d

down:
	@$(DOCKER_COMPOSE) --env-file $(ENV_FILE) down

logs:
	@$(DOCKER_COMPOSE) --env-file $(ENV_FILE) logs -f

test:
	@./scripts/test_health.sh $(ENV_FILE)

clean:
	@read -p "This will stop the container and DELETE docker-volume/data. Continue? (y/N) " ans; \
	if [ "$$ans" = "y" ] || [ "$$ans" = "Y" ]; then \
	  $(DOCKER_COMPOSE) --env-file $(ENV_FILE) down; \
	  rm -rf docker-volume/data; \
	  echo "Data directory removed."; \
	else \
	  echo "Aborted."; \
	fi

psql:
	@./scripts/test_health.sh $(ENV_FILE) --psql

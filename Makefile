# Root Makefile - dispatches to module Makefiles
MODULE ?=
MODULES := $(shell ls -1 modules)

.PHONY: help list init up test down clean

help:
	@echo "Usage: make <target> MODULE=<name>"
	@echo "Targets: init, up, test, down, clean"
	@echo "Available modules:"
	@$(MAKE) list

list:
	@ls -1 modules

init up test down clean:
	@if [ -z "$(MODULE)" ]; then \
	  echo "Error: MODULE not specified. Use: make $@ MODULE=<name>"; \
	  echo "Available modules:"; ls -1 modules; \
	  exit 2; \
	fi
	@$(MAKE) -C modules/$(MODULE) $@


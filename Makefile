PHP_VERSION ?= 8.4
ALPINE_VERSION ?= 3.25
VERSION ?= $$(git rev-parse --verify HEAD)
USER = $(shell id -u)
ARGS = $(filter-out $@,$(MAKECMDGOALS))
PROJECT_NAME = registry

# https://marmelab.com/blog/2016/02/29/auto-documented-makefile.html
.PHONY: help fpm-build cli-build
.DEFAULT_GOAL := help

help: ## Display this help screen
	@awk 'BEGIN {FS = ":.*##"; printf "\nUsage:\n  make \033[36m<target>\033[0m\n"} /^[a-zA-Z_-]+:.*?##/ { printf "  \033[36m%-15s\033[0m %s\n", $$1, $$2 } /^##@/ { printf "\n\033[1m%s\033[0m\n", substr($$0, 5) } ' $(MAKEFILE_LIST)

# Спец-правило, чтобы Makefile не ругался на неизвестные команды (аргументы)
%:
	@:
	
## AI

-include .agents/agent.mk
-include .perplexity/Makefile
-include .perplexity/herdr.mk
	
##@ plugins

REGISTRY ?= ghcr.io/kuaukutsu/php
PLATFORMS ?= linux/amd64,linux/arm64
BUILDER ?= multi

fpm-build: _builder ## build php fpm
	$(MAKE) _build VARIANT=fpm

cli-build: _builder ## build php cli
	$(MAKE) _build VARIANT=cli

_build:
	docker buildx build \
		--builder $(BUILDER) \
		--platform "$(PLATFORMS)" \
		--build-arg PHP_VERSION=$(PHP_VERSION) \
		--build-arg ALPINE_VERSION=$(ALPINE_VERSION) \
		--build-arg VARIANT=$(VARIANT) \
		--target $(VARIANT) \
		--tag $(REGISTRY):$(PHP_VERSION)-$(VARIANT) \
		--push \
		./php

_builder:
	@docker buildx inspect $(BUILDER) >/dev/null 2>&1 \
	  || docker buildx create --name $(BUILDER) --driver docker-container --bootstrap

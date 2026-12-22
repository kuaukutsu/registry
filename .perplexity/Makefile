.PHONY: pplx pplx_backup pplx_restore

PPLX_IMAGE ?= pplx-cli:$(AGENT_PROJECT_ID)
PPLX_NAME ?= pplx-$(PROJECT_NAME)

##@ PERPLEXITY

pplx: _pplx_volume_create agent-vpn-check agent_secrets ## perplexity
	@docker build \
	  --build-arg UID=$(USER) \
	  --build-arg WORKDIR=/app \
	  --target agent \
	  -t "$(PPLX_IMAGE)" .perplexity; \
	rc=0; \
	docker run --init --rm -it \
	  -u "$(USER)" \
	  --network "container:$(AGENT_VPN_CONTAINER)" \
	  --mount "type=bind,src=$(AGENT_VPN_RESOLVE_CONF),dst=/etc/resolv.conf,readonly" \
	  --tmpfs "/home/node/.docker:uid=$(USER),gid=$(USER),mode=0700" \
	  --name $(PPLX_NAME) \
	  -v "$(AGENT_SECRETS_DIR):/run/secrets:ro" \
	  -v "$(PPLX_NAME)_data:/home/node" \
	  -v "$$(pwd):/app" \
	  -e PPLX_HOME=/home/node/ \
	  -w /app \
	  "$(PPLX_IMAGE)" || rc=$$?; \
	rm -rf "$(AGENT_SECRETS_DIR)"; \
	docker image rm -f "$(PPLX_IMAGE)" >/dev/null 2>&1 || true; \
	exit $$rc

pplx_backup:
	mkdir -p .pplx/backup
	docker run --rm -u "$(USER)" \
		-v "$(PPLX_NAME)_data:/data:ro" \
		-v "$(CURDIR)/.perplexity/backup:/backup" \
		-v "$(CURDIR)/.agents/backup.sh:/backup.sh:ro" \
		alpine sh /backup.sh /backup/pplx.tar.gz /data/.perplexity

pplx_restore:
	test -f .perplexity/backup/pplx.tar.gz
	docker run --rm -u "$(USER)" \
		-v "$(PPLX_NAME)_data:/data" \
		-v "$(CURDIR)/.perplexity/backup:/backup:ro" \
		-v "$(CURDIR)/.agents/restore.sh:/restore.sh:ro" \
		alpine sh /restore.sh /backup/pplx.tar.gz /data/.perplexity

# private

_pplx_volume_create:
	docker volume create $(PPLX_NAME)_data

_pplx_volume_remove:
	docker volume rm -f $(PPLX_NAME)_data
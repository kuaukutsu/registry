##@ AI tools

.PHONY: agent_vpn_check agent-vpn-check
agent-vpn-check: agent_vpn_check

AGENT_VPN_CONTAINER ?= agent-vpn
AGENT_VPN_RESOLVE_CONF ?= $(HOME)/.config/agent-vpn/resolv.conf
AGENT_PROJECT_ID := $(shell printf '%s' "$(CURDIR)" | $(if $(shell command -v sha256sum),sha256sum,shasum -a 256) | cut -c1-12)

AGENT_SECRETS_ENC ?= .agents/secrets.enc.env
AGENT_SECRETS_DIR ?= $(TMPDIR)/agent-secrets-$(AGENT_PROJECT_ID)

agent_vpn_check: ## Check the shared VPN before starting an agent
	@test -r "$(AGENT_VPN_RESOLVE_CONF)" && test -s "$(AGENT_VPN_RESOLVE_CONF)" || \
	  { echo "Missing or unreadable VPN DNS file: $(AGENT_VPN_RESOLVE_CONF). Run make vpn-up in the VPN repository."; exit 1; }
	@state=$$(docker inspect -f '{{.State.Running}} {{if .State.Health}}{{.State.Health.Status}}{{else}}none{{end}}' "$(AGENT_VPN_CONTAINER)" 2>/dev/null) || \
	  { echo "VPN container not found. Run make vpn-up in the VPN repository."; exit 1; }; \
	[ "$$state" = 'true healthy' ] || \
	  { echo "VPN not ready ($$state). Check make vpn-status / vpn-logs in the VPN repository."; exit 1; }; \
	actual=$$(docker exec "$(AGENT_VPN_CONTAINER)" cat /run/agent-vpn/resolv.conf) || exit 1; \
	local_dns=$$(cat "$(AGENT_VPN_RESOLVE_CONF)") || exit 1; \
	[ "$$actual" = "$$local_dns" ] || \
	  { echo "VPN DNS file is stale. Run make vpn-up in the VPN repository."; exit 1; }

agent_secrets:
	@rm -rf "$(AGENT_SECRETS_DIR)"; mkdir -p "$(AGENT_SECRETS_DIR)"; chmod 700 "$(AGENT_SECRETS_DIR)"; \
	if [ -f "$(AGENT_SECRETS_ENC)" ] && command -v sops >/dev/null \
	   && sops -d --input-type dotenv --output-type dotenv "$(AGENT_SECRETS_ENC)" > "$(AGENT_SECRETS_DIR)/agent.env" \
	   && [ -s "$(AGENT_SECRETS_DIR)/agent.env" ]; then :; \
	else echo "secrets: пропущены (нет sops, ключа или файла)"; rm -f "$(AGENT_SECRETS_DIR)/agent.env"; fi

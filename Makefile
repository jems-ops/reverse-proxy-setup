# Nginx Reverse Proxy Makefile
.PHONY: help test-basic playbook-deploy install-jenkins setup-reverse-proxy setup-ssl-selfsigned install-sonarqube setup-sonar-proxy vault-edit vault-view vault-decrypt vault-encrypt test-vagrant-connection prepare-external-server install-rocky-deps deploy-external-ssl deploy-external-nginx deploy-external-full test-external-connection clean-all

# Colors
CYAN := \033[36m
GREEN := \033[32m
RESET := \033[0m

# Common variables
INVENTORY := inventory
PLAYBOOKS_DIR := playbooks
VAULT_FILE := .vault-password-file

.DEFAULT_GOAL := help

help: ## Show available commands
	@echo "$(CYAN)Nginx Reverse Proxy - Available Commands$(RESET)"
	@echo ""
	@awk 'BEGIN {FS = ":.*##"} /^[a-zA-Z_0-9-]+:.*?##/ { printf "  $(CYAN)%-25s$(RESET) %s\n", $$1, $$2 }' $(MAKEFILE_LIST)

##@ Local Testing
test-basic: ## Test templates
	@echo "$(CYAN)🧪 Testing templates...$(RESET)"
	@ansible-playbook -i localhost, -c local test_basic.yml
	@echo "$(GREEN)✅ Template test completed$(RESET)"

playbook-deploy: ## Deploy with sudo
	@echo "$(CYAN)🚀 Deploying nginx reverse proxy...$(RESET)"
	@cd playbooks && ansible-playbook -i inventories/localhost deploy-nginx-proxy.yml --ask-become-pass

##@ Vagrant Deployment  
install-jenkins: ## Install Jenkins on node01
	@echo "$(CYAN)🚀 Installing Jenkins...$(RESET)"
	@cd playbooks && ansible-playbook -i ../inventory install-jenkins.yml --vault-password-file ../.vault-password-file

setup-reverse-proxy: ## Setup reverse proxy on node02
	@echo "$(CYAN)🔐 Setting up reverse proxy...$(RESET)"
	@cd playbooks && ansible-playbook -i ../inventory setup-reverse-proxy.yml --vault-password-file ../.vault-password-file

setup-ssl-selfsigned: ## Setup self-signed SSL certificates
	@echo "$(CYAN)🔒 Setting up SSL certificates...$(RESET)"
	@cd playbooks && ansible-playbook -i ../inventory setup-ssl-selfsigned.yml --vault-password-file ../.vault-password-file

install-sonarqube: ## Install SonarQube on node03
	@echo "$(CYAN)📊 Installing SonarQube...$(RESET)"
	@cd playbooks && ansible-playbook -i ../inventory install-sonarqube.yml --vault-password-file ../.vault-password-file

setup-sonar-proxy: ## Setup reverse proxy for SonarQube
	@echo "$(CYAN)🌍 Setting up SonarQube reverse proxy...$(RESET)"
	@cd playbooks && ansible-playbook -i ../inventory setup-sonar-proxy.yml --vault-password-file ../.vault-password-file

##@ Vault Management
vault-edit: ## Edit encrypted vault files
	@echo "$(CYAN)🔐 Editing vault files...$(RESET)"
	@ansible-vault edit group_vars/vagrant_vault.yml --vault-password-file .vault-password-file

vault-view: ## View encrypted vault files
	@echo "$(CYAN)👁️  Viewing vault files...$(RESET)"
	@ansible-vault view group_vars/vagrant_vault.yml --vault-password-file .vault-password-file

vault-decrypt: ## Decrypt vault files (temporary)
	@echo "$(CYAN)🔓 Decrypting vault files...$(RESET)"
	@ansible-vault decrypt group_vars/vagrant_vault.yml --vault-password-file .vault-password-file

vault-encrypt: ## Re-encrypt vault files
	@echo "$(CYAN)🔒 Encrypting vault files...$(RESET)"
	@ansible-vault encrypt group_vars/vagrant_vault.yml --vault-password-file .vault-password-file

test-vagrant-connection: ## Test connection to Vagrant hosts
	@echo "$(CYAN)🔗 Testing Vagrant connection...$(RESET)"
	@ansible -i inventory vagrant -m ping --vault-password-file .vault-password-file

##@ External Server Deployment
test-external-connection: ## Test connection to external server 192.168.92.220
	@echo "$(CYAN)🔗 Testing external server connection...$(RESET)"
	@ansible -i inventory external_test -m ping --ask-pass

prepare-external-server: ## Prepare external server with required dependencies
	@echo "$(CYAN)🔧 Preparing external server dependencies...$(RESET)"
	@ansible-playbook -i $(INVENTORY) $(PLAYBOOKS_DIR)/prepare-external-server.yml --limit external_test --ask-pass --ask-become-pass

install-rocky-deps: ## Install dependencies specifically for Rocky Linux
	@echo "$(CYAN)🏤 Installing Rocky Linux dependencies...$(RESET)"
	@ansible-playbook -i $(INVENTORY) $(PLAYBOOKS_DIR)/install-dependencies-rocky.yml --limit external_test --ask-pass --ask-become-pass

deploy-external-ssl: ## Deploy self-signed SSL to external server
	@echo "$(CYAN)🔒 Deploying SSL certificates to external server...$(RESET)"
	@ansible-playbook -i inventory playbooks/setup-ssl-selfsigned.yml --limit external_test --ask-pass --ask-become-pass

deploy-external-nginx: ## Deploy nginx reverse proxy to external server
	@echo "$(CYAN)🌍 Deploying nginx reverse proxy to external server...$(RESET)"
	@ansible-playbook -i inventory playbooks/setup-reverse-proxy.yml --limit external_test --ask-pass --ask-become-pass

deploy-external-full: ## Deploy both SSL and nginx to external server
	@echo "$(CYAN)🚀 Full deployment to external server...$(RESET)"
	@$(MAKE) prepare-external-server
	@$(MAKE) deploy-external-ssl
	@$(MAKE) deploy-external-nginx
	@echo "$(GREEN)✅ External server deployment completed!$(RESET)"

##@ Cleanup
clean-all: ## Remove all generated files and containers
	@echo "$(CYAN)🧹 Performing complete cleanup...$(RESET)"
	@rm -f /tmp/nginx_*
	@rm -f /tmp/browser_test_*
	@rm -f /tmp/*selfsigned*
	@docker system prune -f > /dev/null 2>&1 || true
	@echo "$(GREEN)✅ Complete cleanup finished$(RESET)"

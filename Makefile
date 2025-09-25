# Nginx Reverse Proxy Makefile
.PHONY: help test-basic playbook-deploy install-jenkins setup-reverse-proxy setup-ssl-selfsigned install-sonarqube setup-sonar-proxy vault-edit vault-view vault-decrypt vault-encrypt test-vagrant-connection prepare-external-server install-rocky-deps deploy-external-ssl deploy-external-nginx deploy-external-full test-external-connection test-nginx-local deploy-nginx-local-ssl deploy-nginx-local-proxy deploy-nginx-local-full deploy-nginx-jenkins-proxy deploy-jenkins-local deploy-jslave-local deploy-nginx-jenkins-local-proxy deploy-nginx-jslave-local-proxy deploy-jenkins-local-full deploy-jslave-local-full test-jenkins-local test-jslave-local clean-all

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

##@ nginx.local Domain Deployment
test-nginx-local: ## Test connection to nginx.local (192.168.92.220)
	@echo "$(CYAN)🔗 Testing nginx.local connection...$(RESET)"
	@ansible -i $(INVENTORY) nginx_local -m ping --ask-pass

deploy-nginx-local-ssl: ## Deploy SSL certificates for nginx.local domain
	@echo "$(CYAN)🔒 Deploying SSL certificates for nginx.local...$(RESET)"
	@ansible-playbook -i $(INVENTORY) $(PLAYBOOKS_DIR)/setup-ssl-selfsigned.yml --limit nginx_local --ask-pass --ask-become-pass

deploy-nginx-local-proxy: ## Deploy nginx reverse proxy for nginx.local domain
	@echo "$(CYAN)🌍 Deploying nginx reverse proxy for nginx.local...$(RESET)"
	@ansible-playbook -i $(INVENTORY) $(PLAYBOOKS_DIR)/setup-reverse-proxy.yml --limit nginx_local --ask-pass --ask-become-pass

deploy-nginx-local-full: ## Full deployment for nginx.local domain
	@echo "$(CYAN)🚀 Full deployment for nginx.local domain...$(RESET)"
	@$(MAKE) deploy-nginx-local-ssl
	@$(MAKE) deploy-nginx-local-proxy
	@echo "$(GREEN)✅ nginx.local deployment completed!$(RESET)"

deploy-nginx-jenkins-proxy: ## Deploy nginx.local as reverse proxy for Jenkins
	@echo "$(CYAN)🛠️  Deploying nginx.local → Jenkins reverse proxy...$(RESET)"
	@ansible-playbook -i $(INVENTORY) $(PLAYBOOKS_DIR)/deploy-nginx-jenkins-proxy.yml --ask-pass --ask-become-pass

##@ Individual Jenkins Server Deployments
test-jenkins-local: ## Test connection to jenkins.local server
	@echo "$(CYAN)🔗 Testing jenkins.local connection...$(RESET)"
	@ansible -i $(INVENTORY) jenkins_local -m ping --ask-pass

test-jslave-local: ## Test connection to jslave.local server
	@echo "$(CYAN)🔗 Testing jslave.local connection...$(RESET)"
	@ansible -i $(INVENTORY) jslave_local -m ping --ask-pass

deploy-jenkins-local: ## Deploy Jenkins to jenkins.local server (192.168.201.11)
	@echo "$(CYAN)🚀 Deploying Jenkins to jenkins.local...$(RESET)"
	@ansible-playbook -i $(INVENTORY) $(PLAYBOOKS_DIR)/deploy-jenkins-local.yml --ask-pass --ask-become-pass

deploy-jslave-local: ## Deploy Jenkins to jslave.local server (192.168.92.221)
	@echo "$(CYAN)🚀 Deploying Jenkins to jslave.local...$(RESET)"
	@ansible-playbook -i $(INVENTORY) $(PLAYBOOKS_DIR)/deploy-jslave-local.yml --ask-pass --ask-become-pass

deploy-nginx-jenkins-local-proxy: ## Configure nginx.local proxy for jenkins.local backend
	@echo "$(CYAN)🌍 Configuring nginx.local → jenkins.local proxy...$(RESET)"
	@ansible-playbook -i $(INVENTORY) $(PLAYBOOKS_DIR)/deploy-nginx-jenkins-local-proxy.yml --ask-pass --ask-become-pass

deploy-nginx-jslave-local-proxy: ## Configure nginx.local proxy for jslave.local backend
	@echo "$(CYAN)🌍 Configuring nginx.local → jslave.local proxy...$(RESET)"
	@ansible-playbook -i $(INVENTORY) $(PLAYBOOKS_DIR)/deploy-nginx-jslave-local-proxy.yml --ask-pass --ask-become-pass

deploy-jenkins-local-full: ## Full deployment: Jenkins on jenkins.local + nginx.local proxy
	@echo "$(CYAN)🚀 Full jenkins.local deployment with proxy...$(RESET)"
	@$(MAKE) deploy-jenkins-local
	@$(MAKE) deploy-nginx-jenkins-local-proxy
	@echo "$(GREEN)✅ jenkins.local deployment completed! Access via https://nginx.local$(RESET)"

deploy-jslave-local-full: ## Full deployment: Jenkins on jslave.local + nginx.local proxy
	@echo "$(CYAN)🚀 Full jslave.local deployment with proxy...$(RESET)"
	@$(MAKE) deploy-jslave-local
	@$(MAKE) deploy-nginx-jslave-local-proxy
	@echo "$(GREEN)✅ jslave.local deployment completed! Access via https://nginx.local$(RESET)"

##@ Cleanup
clean-all: ## Remove all generated files and containers
	@echo "$(CYAN)🧹 Performing complete cleanup...$(RESET)"
	@rm -f /tmp/nginx_*
	@rm -f /tmp/browser_test_*
	@rm -f /tmp/*selfsigned*
	@docker system prune -f > /dev/null 2>&1 || true
	@echo "$(GREEN)✅ Complete cleanup finished$(RESET)"

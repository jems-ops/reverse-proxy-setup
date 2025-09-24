# Nginx Reverse Proxy Makefile
.PHONY: help test-basic playbook-deploy vagrant-deploy-jenkins vagrant-setup-proxy vagrant-deploy-full clean-all

# Colors
CYAN := \033[36m
GREEN := \033[32m
RESET := \033[0m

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
	@cd playbooks && ansible-playbook -i inventories/vagrant install-jenkins.yml --ask-pass --ask-become-pass

setup-reverse-proxy: ## Setup reverse proxy on node02
	@echo "$(CYAN)🔐 Setting up reverse proxy...$(RESET)"
	@cd playbooks && ansible-playbook -i inventories/vagrant setup-reverse-proxy.yml --ask-pass --ask-become-pass

setup-ssl-selfsigned: ## Setup self-signed SSL certificates
	@echo "$(CYAN)🔒 Setting up SSL certificates...$(RESET)"
	@cd playbooks && ansible-playbook -i inventories/vagrant setup-ssl-selfsigned.yml --ask-pass --ask-become-pass

install-sonarqube: ## Install SonarQube on node03
	@echo "$(CYAN)📊 Installing SonarQube...$(RESET)"
	@cd playbooks && ansible-playbook -i inventories/vagrant install-sonarqube.yml --ask-pass --ask-become-pass

setup-sonar-proxy: ## Setup reverse proxy for SonarQube
	@echo "$(CYAN)🌍 Setting up SonarQube reverse proxy...$(RESET)"
	@cd playbooks && ansible-playbook -i inventories/vagrant setup-sonar-proxy.yml --ask-pass --ask-become-pass

##@ Cleanup
clean-all: ## Remove all generated files and containers
	@echo "$(CYAN)🧹 Performing complete cleanup...$(RESET)"
	@rm -f /tmp/nginx_*
	@rm -f /tmp/browser_test_*
	@rm -f /tmp/*selfsigned*
	@docker system prune -f > /dev/null 2>&1 || true
	@echo "$(GREEN)✅ Complete cleanup finished$(RESET)"

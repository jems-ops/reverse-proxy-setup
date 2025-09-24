# Jenkins + Reverse Proxy Orchestration Deployment
# Simplified deployment commands for complete infrastructure setup

# Default configuration
INVENTORY ?= inventories/vagrant-jenkins.yml
VARS_FILE ?= vars/jenkins-vagrant.yml
PLAYBOOK ?= deploy-jenkins.yml
VERBOSE ?= -v

# Color output
GREEN = \033[0;32m
YELLOW = \033[1;33m
RED = \033[0;31m
NC = \033[0m # No Color

.PHONY: help deploy-jenkins deploy-webapp vagrant-deploy production-deploy test-connection validate-deployment clean status logs

help:
	@echo "$(GREEN)Jenkins + Reverse Proxy Orchestration Deployment$(NC)"
	@echo ""
	@echo "$(YELLOW)Quick Start Commands:$(NC)"
	@echo "  make vagrant-deploy        - Deploy Jenkins to Vagrant environment"
	@echo "  make production-deploy     - Deploy Jenkins to production environment"
	@echo "  make deploy-webapp         - Deploy generic web application with proxy"
	@echo ""
	@echo "$(YELLOW)Configuration:$(NC)"
	@echo "  make test-connection       - Test connectivity to target servers"
	@echo "  make validate-deployment   - Validate current deployment status"
	@echo "  make status                - Check service status on all servers"
	@echo ""
	@echo "$(YELLOW)Maintenance:$(NC)"
	@echo "  make logs                  - View service logs from all servers"
	@echo "  make clean                 - Clean up temporary files"
	@echo ""
	@echo "$(YELLOW)Variables:$(NC)"
	@echo "  INVENTORY=<file>          - Override inventory file (default: vagrant-jenkins.yml)"
	@echo "  VARS_FILE=<file>          - Override variables file (default: jenkins-vagrant.yml)"
	@echo "  VERBOSE=-vvv              - Increase Ansible verbosity"

# Primary deployment commands
deploy-jenkins:
	@echo "$(GREEN)🚀 Starting Jenkins + Reverse Proxy deployment...$(NC)"
	@echo "Inventory: $(INVENTORY)"
	@echo "Variables: $(VARS_FILE)"
	ansible-playbook $(VERBOSE) \
		-i $(INVENTORY) \
		-e @$(VARS_FILE) \
		$(PLAYBOOK)

deploy-webapp:
	@echo "$(GREEN)🚀 Starting Web Application + Reverse Proxy deployment...$(NC)"
	ansible-playbook $(VERBOSE) \
		-i $(INVENTORY) \
		-e @$(VARS_FILE) \
		deploy-webapp.yml

# Environment-specific shortcuts
vagrant-deploy:
	@echo "$(GREEN)🚀 Deploying Jenkins to Vagrant environment...$(NC)"
	$(MAKE) deploy-jenkins \
		INVENTORY=inventories/vagrant-jenkins.yml \
		VARS_FILE=vars/jenkins-vagrant.yml

production-deploy:
	@echo "$(GREEN)🚀 Deploying Jenkins to production environment...$(NC)"
	@echo "$(YELLOW)⚠️  WARNING: This will deploy to production servers!$(NC)"
	@read -p "Are you sure you want to continue? [y/N] " -n 1 -r; \
	echo; \
	if [[ $$REPLY =~ ^[Yy]$$ ]]; then \
		$(MAKE) deploy-jenkins \
			INVENTORY=inventories/jenkins-deployment.yml \
			VARS_FILE=vars/jenkins-production.yml; \
	else \
		echo "$(RED)Deployment cancelled.$(NC)"; \
	fi

# Testing and validation
test-connection:
	@echo "$(GREEN)🔍 Testing connection to target servers...$(NC)"
	ansible all -i $(INVENTORY) -m ping $(VERBOSE)

validate-deployment:
	@echo "$(GREEN)🔍 Validating deployment status...$(NC)"
	ansible-playbook $(VERBOSE) \
		-i $(INVENTORY) \
		-e @$(VARS_FILE) \
		--tags "validate" \
		$(PLAYBOOK)

status:
	@echo "$(GREEN)📊 Checking service status on all servers...$(NC)"
	@echo "Backend servers (Jenkins):"
	ansible backend_servers -i $(INVENTORY) -m shell \
		-a "systemctl status jenkins" $(VERBOSE) || true
	@echo ""
	@echo "Proxy servers (Nginx):"
	ansible proxy_servers -i $(INVENTORY) -m shell \
		-a "systemctl status nginx" $(VERBOSE) || true

# Maintenance commands
logs:
	@echo "$(GREEN)📋 Retrieving service logs...$(NC)"
	@echo "=== Jenkins Logs (Backend) ==="
	ansible backend_servers -i $(INVENTORY) -m shell \
		-a "tail -n 20 /var/log/jenkins/jenkins.log" $(VERBOSE) || true
	@echo ""
	@echo "=== Nginx Access Logs (Proxy) ==="
	ansible proxy_servers -i $(INVENTORY) -m shell \
		-a "tail -n 20 /var/log/nginx/access.log" $(VERBOSE) || true
	@echo ""
	@echo "=== Nginx Error Logs (Proxy) ==="
	ansible proxy_servers -i $(INVENTORY) -m shell \
		-a "tail -n 20 /var/log/nginx/error.log" $(VERBOSE) || true

clean:
	@echo "$(GREEN)🧹 Cleaning up temporary files...$(NC)"
	find . -name "*.retry" -delete
	find . -name "__pycache__" -type d -exec rm -rf {} + 2>/dev/null || true
	find . -name "*.pyc" -delete

# Development helpers
debug:
	@echo "$(GREEN)🐛 Running deployment in debug mode...$(NC)"
	$(MAKE) deploy-jenkins VERBOSE=-vvv

dry-run:
	@echo "$(GREEN)🔍 Running deployment in check mode (dry run)...$(NC)"
	ansible-playbook $(VERBOSE) \
		-i $(INVENTORY) \
		-e @$(VARS_FILE) \
		--check \
		$(PLAYBOOK)

# Quick validation shortcuts
ping:
	$(MAKE) test-connection

health:
	$(MAKE) status

# Show current configuration
config:
	@echo "$(GREEN)📋 Current Configuration:$(NC)"
	@echo "Inventory: $(INVENTORY)"
	@echo "Variables: $(VARS_FILE)"
	@echo "Playbook: $(PLAYBOOK)"
	@echo "Verbose: $(VERBOSE)"
	@echo ""
	@echo "$(YELLOW)Inventory contents:$(NC)"
	@cat $(INVENTORY) 2>/dev/null || echo "Inventory file not found"
	@echo ""
	@echo "$(YELLOW)Variables:$(NC)"
	@cat $(VARS_FILE) 2>/dev/null || echo "Variables file not found"
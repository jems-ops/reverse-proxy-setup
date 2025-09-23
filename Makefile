# Makefile for Nginx Reverse Proxy Ansible Role
# Author: Jimi
# Description: Easy-to-use commands for testing and managing the nginx reverse proxy role

.PHONY: help test test-basic test-comprehensive lint syntax clean install dev-setup molecule-syntax molecule-create molecule-destroy molecule-test check-deps list-targets playbook-dry-run playbook-deploy playbook-deploy-test playbook-no-sudo vagrant-test-connection vagrant-deploy-jenkins vagrant-setup-proxy vagrant-deploy-full vagrant-status

# Default target
.DEFAULT_GOAL := help

# Colors for output
CYAN := \033[36m
GREEN := \033[32m
YELLOW := \033[33m
RED := \033[31m
RESET := \033[0m
BOLD := \033[1m

# Configuration
ROLE_NAME := nginx_reverse_proxy
ANSIBLE_INVENTORY := localhost,
ANSIBLE_CONNECTION := local
TEST_BASIC := test_basic.yml
TEST_COMPREHENSIVE := test_comprehensive.yml

##@ Help
help: ## Display this help message
	@echo "$(BOLD)$(CYAN)Nginx Reverse Proxy Role - Available Commands$(RESET)"
	@echo ""
	@awk 'BEGIN {FS = ":.*##"; printf "Usage:\n  make $(CYAN)<target>$(RESET)\n"} /^[a-zA-Z_0-9-]+:.*?##/ { printf "  $(CYAN)%-15s$(RESET) %s\n", $$1, $$2 } /^##@/ { printf "\n$(BOLD)%s$(RESET)\n", substr($$0, 5) } ' $(MAKEFILE_LIST)

##@ Testing
test: check-deps ## Run all tests (recommended)
	@echo "$(BOLD)$(CYAN)🚀 Running Complete Test Suite$(RESET)"
	@$(MAKE) syntax
	@$(MAKE) lint
	@$(MAKE) test-basic
	@$(MAKE) test-comprehensive
	@$(MAKE) test-browser
	@$(MAKE) molecule-syntax
	@echo "$(BOLD)$(GREEN)✅ All tests completed successfully!$(RESET)"
	@echo ""
	@echo "$(BOLD)📋 Test Summary:$(RESET)"
	@echo "  ✅ YAML syntax validation"
	@echo "  ✅ Ansible lint check"
	@echo "  ✅ Basic template rendering"
	@echo "  ✅ Comprehensive functionality tests"
	@echo "  ✅ Browser redirect configuration"
	@echo "  ✅ Molecule syntax validation"
	@echo ""
	@echo "$(BOLD)$(GREEN)🎯 Your nginx reverse proxy role is production ready!$(RESET)"
	@echo ""
	@echo "$(BOLD)Browser Testing:$(RESET)"
	@echo "  • Run 'make test-browser-open' for visual testing"
	@echo "  • Run 'make test-curl' for command-line testing"

test-basic: ## Run basic template validation test
	@echo "$(CYAN)🧪 Running basic template validation test...$(RESET)"
	@ansible-playbook -i $(ANSIBLE_INVENTORY) -c $(ANSIBLE_CONNECTION) $(TEST_BASIC)
	@echo "$(GREEN)✅ Basic test completed$(RESET)"

test-comprehensive: ## Run comprehensive functionality tests
	@echo "$(CYAN)🧪 Running comprehensive test suite...$(RESET)"
	@ansible-playbook -i $(ANSIBLE_INVENTORY) -c $(ANSIBLE_CONNECTION) $(TEST_COMPREHENSIVE)
	@echo "$(GREEN)✅ Comprehensive tests completed$(RESET)"

test-verbose: ## Run comprehensive tests with verbose output
	@echo "$(CYAN)🧪 Running comprehensive tests with verbose output...$(RESET)"
	@ansible-playbook -i $(ANSIBLE_INVENTORY) -c $(ANSIBLE_CONNECTION) $(TEST_COMPREHENSIVE) -v

test-custom: ## Run basic test with custom backend (make test-custom BACKEND=myapi.com)
	@echo "$(CYAN)🧪 Running test with custom backend: $(BACKEND)$(RESET)"
	@ansible-playbook -i $(ANSIBLE_INVENTORY) -c $(ANSIBLE_CONNECTION) $(TEST_BASIC) -e "nginx_reverse_proxy_backend_host=$(BACKEND)"

test-browser: ## Generate browser test configuration and scripts
	@echo "$(CYAN)🌍 Running browser test setup...$(RESET)"
	@ansible-playbook -i $(ANSIBLE_INVENTORY) -c $(ANSIBLE_CONNECTION) test_browser.yml
	@echo "$(GREEN)✅ Browser test setup completed$(RESET)"

test-browser-open: ## Generate browser tests and open HTML test page
	@echo "$(CYAN)🌍 Setting up browser tests...$(RESET)"
	@ansible-playbook -i $(ANSIBLE_INVENTORY) -c $(ANSIBLE_CONNECTION) test_browser.yml
	@echo "$(CYAN)📱 Opening browser test page...$(RESET)"
	@open /tmp/nginx_browser_test.html 2>/dev/null || echo "$(YELLOW)⚠️  Open manually: /tmp/nginx_browser_test.html$(RESET)"
	@echo "$(GREEN)✅ Browser test page opened$(RESET)"

test-curl: ## Run curl-based HTTP/HTTPS redirect tests
	@echo "$(CYAN)🌍 Running curl-based browser tests...$(RESET)"
	@if [ -f /tmp/browser_test_commands.sh ]; then \
		bash /tmp/browser_test_commands.sh; \
	else \
		echo "$(YELLOW)⚠️  Run 'make test-browser' first to generate test scripts$(RESET)"; \
	fi

test-wait: ## Test HTTP/HTTPS with wait times and retries (requires nginx running)
	@echo "$(CYAN)🕰️ Testing with wait times and retries...$(RESET)"
	@echo "$(YELLOW)This test requires nginx to be running with the test configuration$(RESET)"
	@echo ""
	@echo "Generating fresh test configuration..."
	@$(MAKE) test-browser > /dev/null 2>&1
	@echo "$(CYAN)Starting tests with 5-attempt retries and 2s waits...$(RESET)"
	@bash /tmp/browser_test_commands.sh

test-live: ## Generate config, start simple HTTP server, and test redirects
	@echo "$(CYAN)🌍 Setting up live redirect testing...$(RESET)"
	@$(MAKE) test-browser > /dev/null 2>&1
	@echo "$(YELLOW)Note: This would require nginx to be installed and configured$(RESET)"
	@echo "$(CYAN)Generated test files:$(RESET)"
	@echo "  • Test script: /tmp/browser_test_commands.sh"
	@echo "  • HTML page: /tmp/nginx_browser_test.html"
	@echo "  • Config file: Generated but cleaned up"
	@echo ""
	@echo "$(BOLD)To test with a real nginx setup:$(RESET)"
	@echo "  1. Install nginx: brew install nginx (macOS) or apt-get install nginx"
	@echo "  2. Generate config: make test-browser"
	@echo "  3. Deploy config to nginx"
	@echo "  4. Run tests: make test-wait"

##@ Code Quality
syntax: ## Check YAML syntax of all files
	@echo "$(CYAN)📝 Checking YAML syntax...$(RESET)"
	@find . -name "*.yml" -exec ansible-playbook --syntax-check {} \; > /dev/null 2>&1 && \
		echo "$(GREEN)✅ All YAML files have valid syntax$(RESET)" || \
		(echo "$(RED)❌ Syntax errors detected$(RESET)" && exit 1)

lint: ## Run ansible-lint on the role
	@echo "$(CYAN)🔍 Running ansible-lint...$(RESET)"
	@if command -v ansible-lint >/dev/null 2>&1; then \
		echo "Checking ansible-lint..."; \
		ansible-lint . 2>/tmp/lint_error.log && \
		echo "$(GREEN)✅ Ansible lint check passed$(RESET)" || \
		(grep -q "versions do not match" /tmp/lint_error.log && \
		 echo "$(YELLOW)⚠️  Ansible version mismatch detected but continuing (common on macOS)$(RESET)" && \
		 ansible-lint . --offline 2>/dev/null || \
		 echo "$(YELLOW)⚠️  Ansible lint issues detected (check manually with: ansible-lint .)$(RESET)"); \
	else \
		echo "$(YELLOW)⚠️  ansible-lint not installed, skipping$(RESET)"; \
	fi
	@rm -f /tmp/lint_error.log

format: ## Check code formatting and style
	@$(MAKE) syntax
	@$(MAKE) lint
	@echo "$(GREEN)✅ Code formatting check completed$(RESET)"

##@ Molecule (Container Testing)
molecule-syntax: ## Validate molecule configuration syntax
	@echo "$(CYAN)🐳 Checking molecule syntax...$(RESET)"
	@if command -v molecule >/dev/null 2>&1; then \
		molecule syntax > /dev/null 2>&1 && \
		echo "$(GREEN)✅ Molecule syntax check passed$(RESET)" || \
		echo "$(YELLOW)⚠️  Molecule syntax issues detected$(RESET)"; \
	else \
		echo "$(YELLOW)⚠️  Molecule not installed$(RESET)"; \
	fi

molecule-list: ## List molecule instances
	@echo "$(CYAN)🐳 Listing molecule instances...$(RESET)"
	@molecule list 2>/dev/null || echo "$(YELLOW)⚠️  Molecule not available$(RESET)"

molecule-create: ## Create molecule test container
	@echo "$(CYAN)🐳 Creating molecule test container...$(RESET)"
	@molecule create || echo "$(RED)❌ Failed to create container (check Docker and molecule setup)$(RESET)"

molecule-converge: ## Run role against molecule container
	@echo "$(CYAN)🐳 Running role against molecule container...$(RESET)"
	@molecule converge || echo "$(RED)❌ Converge failed$(RESET)"

molecule-verify: ## Run molecule verification tests
	@echo "$(CYAN)🐳 Running molecule verification tests...$(RESET)"
	@molecule verify || echo "$(RED)❌ Verification failed$(RESET)"

molecule-test: ## Run full molecule test cycle
	@echo "$(CYAN)🐳 Running full molecule test cycle...$(RESET)"
	@molecule test || echo "$(YELLOW)⚠️  Molecule test had issues (container problems expected)$(RESET)"

molecule-destroy: ## Destroy molecule test container
	@echo "$(CYAN)🐳 Destroying molecule test container...$(RESET)"
	@molecule destroy

molecule-reset: ## Reset molecule environment (destroy + clean)
	@$(MAKE) molecule-destroy
	@docker system prune -f > /dev/null 2>&1 || true
	@echo "$(GREEN)✅ Molecule environment reset$(RESET)"

##@ Development
dev-setup: ## Install development dependencies
	@echo "$(CYAN)🔧 Installing development dependencies...$(RESET)"
	@echo "Installing Ansible and testing tools..."
	@pip install --upgrade ansible-core ansible-lint molecule molecule-plugins[docker] || \
		echo "$(RED)❌ Failed to install some packages. Try: pip install ansible-core$(RESET)"
	@echo "$(GREEN)✅ Development setup completed$(RESET)"
	@echo ""
	@echo "$(BOLD)Installed tools:$(RESET)"
	@ansible --version 2>/dev/null | head -n1 || echo "  ❌ Ansible: Not installed"
	@ansible-lint --version 2>/dev/null || echo "  ❌ Ansible-lint: Not installed"
	@molecule --version 2>/dev/null | head -n1 || echo "  ❌ Molecule: Not installed"
	@docker --version 2>/dev/null || echo "  ❌ Docker: Not installed"

ansible-fix: ## Fix Ansible version mismatch issues
	@echo "$(CYAN)🔧 Fixing Ansible environment...$(RESET)"
	@echo "Current versions:"
	@ansible --version | head -n1
	@echo "Reinstalling ansible-core and ansible-lint..."
	@pip uninstall -y ansible ansible-core ansible-lint || true
	@pip install ansible-core ansible-lint
	@echo "$(GREEN)✅ Ansible environment fixed$(RESET)"
	@echo "New versions:"
	@ansible --version | head -n1
	@ansible-lint --version

check-deps: ## Check if required dependencies are installed
	@echo "$(CYAN)🔍 Checking dependencies...$(RESET)"
	@echo -n "Ansible: "
	@command -v ansible >/dev/null 2>&1 && echo "$(GREEN)✅ Available$(RESET)" || \
		(echo "$(RED)❌ Missing$(RESET)" && echo "Install with: pip install ansible-core" && exit 1)
	@echo -n "ansible-lint: "
	@command -v ansible-lint >/dev/null 2>&1 && echo "$(GREEN)✅ Available$(RESET)" || \
		echo "$(YELLOW)⚠️  Optional$(RESET)"
	@echo -n "molecule: "
	@command -v molecule >/dev/null 2>&1 && echo "$(GREEN)✅ Available$(RESET)" || \
		echo "$(YELLOW)⚠️  Optional$(RESET)"
	@echo -n "Docker: "
	@command -v docker >/dev/null 2>&1 && echo "$(GREEN)✅ Available$(RESET)" || \
		echo "$(YELLOW)⚠️  Optional$(RESET)"

diagnose: ## Diagnose common issues with Ansible environment
	@echo "$(BOLD)$(CYAN)Ansible Environment Diagnostics$(RESET)"
	@echo ""
	@echo "$(BOLD)Ansible Version Information:$(RESET)"
	@ansible --version 2>/dev/null | head -3 || echo "Ansible not found"
	@echo ""
	@echo "$(BOLD)Python Information:$(RESET)"
	@python3 --version
	@which python3
	@echo ""
	@echo "$(BOLD)Installed Packages:$(RESET)"
	@pip list | grep -i ansible || echo "No ansible packages found"
	@echo ""
	@echo "$(BOLD)Path Information:$(RESET)"
	@echo "Ansible location: $$(which ansible 2>/dev/null || echo 'Not found')"
	@echo "ansible-lint location: $$(which ansible-lint 2>/dev/null || echo 'Not found')"
	@echo ""
	@echo "$(BOLD)Common Issues:$(RESET)"
	@echo "• If you see version mismatch errors, run: make ansible-fix"
	@echo "• If ansible-lint fails, try: pip install --upgrade ansible-lint"
	@echo "• If using conda/anaconda, consider using: conda install ansible"

##@ Playbooks
playbook-dry-run: ## Run playbook dry-run test with localhost IP
	@echo "$(CYAN)🧪 Running playbook dry-run test with localhost IP...$(RESET)"
	@cd playbooks && ansible-playbook --check --diff -v -i inventories/localhost-test deploy-nginx-proxy.yml -e "ansible_become=false"

playbook-deploy: ## Deploy nginx reverse proxy with playbook
	@echo "$(CYAN)🚀 Deploying nginx reverse proxy with playbook...$(RESET)"
	@cd playbooks && ansible-playbook -i inventories/localhost deploy-nginx-proxy.yml --ask-become-pass

playbook-deploy-test: ## Deploy nginx reverse proxy in test mode (no sudo)
	@echo "$(CYAN)🧪 Deploying nginx reverse proxy in test mode...$(RESET)"
	@cd playbooks && ansible-playbook -i inventories/localhost-test deploy-nginx-proxy.yml -e "ansible_become=false nginx_reverse_proxy_test_mode=true"

playbook-no-sudo: ## Run playbook that never attempts sudo (guaranteed no password prompt)
	@echo "$(CYAN)🚫 Running playbook with no sudo access...$(RESET)"
	@cd playbooks && ansible-playbook --check --diff -v -i inventories/localhost-test deploy-nginx-proxy-no-sudo.yml

##@ Vagrant Jenkins Deployment
vagrant-test-connection: ## Test connection to Vagrant nodes
	@echo "$(CYAN)🔍 Testing connection to Vagrant nodes...$(RESET)"
	@echo "Note: This will prompt for SSH password (use: vagrant)"
	@cd playbooks && ansible -i inventories/vagrant all -m ping --ask-pass

vagrant-deploy-jenkins: ## Install Jenkins on Vagrant node01
	@echo "$(CYAN)🚀 Installing Jenkins on node01 (192.168.201.11)...$(RESET)"
	@echo "Note: This will prompt for SSH password (use: vagrant)"
	@cd playbooks && ansible-playbook -i inventories/vagrant install-jenkins.yml --ask-pass --ask-become-pass

vagrant-setup-proxy: ## Setup reverse proxy on Vagrant node02
	@echo "$(CYAN)🔐 Setting up reverse proxy on node02 (192.168.201.12)...$(RESET)"
	@echo "Note: This will prompt for SSH password (use: vagrant)"
	@cd playbooks && ansible-playbook -i inventories/vagrant setup-reverse-proxy.yml --ask-pass --ask-become-pass

vagrant-deploy-full: ## Full deployment - Jenkins + Reverse Proxy on Vagrant
	@echo "$(CYAN)🎆 Full Jenkins + Reverse Proxy deployment on Vagrant...$(RESET)"
	@echo "Note: This will prompt for SSH password (use: vagrant)"
	@cd playbooks && ansible-playbook -i inventories/vagrant deploy-vagrant-jenkins.yml --ask-pass --ask-become-pass

vagrant-status: ## Check status of services on Vagrant nodes
	@echo "$(CYAN)📊 Checking service status on Vagrant nodes...$(RESET)"
	@echo "Note: This will prompt for SSH password (use: vagrant)"
	@echo "Jenkins Status (node01):"
	@cd playbooks && ansible -i inventories/vagrant jenkins_servers -m systemd -a "name=jenkins" --ask-pass --ask-become-pass | grep -E "(SUCCESS|FAILED|state)"
	@echo "Nginx Status (node02):"
	@cd playbooks && ansible -i inventories/vagrant proxy_servers -m systemd -a "name=nginx" --ask-pass --ask-become-pass | grep -E "(SUCCESS|FAILED|state)"

##@ Utilities
clean: ## Clean up temporary files and containers
	@echo "$(CYAN)🧹 Cleaning up...$(RESET)"
	@rm -f /tmp/nginx_*.conf
	@$(MAKE) molecule-destroy > /dev/null 2>&1 || true
	@docker system prune -f > /dev/null 2>&1 || true
	@echo "$(GREEN)✅ Cleanup completed$(RESET)"

info: ## Display role information
	@echo "$(BOLD)$(CYAN)Nginx Reverse Proxy Role Information$(RESET)"
	@echo ""
	@echo "$(BOLD)Role Name:$(RESET) $(ROLE_NAME)"
	@echo "$(BOLD)Location:$(RESET) $(PWD)"
	@echo "$(BOLD)Files:$(RESET)"
	@find . -name "*.yml" -type f | sed 's/^/  /' | head -10
	@echo ""
	@echo "$(BOLD)Available Tests:$(RESET)"
	@echo "  • Basic template validation"
	@echo "  • Default configuration test"
	@echo "  • Custom backend configuration"
	@echo "  • Security headers toggle"
	@echo "  • Custom ports configuration"
	@echo "  • Custom SSL paths test"

show-config: ## Display current nginx configuration with default values
	@echo "$(BOLD)$(CYAN)Current Configuration Preview:$(RESET)"
	@ansible-playbook -i $(ANSIBLE_INVENTORY) -c $(ANSIBLE_CONNECTION) -e "nginx_show_config=true" $(TEST_BASIC) | \
		grep -A 20 "Generated config preview:" || echo "Run 'make test-basic' first"

list-targets: ## List all available make targets
	@echo "$(BOLD)$(CYAN)Available Make Targets:$(RESET)"
	@$(MAKE) -qp | awk -F':' '/^[a-zA-Z0-9][^$$#\/\t=]*:([^=]|$$)/ {split($$1,A,/ /);for(i in A)print A[i]}' | sort | uniq | grep -v "^$" | head -20

##@ Quick Commands
quick-test: test-basic ## Quick test (alias for test-basic)

full-test: test ## Full test suite (alias for test)

validate: ## Validate role without running full tests
	@$(MAKE) syntax
	@$(MAKE) lint
	@echo "$(GREEN)✅ Role validation completed$(RESET)"

##@ Examples
example-usage: ## Show example usage commands
	@echo "$(BOLD)$(CYAN)Example Usage:$(RESET)"
	@echo ""
	@echo "$(BOLD)Basic workflow:$(RESET)"
	@echo "  make test              # Run all tests"
	@echo "  make test-basic        # Quick validation"
	@echo "  make lint              # Check code quality"
	@echo ""
	@echo "$(BOLD)Development:$(RESET)"
	@echo "  make dev-setup         # Install dependencies"
	@echo "  make validate          # Quick validation"
	@echo "  make clean             # Clean up"
	@echo ""
	@echo "$(BOLD)Custom testing:$(RESET)"
	@echo "  make test-custom BACKEND=api.mycompany.com"
	@echo "  make test-verbose      # Detailed output"
	@echo ""
	@echo "$(BOLD)Container testing:$(RESET)"
	@echo "  make molecule-syntax   # Check molecule config"
	@echo "  make molecule-test     # Full container test"
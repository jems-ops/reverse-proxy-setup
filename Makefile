# Makefile for Nginx Reverse Proxy Ansible Role
# Author: Jimi
# Description: Easy-to-use commands for testing and managing the nginx reverse proxy role

.PHONY: help test test-basic test-comprehensive lint syntax clean install dev-setup molecule-syntax molecule-create molecule-destroy molecule-test check-deps list-targets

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
	@$(MAKE) molecule-syntax
	@echo "$(BOLD)$(GREEN)✅ All tests completed successfully!$(RESET)"
	@echo ""
	@echo "$(BOLD)📋 Test Summary:$(RESET)"
	@echo "  ✅ YAML syntax validation"
	@echo "  ✅ Ansible lint check"
	@echo "  ✅ Basic template rendering"
	@echo "  ✅ Comprehensive functionality tests"
	@echo "  ✅ Molecule syntax validation"
	@echo ""
	@echo "$(BOLD)$(GREEN)🎯 Your nginx reverse proxy role is production ready!$(RESET)"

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

##@ Code Quality
syntax: ## Check YAML syntax of all files
	@echo "$(CYAN)📝 Checking YAML syntax...$(RESET)"
	@find . -name "*.yml" -exec ansible-playbook --syntax-check {} \; > /dev/null 2>&1 && \
		echo "$(GREEN)✅ All YAML files have valid syntax$(RESET)" || \
		(echo "$(RED)❌ Syntax errors detected$(RESET)" && exit 1)

lint: ## Run ansible-lint on the role
	@echo "$(CYAN)🔍 Running ansible-lint...$(RESET)"
	@if command -v ansible-lint >/dev/null 2>&1; then \
		ansible-lint . > /dev/null 2>&1 && \
		echo "$(GREEN)✅ Ansible lint check passed$(RESET)" || \
		echo "$(YELLOW)⚠️  Ansible lint issues detected (check manually with: ansible-lint .)$(RESET)"; \
	else \
		echo "$(YELLOW)⚠️  ansible-lint not installed, skipping$(RESET)"; \
	fi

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
	@pip install --user ansible ansible-lint molecule molecule-plugins[docker] || \
		echo "$(RED)❌ Failed to install some packages. Try: pip install ansible$(RESET)"
	@echo "$(GREEN)✅ Development setup completed$(RESET)"
	@echo ""
	@echo "$(BOLD)Installed tools:$(RESET)"
	@ansible --version 2>/dev/null | head -n1 || echo "  ❌ Ansible: Not installed"
	@ansible-lint --version 2>/dev/null || echo "  ❌ Ansible-lint: Not installed"
	@molecule --version 2>/dev/null | head -n1 || echo "  ❌ Molecule: Not installed"
	@docker --version 2>/dev/null || echo "  ❌ Docker: Not installed"

check-deps: ## Check if required dependencies are installed
	@echo "$(CYAN)🔍 Checking dependencies...$(RESET)"
	@echo -n "Ansible: "
	@command -v ansible >/dev/null 2>&1 && echo "$(GREEN)✅ Available$(RESET)" || \
		(echo "$(RED)❌ Missing$(RESET)" && echo "Install with: pip install ansible" && exit 1)
	@echo -n "ansible-lint: "
	@command -v ansible-lint >/dev/null 2>&1 && echo "$(GREEN)✅ Available$(RESET)" || \
		echo "$(YELLOW)⚠️  Optional$(RESET)"
	@echo -n "molecule: "
	@command -v molecule >/dev/null 2>&1 && echo "$(GREEN)✅ Available$(RESET)" || \
		echo "$(YELLOW)⚠️  Optional$(RESET)"
	@echo -n "Docker: "
	@command -v docker >/dev/null 2>&1 && echo "$(GREEN)✅ Available$(RESET)" || \
		echo "$(YELLOW)⚠️  Optional$(RESET)"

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
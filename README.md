# Nginx Reverse Proxy - Ansible Role

**Production-ready Ansible role for nginx reverse proxy with SSL termination**

[![Ansible](https://img.shields.io/badge/ansible-2.14%2B-blue.svg)](https://www.ansible.com/)
[![Quality](https://img.shields.io/badge/ansible--lint-passing-brightgreen.svg)](https://github.com/ansible/ansible-lint)
[![Tests](https://img.shields.io/badge/tests-passing-brightgreen.svg)](#testing)

## 📋 Table of Contents

- [Quick Start](#quick-start)
- [Features](#features)
- [Usage](#usage)
- [Testing](#testing)
- [Documentation](#documentation)
- [Project Structure](#project-structure)

## 🚀 Quick Start

### 1. Basic Testing
```bash
make test                         # Run all tests
make test-basic                   # Quick validation
make help                         # See all commands
```

### 2. Deployment
```bash
cd playbooks

# Deploy nginx proxy
ansible-playbook -i inventories/localhost deploy-nginx-proxy.yml --ask-become-pass

# Deploy without sudo (testing)
ansible-playbook -i inventories/localhost deploy-nginx-proxy-no-sudo.yml
```

### 3. Service Setup
```bash
# Install and configure services
make install-jenkins              # Install Jenkins
make setup-reverse-proxy          # Setup reverse proxy  
make setup-ssl-selfsigned         # Setup SSL certificates
make install-sonarqube            # Install SonarQube
make setup-sonar-proxy            # Setup SonarQube reverse proxy
```

## ✨ Features

- 🔒 **SSL/TLS Termination** with self-signed certificates
- 🔄 **Reverse Proxy** to configurable backends  
- 🛡️ **Security Headers** (HSTS, X-Frame-Options, etc.)
- 📝 **HTTP to HTTPS** redirect
- ⚙️ **Configurable Ports** and SSL settings
- 🔧 **Package Manager** compatibility (yum/dnf)
- 🧪 **Comprehensive Testing** framework
- 📚 **Complete Documentation**

## 🎛️ Usage

### Available Commands (Make)
```bash
make help                  # Show all commands
make test                  # Run all tests
make validate             # Quick validation
make playbook-deploy      # Deploy with playbook
make clean                # Clean up files
```

### Available Playbooks
```bash
cd playbooks/

# Core playbooks
ansible-playbook -i inventories/localhost install-jenkins.yml --ask-become-pass
ansible-playbook -i inventories/localhost setup-reverse-proxy.yml --ask-become-pass
ansible-playbook -i inventories/localhost setup-ssl-selfsigned.yml --ask-become-pass

# Deployment playbooks  
ansible-playbook -i inventories/localhost deploy-nginx-proxy.yml --ask-become-pass
ansible-playbook -i inventories/localhost deploy-nginx-proxy-no-sudo.yml

# Orchestration
ansible-playbook -i inventories/localhost orchestration/deploy-jenkins.yml --ask-become-pass
```

## 🧪 Testing

### Quick Test
```bash
make test-basic           # Template validation (~30 seconds)
```

### Comprehensive Testing
```bash
make test                 # Full test suite (~2 minutes)
make test-verbose         # Detailed output
make molecule-test        # Container testing
```

### Test Results
- ✅ **Template Validation**: All nginx configs render correctly
- ✅ **Variable Substitution**: Custom values applied properly  
- ✅ **Syntax Checking**: YAML and Ansible lint passing
- ✅ **Integration Tests**: Container-based validation

## 📚 Documentation

### Core Documentation
- [Configuration Guide](docs/CONFIGURATION.md) - All variables and settings
- [Testing Guide](docs/TESTING.md) - Testing instructions and examples
- [Deployment Guide](docs/DEPLOYMENT.md) - Production deployment guide
- [Troubleshooting](docs/TROUBLESHOOTING.md) - Common issues and solutions

### Additional Resources
- [Makefile Guide](docs/MAKEFILE.md) - Using the Makefile interface

## 🏗️ Project Structure

```
nginx_reverse_proxy/
├── 📄 README.md                    # This file
├── 📄 Makefile                     # Easy command interface
├── 📁 docs/                        # Documentation
│   ├── CONFIGURATION.md            # Variable reference
│   ├── DEPLOYMENT.md               # Deployment guide
│   ├── TESTING.md                  # Testing instructions
│   ├── TROUBLESHOOTING.md          # Problem solving
│   └── MAKEFILE.md                 # Makefile usage
├── 📁 playbooks/                   # Deployment playbooks
│   ├── deploy-nginx-proxy.yml      # Main deployment
│   ├── orchestration/              # Complex deployments
│   └── inventories/                # Inventory files
├── 📁 roles/                       # Ansible roles
└── 📁 tests/                       # Test files
```

---

**Status**: ✅ Production Ready | 🧪 Fully Tested | 📚 Well Documented

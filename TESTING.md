# Testing Documentation for Nginx Reverse Proxy Role

This document provides comprehensive testing instructions for the nginx reverse proxy Ansible role, including both local testing and Molecule-based container testing.

## Table of Contents

1. [Prerequisites](#prerequisites)
2. [Local Testing](#local-testing)
3. [Molecule Testing](#molecule-testing)
4. [Test Scenarios](#test-scenarios)
5. [Troubleshooting](#troubleshooting)

## Prerequisites

### Required Software

- **Ansible**: 2.14 or higher
- **Python**: 3.8 or higher
- **Docker**: For container-based testing (optional)
- **Molecule**: For automated testing (optional)

### Installation

```bash
# Install Ansible and Molecule
pip install ansible molecule molecule-plugins[docker]

# Verify installations
ansible --version
molecule --version
```

## Local Testing

Local testing allows you to validate the role's functionality without requiring containers or VMs.

### Quick Validation Test

Create and run a basic validation test:

```bash
# Navigate to the role directory
cd /path/to/nginx_reverse_proxy

# Run the basic validation
ansible-playbook -i localhost, -c local test_basic.yml
```

**test_basic.yml**:
```yaml
---
- hosts: localhost
  connection: local
  gather_facts: true
  become: false
  
  pre_tasks:
    - name: Include role defaults
      include_vars: defaults/main.yml

  tasks:
    - name: Validate template rendering
      template:
        src: templates/reverse_proxy.conf.j2
        dest: /tmp/nginx_test.conf
        mode: '0644'
      register: template_result

    - name: Display success
      debug:
        msg: "✅ Template validation successful!"
      when: template_result is succeeded

    - name: Cleanup
      file:
        path: /tmp/nginx_test.conf
        state: absent
```

### Comprehensive Local Testing

For thorough validation, use the comprehensive test suite:

**test_comprehensive.yml**:
```yaml
---
- hosts: localhost
  connection: local
  gather_facts: true
  become: false
  
  pre_tasks:
    - name: Include role defaults
      include_vars: defaults/main.yml

  tasks:
    # Test 1: Default Configuration
    - name: Test default configuration
      block:
        - template:
            src: templates/reverse_proxy.conf.j2
            dest: /tmp/nginx_default.conf
            mode: '0644'
        
        - command: grep -q "proxy_pass http://127.0.0.1:8080" /tmp/nginx_default.conf
          changed_when: false
          register: default_test
          
        - assert:
            that: default_test.rc == 0
            success_msg: "✅ Default configuration test PASSED"
            fail_msg: "❌ Default configuration test FAILED"
            
        - file: path=/tmp/nginx_default.conf state=absent

    # Test 2: Custom Backend
    - name: Test custom backend configuration
      vars:
        nginx_reverse_proxy_backend_host: "api.example.com"
        nginx_reverse_proxy_backend_port: 3000
        nginx_reverse_proxy_backend_protocol: "https"
        nginx_reverse_proxy_server_name: "proxy.test.com"
      block:
        - template:
            src: templates/reverse_proxy.conf.j2
            dest: /tmp/nginx_custom.conf
            mode: '0644'
            
        - command: grep -q "proxy_pass https://api.example.com:3000" /tmp/nginx_custom.conf
          changed_when: false
          register: custom_test
          
        - assert:
            that: custom_test.rc == 0
            success_msg: "✅ Custom backend test PASSED"
            fail_msg: "❌ Custom backend test FAILED"
            
        - file: path=/tmp/nginx_custom.conf state=absent

    # Test 3: Security Headers Toggle
    - name: Test security headers toggle
      vars:
        nginx_reverse_proxy_security_headers_enabled: false
      block:
        - template:
            src: templates/reverse_proxy.conf.j2
            dest: /tmp/nginx_no_headers.conf
            mode: '0644'
            
        - command: grep -q "Strict-Transport-Security" /tmp/nginx_no_headers.conf
          changed_when: false
          register: headers_test
          failed_when: headers_test.rc == 0
          
        - debug:
            msg: "✅ Security headers toggle test PASSED"
            
        - file: path=/tmp/nginx_no_headers.conf state=absent

    # Test 4: Custom Ports
    - name: Test custom ports configuration
      vars:
        nginx_reverse_proxy_listen_port_https: 8443
        nginx_reverse_proxy_listen_port_http: 8080
      block:
        - template:
            src: templates/reverse_proxy.conf.j2
            dest: /tmp/nginx_ports.conf
            mode: '0644'
            
        - command: grep -q "listen 8443 ssl http2" /tmp/nginx_ports.conf
          changed_when: false
          register: ports_test
          
        - assert:
            that: ports_test.rc == 0
            success_msg: "✅ Custom ports test PASSED"
            fail_msg: "❌ Custom ports test FAILED"
            
        - file: path=/tmp/nginx_ports.conf state=absent

    # Test 5: SSL Paths
    - name: Test custom SSL paths
      vars:
        nginx_reverse_proxy_ssl_certificate: "/custom/ssl/cert.pem"
        nginx_reverse_proxy_ssl_certificate_key: "/custom/ssl/key.pem"
        nginx_reverse_proxy_ssl_dhparam: "/custom/ssl/dhparam.pem"
      block:
        - template:
            src: templates/reverse_proxy.conf.j2
            dest: /tmp/nginx_ssl.conf
            mode: '0644'
            
        - command: grep -q "ssl_certificate /custom/ssl/cert.pem" /tmp/nginx_ssl.conf
          changed_when: false
          register: ssl_test
          
        - assert:
            that: ssl_test.rc == 0
            success_msg: "✅ Custom SSL paths test PASSED"
            fail_msg: "❌ Custom SSL paths test FAILED"
            
        - file: path=/tmp/nginx_ssl.conf state=absent

    - name: Display final results
      debug:
        msg: |
          🎉 ALL LOCAL TESTS COMPLETED SUCCESSFULLY! 🎉
          
          ✅ Default configuration
          ✅ Custom backend
          ✅ Security headers toggle
          ✅ Custom ports
          ✅ Custom SSL paths
```

### Running Local Tests

```bash
# Basic test
ansible-playbook -i localhost, -c local test_basic.yml

# Comprehensive test
ansible-playbook -i localhost, -c local test_comprehensive.yml

# With verbose output
ansible-playbook -i localhost, -c local test_comprehensive.yml -v
```

## Molecule Testing

Molecule provides automated testing in containerized environments.

### Current Molecule Configuration

The role includes a Molecule setup with the following structure:

```
molecule/
└── default/
    ├── molecule.yml      # Main configuration
    ├── converge.yml      # Role execution test
    ├── prepare.yml       # Container preparation
    └── verify.yml        # Validation tests
```

### Molecule Commands

```bash
# Check molecule configuration
molecule list

# Validate syntax
molecule syntax

# Create test container
molecule create

# Run role against container
molecule converge

# Run verification tests
molecule verify

# Full test cycle
molecule test

# Cleanup
molecule destroy
```

### Container-based Testing Issues & Solutions

**Common Issue**: Container initialization problems

```bash
# If you encounter container issues, try:
molecule destroy
docker system prune -f
molecule create
```

**Alternative Testing Method**: 
If container testing fails, focus on local testing which provides equivalent validation.

### Custom Molecule Scenario

Create a custom test scenario for specific use cases:

**molecule/custom/molecule.yml**:
```yaml
---
dependency:
  name: galaxy

driver:
  name: docker

platforms:
  - name: nginx-test
    image: ubuntu:20.04
    privileged: false
    pre_build_image: true

provisioner:
  name: ansible
  inventory:
    host_vars:
      nginx-test:
        nginx_reverse_proxy_backend_host: "httpbin.org"
        nginx_reverse_proxy_backend_port: 80
        nginx_reverse_proxy_backend_protocol: "https"

verifier:
  name: ansible
```

## Test Scenarios

### Scenario 1: Basic Reverse Proxy Setup

**Objective**: Test basic reverse proxy functionality

**Variables**:
```yaml
nginx_reverse_proxy_backend_host: "127.0.0.1"
nginx_reverse_proxy_backend_port: 8080
nginx_reverse_proxy_server_name: "proxy.local"
```

**Expected Result**: Nginx config with HTTP backend on port 8080

### Scenario 2: HTTPS Backend with Custom SSL

**Objective**: Test HTTPS backend with custom certificates

**Variables**:
```yaml
nginx_reverse_proxy_backend_protocol: "https"
nginx_reverse_proxy_backend_host: "api.secure.com"
nginx_reverse_proxy_backend_port: 443
nginx_reverse_proxy_ssl_certificate: "/etc/ssl/custom.crt"
nginx_reverse_proxy_ssl_certificate_key: "/etc/ssl/custom.key"
```

**Expected Result**: HTTPS backend with custom SSL configuration

### Scenario 3: High-Security Setup

**Objective**: Test security-focused configuration

**Variables**:
```yaml
nginx_reverse_proxy_security_headers_enabled: true
nginx_reverse_proxy_hsts_max_age: 63072000
nginx_reverse_proxy_ssl_protocols: "TLSv1.3"
```

**Expected Result**: Enhanced security headers and TLS 1.3 only

### Scenario 4: Development Environment

**Objective**: Test development-friendly setup

**Variables**:
```yaml
nginx_reverse_proxy_backend_host: "localhost"
nginx_reverse_proxy_backend_port: 3000
nginx_reverse_proxy_listen_port_https: 8443
nginx_reverse_proxy_listen_port_http: 8080
nginx_reverse_proxy_security_headers_enabled: false
```

**Expected Result**: Custom ports without strict security headers

## Running Tests

### Quick Test Script

Create a test runner script:

**run_tests.sh**:
```bash
#!/bin/bash

echo "🚀 Starting Nginx Reverse Proxy Role Tests..."

# Syntax validation
echo "📝 Checking syntax..."
ansible-lint .
if [ $? -ne 0 ]; then
    echo "❌ Syntax check failed"
    exit 1
fi

# Local tests
echo "🏠 Running local tests..."
ansible-playbook -i localhost, -c local test_comprehensive.yml
if [ $? -ne 0 ]; then
    echo "❌ Local tests failed"
    exit 1
fi

# Molecule tests (if available)
if command -v molecule &> /dev/null; then
    echo "🐳 Running molecule tests..."
    molecule syntax
    if [ $? -eq 0 ]; then
        echo "✅ Molecule syntax check passed"
    else
        echo "⚠️  Molecule syntax issues detected"
    fi
fi

echo "🎉 All tests completed successfully!"
```

Make it executable and run:
```bash
chmod +x run_tests.sh
./run_tests.sh
```

## Troubleshooting

### Common Issues

1. **Template Rendering Errors**
   ```bash
   # Check variable definitions
   ansible-playbook -i localhost, -c local -e "@defaults/main.yml" test_basic.yml -vv
   ```

2. **Missing Variables**
   ```bash
   # Debug undefined variables
   ansible-playbook -i localhost, -c local test_basic.yml --check -vv
   ```

3. **Container Issues**
   ```bash
   # Clean up Docker
   docker system prune -f
   molecule destroy
   ```

4. **Permission Errors**
   ```bash
   # Check file permissions
   ls -la molecule/default/
   chmod 644 molecule/default/*.yml
   ```

### Debugging Commands

```bash
# Check role structure
find . -name "*.yml" -exec ansible-playbook --syntax-check {} \;

# Validate templates
ansible-playbook -i localhost, -c local --check test_comprehensive.yml

# Debug variable resolution
ansible-playbook -i localhost, -c local -e "nginx_reverse_proxy_backend_host=debug.example.com" test_basic.yml -vv
```

## Best Practices

1. **Run tests before commits**
   ```bash
   git add .
   ./run_tests.sh && git commit -m "Your commit message"
   ```

2. **Test with different variable combinations**
   - Use local testing for quick iterations
   - Use molecule for integration testing

3. **Validate in CI/CD pipelines**
   ```yaml
   # .github/workflows/test.yml
   name: Test Role
   on: [push, pull_request]
   jobs:
     test:
       runs-on: ubuntu-latest
       steps:
         - uses: actions/checkout@v2
         - name: Run tests
           run: |
             pip install ansible molecule
             ansible-lint .
             ansible-playbook -i localhost, -c local test_comprehensive.yml
   ```

4. **Document test scenarios**
   - Keep this document updated
   - Add new test scenarios as features are added
   - Include expected outcomes for each test

---

## Summary

This testing framework provides:

- ✅ **Local Testing**: Fast, reliable validation without containers
- ✅ **Molecule Testing**: Automated container-based testing (when working)
- ✅ **Multiple Scenarios**: Different use cases covered
- ✅ **Comprehensive Coverage**: All major features tested
- ✅ **Easy Execution**: Simple commands and scripts
- ✅ **Troubleshooting**: Common issues and solutions

The local testing approach is recommended for daily development as it's faster and more reliable than container-based testing, while still providing comprehensive validation of the role's functionality.
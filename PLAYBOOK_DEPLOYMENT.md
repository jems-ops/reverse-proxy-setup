# Nginx Reverse Proxy - Playbook Deployment

## 🚀 Overview

This document covers the playbook-based deployment system for the nginx reverse proxy role. The playbook infrastructure provides organized, production-ready deployment capabilities with proper inventory management and configuration.

## 📁 Directory Structure

```
playbooks/
├── ansible.cfg                    # Ansible configuration for playbooks
├── deploy-nginx-proxy.yml         # Main deployment playbook
├── inventories/
│   ├── localhost                  # Production-like inventory with sudo
│   └── localhost-test             # Test inventory without sudo
├── group_vars/
│   └── local.yml                  # Local environment variables
└── host_vars/                     # Host-specific variables (empty)
```

## 🎯 Available Playbook Commands

### Make Targets

| Command | Description |
|---------|-------------|
| `make playbook-dry-run` | Run playbook dry-run test with localhost IP (no changes made) |
| `make playbook-deploy` | Deploy nginx reverse proxy with full sudo privileges |
| `make playbook-deploy-test` | Deploy in test mode without requiring sudo |

### Direct Ansible Commands

```bash
# Dry-run test (no changes made)
cd playbooks && ansible-playbook --check --diff -v -i inventories/localhost-test deploy-nginx-proxy.yml -e "ansible_become=false"

# Production deployment (requires sudo password)
cd playbooks && ansible-playbook -i inventories/localhost deploy-nginx-proxy.yml --ask-become-pass

# Test deployment (no sudo required)
cd playbooks && ansible-playbook -i inventories/localhost-test deploy-nginx-proxy.yml -e "ansible_become=false nginx_reverse_proxy_test_mode=true"
```

## 🧪 Dry-Run Test Results

The dry-run test successfully demonstrates:

✅ **Inventory Configuration**: Properly targets 127.0.0.1 using localhost IP
✅ **Variable Loading**: Successfully loads group_vars and configuration
✅ **Role Execution**: Correctly finds and executes `jimi.nginx_reverse_proxy` role
✅ **Task Preview**: Shows what changes would be made without executing them
✅ **Configuration Generation**: Displays the nginx config that would be created
✅ **SSL Setup**: Shows SSL certificate and key generation process
✅ **Error Handling**: Gracefully handles macOS service management limitations

### Sample Output Preview

```
🚀 Starting Nginx Reverse Proxy Deployment
📅 Deployment time: 2025-09-23T17:10:13Z
🖥️  Target host: 127.0.0.1
🌐 Backend: https://httpbin.org:80
🔗 HTTP Port: 8080
🔒 HTTPS Port: 8443
🧪 Running in TEST MODE - SSL certificates will be self-signed
```

## 📋 Configuration Details

### Inventory Configuration

**`inventories/localhost`** (Production):
```ini
[proxy_servers]
127.0.0.1

[all:vars]
ansible_user=jimi
ansible_become=yes
ansible_become_method=sudo
```

**`inventories/localhost-test`** (Testing):
```ini
[proxy_servers]
127.0.0.1

[all:vars]
ansible_user=jimi
ansible_become=no
```

### Group Variables

**`group_vars/local.yml`**:
```yaml
nginx_reverse_proxy_domain: localhost
nginx_reverse_proxy_backend_url: https://httpbin.org
nginx_reverse_proxy_http_port: 8080
nginx_reverse_proxy_https_port: 8443
nginx_reverse_proxy_generate_ssl: true
nginx_reverse_proxy_test_mode: true
```

## 🎛️ Playbook Features

### Pre-tasks
- Display deployment information with timestamps and configuration
- Show test mode status and SSL certificate warnings
- Ensure nginx package is available (production mode only)

### Role Execution
- Uses `jimi.nginx_reverse_proxy` role with proper tagging
- Supports nginx, proxy, and ssl tags for selective execution

### Post-tasks
- Display comprehensive configuration summary
- Show test commands for validation
- Provide browser testing instructions
- Validate nginx configuration (production mode only)

## 🔧 Advanced Usage

### Custom Backend Deployment
```bash
cd playbooks && ansible-playbook -i inventories/localhost-test deploy-nginx-proxy.yml \
  -e "ansible_become=false" \
  -e "nginx_reverse_proxy_backend_url=https://api.mycompany.com" \
  -e "nginx_reverse_proxy_backend_port=443"
```

### Production Deployment with Custom Domain
```bash
cd playbooks && ansible-playbook -i inventories/localhost deploy-nginx-proxy.yml \
  --ask-become-pass \
  -e "nginx_reverse_proxy_domain=proxy.example.com"
```

### Tag-based Execution
```bash
# Only SSL setup
cd playbooks && ansible-playbook -i inventories/localhost-test deploy-nginx-proxy.yml \
  --tags ssl -e "ansible_become=false"

# Only nginx configuration
cd playbooks && ansible-playbook -i inventories/localhost-test deploy-nginx-proxy.yml \
  --tags nginx -e "ansible_become=false"
```

## 🚨 Known Limitations

1. **macOS Service Management**: The service module fails in check mode on macOS
   - This is expected and doesn't affect actual deployment
   - Real deployments on Linux/systemd work properly

2. **Self-signed Certificates**: Test mode uses self-signed certificates
   - Browser warnings are expected
   - Production deployments should use proper certificates

3. **Sudo Requirements**: Production deployment requires sudo access
   - Use `--ask-become-pass` for interactive password entry
   - Consider SSH key-based sudo for automation

## 🎯 Next Steps

1. **Environment-specific Inventories**: Create inventories for dev/staging/prod
2. **Vault Integration**: Use Ansible Vault for sensitive configuration
3. **Custom SSL Certificates**: Configure proper SSL certificate deployment
4. **Service Monitoring**: Add health check and monitoring tasks
5. **Rollback Capability**: Implement configuration rollback procedures

## 📚 Related Documentation

- [Main README](README.md) - General role information
- [Testing Guide](TESTING.md) - Comprehensive testing procedures  
- [Browser Testing](BROWSER_TESTING.md) - Browser-based testing
- [Troubleshooting](TROUBLESHOOTING.md) - Common issues and solutions
# Deployment Guide

Complete guide for deploying the nginx reverse proxy in different environments.

## Table of Contents

- [Prerequisites](#prerequisites)
- [Local Deployment](#local-deployment)
- [Vagrant Deployment](#vagrant-deployment)
- [Production Deployment](#production-deployment)
- [SSL Configuration](#ssl-configuration)
- [Troubleshooting](#troubleshooting)

## Prerequisites

### Required Software
- Ansible 2.14+
- Python 3.8+
- Target servers with systemd support

### Target System Requirements
- RHEL/CentOS 7+ or Ubuntu 18.04+
- Root/sudo access
- Network connectivity to backend services

## Local Deployment

### Quick Local Testing
```bash
# Test deployment without sudo
cd playbooks
ansible-playbook -i inventories/localhost deploy-nginx-proxy-no-sudo.yml

# Full local deployment with sudo
ansible-playbook -i inventories/localhost deploy-nginx-proxy.yml --ask-become-pass
```

### Using Makefile
```bash
# Quick deployment
make playbook-deploy

# Test deployment
make test-basic
```

## Vagrant Deployment

### Setup Jenkins with Reverse Proxy
```bash
cd playbooks

# 1. Install Jenkins
ansible-playbook -i inventories/vagrant install-jenkins.yml --ask-pass --ask-become-pass

# 2. Setup reverse proxy
ansible-playbook -i inventories/vagrant setup-reverse-proxy.yml --ask-pass --ask-become-pass

# 3. Setup SSL certificates
ansible-playbook -i inventories/vagrant setup-ssl-selfsigned.yml --ask-pass --ask-become-pass

# Or use the orchestration playbook
ansible-playbook -i inventories/vagrant orchestration/deploy-jenkins.yml --ask-pass --ask-become-pass
```

### Setup SonarQube with Reverse Proxy
```bash
# 1. Install SonarQube
ansible-playbook -i inventories/vagrant install-sonarqube.yml --ask-pass --ask-become-pass

# 2. Setup SonarQube reverse proxy
ansible-playbook -i inventories/vagrant setup-sonar-proxy.yml --ask-pass --ask-become-pass
```

## Production Deployment

### Production Inventory Setup
Create a production inventory file:

```ini
[proxy_servers]
proxy1.company.com ansible_user=deploy
proxy2.company.com ansible_user=deploy

[jenkins_servers]
jenkins.company.com ansible_user=deploy

[sonarqube_servers]
sonar.company.com ansible_user=deploy
```

### Production Variables
```yaml
# group_vars/production.yml
nginx_reverse_proxy_server_name: "api.company.com"
nginx_reverse_proxy_backend_host: "internal-api.company.com"
nginx_reverse_proxy_backend_port: 8080
nginx_reverse_proxy_ssl_certificate: "/etc/ssl/certs/company.crt"
nginx_reverse_proxy_ssl_certificate_key: "/etc/ssl/private/company.key"
nginx_reverse_proxy_security_headers_enabled: true
nginx_reverse_proxy_hsts_max_age: 31536000
```

### Production Deployment Commands
```bash
# Deploy to production
ansible-playbook -i production deploy-nginx-proxy.yml --ask-become-pass

# Validate deployment
ansible-playbook -i production orchestration/validate-deployment.yml
```

## SSL Configuration

### Self-Signed Certificates (Development)
```bash
# Generate self-signed certificates
ansible-playbook -i inventories/localhost setup-ssl-selfsigned.yml --ask-become-pass
```

### Production SSL Certificates
```bash
# Copy your certificates to the target server
scp company.crt user@server:/etc/ssl/certs/
scp company.key user@server:/etc/ssl/private/

# Update variables
nginx_reverse_proxy_ssl_certificate: "/etc/ssl/certs/company.crt"
nginx_reverse_proxy_ssl_certificate_key: "/etc/ssl/private/company.key"
```

## Verification

### Test Deployment
```bash
# Test the proxy
curl -k https://your-proxy-server/

# Check SSL
openssl s_client -connect your-proxy-server:443

# Verify headers
curl -I -k https://your-proxy-server/
```

### Health Checks
```bash
# Nginx status
systemctl status nginx

# Check configuration
nginx -t

# View logs
journalctl -u nginx -f
```

## Common Issues

### Permission Errors
```bash
# Fix SELinux context (if applicable)
setsebool -P httpd_can_network_connect 1
restorecon -R /etc/nginx/
```

### Certificate Issues
```bash
# Check certificate validity
openssl x509 -in /etc/ssl/certs/nginx-proxy.crt -text -noout

# Verify key matches certificate
openssl x509 -noout -modulus -in /etc/ssl/certs/nginx-proxy.crt | openssl md5
openssl rsa -noout -modulus -in /etc/ssl/private/nginx-proxy.key | openssl md5
```

For more troubleshooting, see [TROUBLESHOOTING.md](TROUBLESHOOTING.md)
# nginx.local Domain Setup Guide

This document provides a complete guide for setting up and using the `nginx.local` local domain for the nginx reverse proxy deployment.

## Overview

The `nginx.local` domain provides a user-friendly way to access the nginx reverse proxy server at `192.168.92.220` using a local domain name instead of the IP address.

## Setup Components

### 1. ✅ **Local DNS Resolution**

**Hosts File Entry**:
```bash
192.168.92.220 nginx.local
```

**Location**: `/etc/hosts` (macOS/Linux)

**Verification**:
```bash
ping -c 2 nginx.local
# Should resolve to 192.168.92.220
```

### 2. ✅ **Ansible Inventory Configuration**

**New Inventory Group**: `nginx_local`
```ini
[nginx_local]
192.168.92.220 ansible_host=192.168.92.220 server_name=nginx-local ansible_python_interpreter=/usr/bin/python3

[nginx_local:vars]
ansible_user=root
ansible_ssh_common_args='-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null'
```

### 3. ✅ **Group Variables**

**File**: `group_vars/nginx_local.yml`

**Domain Configuration**:
```yaml
# Server identification
proxy_domain: "nginx.local"
proxy_server_name: "nginx.local"
backend_service_name: "nginx-local-backend"

# SSL Configuration
ssl_certificate_domain: "nginx.local"
ssl_certificate_path: "/etc/nginx/ssl/nginx.local.crt"
ssl_private_key_path: "/etc/nginx/ssl/nginx.local.key"

# SSL Certificate details
ssl_certificate_organization: "Local Development Server"
ssl_certificate_organizational_unit: "Dev Team"
ssl_certificate_email: "admin@nginx.local"
```

## Make Commands

### Connection Testing
```bash
# Test connection to nginx.local domain
make test-nginx-local
```

### SSL Certificate Management
```bash
# Deploy SSL certificates for nginx.local domain
make deploy-nginx-local-ssl
```

### Nginx Configuration
```bash
# Deploy nginx reverse proxy configuration
make deploy-nginx-local-proxy
```

### Full Deployment
```bash
# Complete deployment for nginx.local domain
make deploy-nginx-local-full
```

## Deployment Results

### ✅ **DNS Resolution**
```
PING nginx.local (192.168.92.220): 56 data bytes
64 bytes from 192.168.92.220: icmp_seq=0 ttl=64 time=0.432 ms
64 bytes from 192.168.92.220: icmp_seq=1 ttl=64 time=0.651 ms
```

### ✅ **HTTP to HTTPS Redirect**
```http
HTTP/1.1 301 Moved Permanently
Server: nginx/1.20.1
Location: https://nginx.local/
X-Content-Type-Options: nosniff
X-Frame-Options: DENY
```

### ✅ **HTTPS SSL Configuration**
```http
HTTP/2 502 
server: nginx/1.20.1
strict-transport-security: max-age=31536000; includeSubDomains
```

### ✅ **SSL Certificate Details**
```
Subject: CN=nginx.local, O=Local Development Server, OU=Dev Team
Issuer: CN=nginx.local, O=Local Development Server, OU=Dev Team
Valid: September 25, 2025 → September 25, 2026 (1 year)
```

## Access URLs

### Production URLs
- **HTTP**: http://nginx.local (redirects to HTTPS)
- **HTTPS**: https://nginx.local

### Service Status
- ✅ **DNS Resolution**: Working
- ✅ **HTTP Redirect**: Active (301 → HTTPS)
- ✅ **HTTPS SSL**: Valid self-signed certificate
- ✅ **Security Headers**: HSTS, X-Frame-Options, X-Content-Type-Options
- ⚠️ **Backend**: 502 response (no backend service - expected)

## Comparison: Domain vs IP Access

| Feature | nginx.local | 192.168.92.220 |
|---------|-------------|------------------|
| **URL** | https://nginx.local | https://192.168.92.220 |
| **SSL Certificate** | CN=nginx.local | CN=192.168.92.220 |
| **Organization** | Local Development Server | External Test Server |
| **Email** | admin@nginx.local | admin@192.168.92.220 |
| **User Experience** | ✅ Friendly domain | ❌ Hard to remember IP |
| **SSL Warnings** | ⚠️ Self-signed (expected) | ⚠️ Self-signed (expected) |

## Configuration Files Created/Modified

### Local System
- `/etc/hosts` - DNS resolution mapping

### Server Configuration  
- `/etc/nginx/ssl/nginx.local.crt` - SSL certificate
- `/etc/nginx/ssl/nginx.local.key` - SSL private key
- `/etc/nginx/conf.d/nginx-local-backend_upstream.conf` - Upstream config
- `/etc/nginx/conf.d/nginx-local-backend_proxy.conf` - Reverse proxy config

### Project Files
- `group_vars/nginx_local.yml` - Domain-specific variables
- `inventory` - Added nginx_local group
- `Makefile` - Added nginx.local deployment targets

## Advanced Usage

### Custom Backend Configuration
```yaml
# In group_vars/nginx_local.yml
backend_protocol: http
backend_host: 127.0.0.1
backend_port: 3000  # Custom backend port
backend_path: "/api"
```

### Environment-Specific SSL
```yaml
# Development vs Production certificates
ssl_certificate_organization: "{{ 'Production Company' if env == 'prod' else 'Local Development Server' }}"
```

### Multiple Domain Support
```bash
# Add additional domains to /etc/hosts
192.168.92.220 nginx.local api.local admin.local
```

## Troubleshooting

### DNS Resolution Issues
```bash
# Clear DNS cache (macOS)
sudo dscacheutil -flushcache

# Test DNS resolution
nslookup nginx.local
dig nginx.local
```

### SSL Certificate Issues
```bash
# Check certificate on server
ansible -i inventory nginx_local -m shell -a 'openssl x509 -in /etc/nginx/ssl/nginx.local.crt -text -noout' --ask-pass
```

### Connection Issues
```bash
# Test from server itself
ansible -i inventory nginx_local -m shell -a 'curl -I http://localhost' --ask-pass
```

## Benefits of Domain-Based Setup

✅ **User-Friendly**: Easy to remember and type  
✅ **Professional**: More realistic development environment  
✅ **SSL Certificate**: Proper domain-based certificate  
✅ **Development**: Mimics production domain structure  
✅ **Configuration**: Clear separation from IP-based setup  
✅ **Scalability**: Easy to add subdomains (api.nginx.local, admin.nginx.local)  

## Next Steps

1. **Add Subdomains**: Create additional local domains
2. **Backend Services**: Deploy actual backend applications
3. **Load Balancing**: Configure multiple backend servers
4. **Monitoring**: Set up access and error log monitoring
5. **Automation**: Integrate into CI/CD pipeline

The nginx.local domain setup provides a professional, user-friendly development environment that closely mimics production configurations while maintaining the flexibility of local development.
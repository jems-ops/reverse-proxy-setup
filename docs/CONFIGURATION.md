# Configuration Guide

Complete reference for configuring the nginx reverse proxy role.

## Required Variables

### Basic Configuration
```yaml
# Backend service configuration
nginx_reverse_proxy_backend_host: "127.0.0.1"
nginx_reverse_proxy_backend_port: 8080
nginx_reverse_proxy_server_name: "proxy.local"
```

## Optional Variables

### Network Configuration
```yaml
# Listen ports
nginx_reverse_proxy_listen_port_http: 80
nginx_reverse_proxy_listen_port_https: 443

# Backend protocol
nginx_reverse_proxy_backend_protocol: "http"  # or "https"
```

### SSL Configuration
```yaml
# SSL certificate paths
nginx_reverse_proxy_ssl_certificate: "/etc/ssl/certs/nginx-proxy.crt"
nginx_reverse_proxy_ssl_certificate_key: "/etc/ssl/private/nginx-proxy.key"
nginx_reverse_proxy_ssl_dhparam: "/etc/ssl/private/dhparam.pem"

# SSL settings
nginx_reverse_proxy_ssl_protocols: "TLSv1.2 TLSv1.3"
nginx_reverse_proxy_ssl_ciphers: "HIGH:!aNULL:!MD5"
nginx_reverse_proxy_ssl_prefer_server_ciphers: true
```

### Security Headers
```yaml
# Enable/disable security headers
nginx_reverse_proxy_security_headers_enabled: true

# HSTS settings
nginx_reverse_proxy_hsts_max_age: 31536000
nginx_reverse_proxy_hsts_include_subdomains: false

# Other security headers
nginx_reverse_proxy_x_frame_options: "DENY"
nginx_reverse_proxy_x_content_type_options: "nosniff"
nginx_reverse_proxy_x_xss_protection: "1; mode=block"
nginx_reverse_proxy_referrer_policy: "strict-origin-when-cross-origin"
```

### Proxy Settings
```yaml
# Proxy timeouts
nginx_reverse_proxy_connect_timeout: "60s"
nginx_reverse_proxy_send_timeout: "60s"
nginx_reverse_proxy_read_timeout: "60s"

# Buffer settings
nginx_reverse_proxy_buffer_size: "4k"
nginx_reverse_proxy_buffers: "8 4k"
nginx_reverse_proxy_busy_buffers_size: "8k"

# Client settings
nginx_reverse_proxy_client_max_body_size: "10m"
```

### Logging
```yaml
# Access log
nginx_reverse_proxy_access_log: "/var/log/nginx/proxy_access.log"
nginx_reverse_proxy_error_log: "/var/log/nginx/proxy_error.log"
nginx_reverse_proxy_log_level: "warn"
```

## Configuration Examples

### Basic Setup
```yaml
- hosts: proxy_servers
  become: true
  roles:
    - role: nginx_reverse_proxy
      vars:
        nginx_reverse_proxy_backend_host: "api.example.com"
        nginx_reverse_proxy_backend_port: 8080
        nginx_reverse_proxy_server_name: "proxy.example.com"
```

### Production Setup with SSL
```yaml
- hosts: proxy_servers
  become: true
  roles:
    - role: nginx_reverse_proxy
      vars:
        nginx_reverse_proxy_backend_host: "internal-api.company.com"
        nginx_reverse_proxy_backend_port: 3000
        nginx_reverse_proxy_backend_protocol: "https"
        nginx_reverse_proxy_server_name: "api.company.com"
        nginx_reverse_proxy_ssl_certificate: "/etc/ssl/certs/company.crt"
        nginx_reverse_proxy_ssl_certificate_key: "/etc/ssl/private/company.key"
        nginx_reverse_proxy_security_headers_enabled: true
        nginx_reverse_proxy_hsts_max_age: 31536000
        nginx_reverse_proxy_client_max_body_size: "50m"
```

### High Performance Setup
```yaml
- hosts: proxy_servers
  become: true
  roles:
    - role: nginx_reverse_proxy
      vars:
        nginx_reverse_proxy_backend_host: "fast-api.internal"
        nginx_reverse_proxy_backend_port: 8080
        nginx_reverse_proxy_server_name: "api.company.com"
        nginx_reverse_proxy_connect_timeout: "30s"
        nginx_reverse_proxy_send_timeout: "30s"
        nginx_reverse_proxy_read_timeout: "30s"
        nginx_reverse_proxy_buffer_size: "8k"
        nginx_reverse_proxy_buffers: "16 8k"
        nginx_reverse_proxy_client_max_body_size: "100m"
```

### Development Setup
```yaml
- hosts: localhost
  connection: local
  become: true
  roles:
    - role: nginx_reverse_proxy
      vars:
        nginx_reverse_proxy_backend_host: "127.0.0.1"
        nginx_reverse_proxy_backend_port: 3000
        nginx_reverse_proxy_server_name: "dev.local"
        nginx_reverse_proxy_listen_port_https: 8443
        nginx_reverse_proxy_security_headers_enabled: false
```

## Default Values

All default values are defined in `defaults/main.yml`:

```yaml
# Network
nginx_reverse_proxy_listen_port_http: 80
nginx_reverse_proxy_listen_port_https: 443
nginx_reverse_proxy_backend_protocol: "http"

# SSL
nginx_reverse_proxy_ssl_protocols: "TLSv1.2 TLSv1.3"
nginx_reverse_proxy_ssl_prefer_server_ciphers: true

# Security
nginx_reverse_proxy_security_headers_enabled: true
nginx_reverse_proxy_hsts_max_age: 31536000
nginx_reverse_proxy_x_frame_options: "DENY"

# Proxy
nginx_reverse_proxy_connect_timeout: "60s"
nginx_reverse_proxy_send_timeout: "60s"
nginx_reverse_proxy_read_timeout: "60s"
nginx_reverse_proxy_client_max_body_size: "10m"

# Logging
nginx_reverse_proxy_log_level: "warn"
```

## Variable Validation

The role includes validation for required variables:

- `nginx_reverse_proxy_backend_host` - Must be defined
- `nginx_reverse_proxy_backend_port` - Must be a valid port number
- `nginx_reverse_proxy_server_name` - Must be defined

## Environment-Specific Configuration

### Group Variables
```yaml
# group_vars/production.yml
nginx_reverse_proxy_security_headers_enabled: true
nginx_reverse_proxy_hsts_max_age: 31536000
nginx_reverse_proxy_log_level: "error"

# group_vars/development.yml
nginx_reverse_proxy_security_headers_enabled: false
nginx_reverse_proxy_log_level: "debug"
```

### Host Variables
```yaml
# host_vars/proxy1.company.com.yml
nginx_reverse_proxy_server_name: "api-east.company.com"
nginx_reverse_proxy_backend_host: "api-east.internal"

# host_vars/proxy2.company.com.yml
nginx_reverse_proxy_server_name: "api-west.company.com"  
nginx_reverse_proxy_backend_host: "api-west.internal"
```
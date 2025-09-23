Nginx Reverse Proxy
===================

An Ansible role that installs and configures Nginx as a reverse proxy with TLS support using self-signed certificates. This role is designed for RHEL/CentOS systems and provides a secure reverse proxy setup with configurable backend servers.

Requirements
------------

- Ansible 2.14 or higher
- Target system must be RHEL/CentOS 7+ or similar (using yum/dnf package manager)
- OpenSSL must be available on the target system for certificate generation
- Root/sudo access on target systems

Role Variables
--------------

### Backend Configuration

- `nginx_reverse_proxy_backend_host`: Backend server hostname/IP (default: "127.0.0.1")
- `nginx_reverse_proxy_backend_port`: Backend server port (default: 8080)
- `nginx_reverse_proxy_backend_protocol`: Backend protocol (default: "http")

### Server Configuration

- `nginx_reverse_proxy_server_name`: Server name for nginx config (default: "{{ ansible_hostname }}")
- `nginx_reverse_proxy_listen_port_https`: HTTPS port (default: 443)
- `nginx_reverse_proxy_listen_port_http`: HTTP port for redirect (default: 80)

### TLS Configuration

- `nginx_reverse_proxy_tls_dir`: Directory for TLS files (default: "/etc/nginx/tls")
- `nginx_reverse_proxy_ssl_certificate`: Path to SSL certificate (default: "{{ nginx_reverse_proxy_tls_dir }}/selfsigned.crt")
- `nginx_reverse_proxy_ssl_certificate_key`: Path to SSL private key (default: "{{ nginx_reverse_proxy_tls_dir }}/selfsigned.key")
- `nginx_reverse_proxy_ssl_dhparam`: Path to DH parameters file (default: "{{ nginx_reverse_proxy_tls_dir }}/dhparam.pem")
- `nginx_reverse_proxy_ssl_protocols`: SSL/TLS protocols (default: "TLSv1.2 TLSv1.3")

### SSL Certificate Generation

- `nginx_reverse_proxy_ssl_country`: Certificate country (default: "US")
- `nginx_reverse_proxy_ssl_state`: Certificate state (default: "DC")
- `nginx_reverse_proxy_ssl_locality`: Certificate locality (default: "Washington")
- `nginx_reverse_proxy_ssl_organization`: Certificate organization (default: "Demo")
- `nginx_reverse_proxy_ssl_organizational_unit`: Certificate OU (default: "IT")

### Security Headers

- `nginx_reverse_proxy_security_headers_enabled`: Enable security headers (default: true)
- `nginx_reverse_proxy_hsts_max_age`: HSTS max-age in seconds (default: 31536000)

Dependencies
------------

None.

Example Playbooks
-----------------

### Basic Usage

```yaml
- hosts: proxy_servers
  become: true
  roles:
    - nginx_reverse_proxy
```

### Custom Backend Configuration

```yaml
- hosts: proxy_servers
  become: true
  roles:
    - role: nginx_reverse_proxy
      vars:
        nginx_reverse_proxy_backend_host: "10.0.1.100"
        nginx_reverse_proxy_backend_port: 3000
        nginx_reverse_proxy_server_name: "api.example.com"
```

### HTTPS Backend with Custom SSL Settings

```yaml
- hosts: proxy_servers
  become: true
  roles:
    - role: nginx_reverse_proxy
      vars:
        nginx_reverse_proxy_backend_protocol: "https"
        nginx_reverse_proxy_backend_host: "secure-backend.internal"
        nginx_reverse_proxy_backend_port: 8443
        nginx_reverse_proxy_ssl_organization: "My Company"
        nginx_reverse_proxy_ssl_country: "CA"
```

Features
--------

- ✅ Automatic Nginx installation using package manager
- ✅ Self-signed TLS certificate generation
- ✅ Strong SSL/TLS configuration with modern ciphers
- ✅ Security headers (HSTS, X-Frame-Options, etc.)
- ✅ HTTP to HTTPS redirect
- ✅ Configurable backend servers
- ✅ DH parameters generation for Perfect Forward Secrecy
- ✅ Molecule testing support

Testing
-------

This role includes comprehensive testing with an easy-to-use Makefile interface.

### Quick Testing
```bash
# See all available commands
make help

# Run complete test suite
make test

# Quick validation
make quick-test

# Check dependencies
make check-deps
```

### Testing Options
- **Local Testing**: Fast template and configuration validation
- **Molecule Testing**: Container-based integration testing
- **Custom Testing**: Test with your own backend configurations
- **Browser Testing**: HTTP to HTTPS redirect validation with visual testing

### Browser Testing
```bash
# Visual browser testing
make test-browser-open

# Command-line redirect testing  
make test-curl
```

For detailed testing documentation, see [MAKEFILE_GUIDE.md](MAKEFILE_GUIDE.md), [TESTING.md](TESTING.md), and [BROWSER_TESTING.md](BROWSER_TESTING.md).

License
-------

MIT

Author Information
------------------

Created by Jimi for Leena Cloud Solutions. This role provides a secure and configurable Nginx reverse proxy setup for development and production environments.

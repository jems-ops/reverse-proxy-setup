# Jenkins + Reverse Proxy Orchestration

This directory contains orchestrated deployment playbooks that coordinate multiple roles to deploy complete infrastructures. The orchestration approach simplifies complex deployments by using parameterized, modular roles that can be easily configured for different environments.

## 🎯 Features

- **Complete Infrastructure Deployment**: Deploy Jenkins with reverse proxy and SSL in a single command
- **Environment-Specific Configurations**: Separate variable files for development, staging, and production
- **Modular Architecture**: Uses reusable roles that can be mixed and matched
- **Comprehensive Validation**: Built-in health checks and deployment validation
- **Flexible Configuration**: Override settings via inventory, variables, or command line

## 📁 Directory Structure

```
orchestration/
├── deploy-jenkins.yml          # Jenkins-specific orchestration playbook
├── deploy-webapp.yml           # Generic web app orchestration playbook
├── inventories/                # Server inventories for different environments
│   ├── jenkins-deployment.yml  # Production inventory template
│   └── vagrant-jenkins.yml     # Vagrant/development inventory
├── vars/                       # Environment-specific variable files
│   ├── jenkins-production.yml  # Production configuration
│   └── jenkins-vagrant.yml     # Development/Vagrant configuration
├── Makefile                    # Simplified deployment commands
└── README.md                   # This documentation
```

## 🚀 Quick Start

### 1. Vagrant Development Deployment

For local testing with Vagrant VMs:

```bash
# Deploy complete Jenkins infrastructure
make vagrant-deploy

# Or use the full command
ansible-playbook -i inventories/vagrant-jenkins.yml \
  -e @vars/jenkins-vagrant.yml \
  deploy-jenkins.yml
```

### 2. Production Deployment

For production servers:

```bash
# Interactive production deployment with safety prompt
make production-deploy

# Or specify custom inventory/variables
make deploy-jenkins \
  INVENTORY=inventories/my-servers.yml \
  VARS_FILE=vars/my-config.yml
```

### 3. Generic Web Application Deployment

For deploying any web service behind a reverse proxy:

```bash
# Deploy any web application with proxy
make deploy-webapp \
  INVENTORY=inventories/my-app.yml \
  VARS_FILE=vars/my-app-config.yml
```

## 📋 Available Make Commands

### Deployment Commands
- `make vagrant-deploy` - Deploy Jenkins to Vagrant environment
- `make production-deploy` - Deploy Jenkins to production (with safety prompt)
- `make deploy-jenkins` - Deploy Jenkins with custom parameters
- `make deploy-webapp` - Deploy generic web application with reverse proxy

### Testing & Validation
- `make test-connection` - Test SSH connectivity to target servers
- `make validate-deployment` - Validate current deployment status
- `make status` - Check service status on all servers
- `make ping` - Quick connectivity test (alias for test-connection)
- `make health` - Quick health check (alias for status)

### Maintenance
- `make logs` - View service logs from all servers
- `make clean` - Clean up temporary Ansible files
- `make config` - Show current configuration

### Development
- `make debug` - Run deployment with maximum verbosity
- `make dry-run` - Run deployment in check mode (no changes)

## 🔧 Configuration

### Environment Variables

Override default settings using environment variables:

```bash
# Use custom files
export INVENTORY=inventories/my-servers.yml
export VARS_FILE=vars/my-config.yml
make deploy-jenkins

# Increase verbosity
export VERBOSE=-vvv
make vagrant-deploy
```

### Inventory Structure

Your inventory should define `backend_servers` and `proxy_servers` groups:

```yaml
all:
  children:
    backend_servers:
      hosts:
        jenkins-backend:
          ansible_host: 192.168.1.10
          ansible_user: ubuntu
    
    proxy_servers:
      hosts:
        jenkins-proxy:
          ansible_host: 192.168.1.11
          ansible_user: ubuntu

  vars:
    service_name: jenkins
    service_port: 8080
    proxy_domain: jenkins.example.com
    use_ssl: true
```

### Variable Configuration

Key variables you can configure:

#### Service Configuration
```yaml
service_name: jenkins           # Service identifier
service_port: 8080             # Backend service port
service_protocol: http         # Backend protocol
proxy_domain: jenkins.local    # Frontend domain
```

#### SSL Configuration
```yaml
use_ssl: true                  # Enable SSL/HTTPS
ssl_self_signed: true         # Use self-signed certificates
ssl_certificate_path: /etc/ssl/certs/jenkins.crt
ssl_private_key_path: /etc/ssl/private/jenkins.key
```

#### Jenkins Configuration
```yaml
jenkins_java_version: 17       # Java version for Jenkins
jenkins_admin_username: admin  # Initial admin user
jenkins_websocket_support: true # Enable WebSocket proxying
jenkins_memory_options: "-Xms512m -Xmx2048m"
```

#### Performance & Security
```yaml
max_body_size: 100M           # Max upload size
timeout_seconds: 150          # Request timeout
enable_firewall: true         # Configure firewall rules
```

## 📊 Deployment Process

The orchestration performs these steps:

1. **Overview Display** - Shows deployment configuration
2. **Backend Installation** - Installs Jenkins on backend servers
3. **SSL Certificate Generation** - Creates self-signed certificates (if needed)
4. **Reverse Proxy Setup** - Configures Nginx with SSL and proxy rules
5. **Validation** - Tests backend and proxy accessibility
6. **Results Summary** - Displays deployment status and next steps

## 🔍 Troubleshooting

### Common Issues

**Connection Failed**
```bash
# Test connectivity
make test-connection

# Check SSH configuration in inventory
ansible all -i inventories/your-inventory.yml -m ping
```

**Service Not Starting**
```bash
# Check service status
make status

# View detailed logs
make logs

# Debug with verbose output
make debug
```

**SSL Certificate Issues**
```bash
# For self-signed certificates, browser warnings are expected
# Add security exception in browser or use --insecure with curl

# Test SSL configuration
curl -k https://your-domain.com
```

**Proxy Not Working**
```bash
# Test backend directly
curl http://backend-server:8080

# Test proxy configuration
ansible proxy_servers -i inventory.yml -m shell -a "nginx -t"

# Check proxy logs
make logs
```

### Environment-Specific Notes

#### Vagrant Development
- Firewall rules are disabled for simplicity
- Self-signed certificates generate browser warnings
- Memory settings optimized for VMs
- SSH password authentication enabled

#### Production
- Firewall rules strictly enforced
- Consider using real SSL certificates
- Performance settings optimized for production
- SSH key authentication recommended

## 🔄 Advanced Usage

### Custom Roles Integration

Add your own roles to the orchestration:

```yaml
- name: Install Custom Application
  hosts: backend_servers
  become: yes
  roles:
    - role: my-custom-app
      vars:
        app_port: "{{ service_port }}"
        app_domain: "{{ proxy_domain }}"
```

### Multi-Environment Deployment

Create environment-specific files:

```bash
# Development
make deploy-jenkins \
  INVENTORY=inventories/dev.yml \
  VARS_FILE=vars/dev-config.yml

# Staging
make deploy-jenkins \
  INVENTORY=inventories/staging.yml \
  VARS_FILE=vars/staging-config.yml

# Production
make deploy-jenkins \
  INVENTORY=inventories/prod.yml \
  VARS_FILE=vars/prod-config.yml
```

### Integration with CI/CD

Example GitLab CI configuration:

```yaml
deploy:
  script:
    - cd playbooks/orchestration
    - make deploy-jenkins \
        INVENTORY=inventories/$CI_ENVIRONMENT_NAME.yml \
        VARS_FILE=vars/$CI_ENVIRONMENT_NAME.yml
  only:
    - main
```

## 📝 Contributing

When adding new orchestration playbooks:

1. Follow the established naming pattern (`deploy-<service>.yml`)
2. Use the standard host groups (`backend_servers`, `proxy_servers`)
3. Include deployment overview and validation steps
4. Add corresponding variable files for different environments
5. Update the Makefile with new deployment targets
6. Document configuration options in this README

## 🔗 Related Documentation

- [Original Jenkins Deployment Guide](../VAGRANT_JENKINS_DEPLOYMENT.md)
- [Role Documentation](../roles/)
- [Inventory Examples](../inventories/)
- [Variable Configuration](../group_vars/)

---

This orchestration framework provides a scalable, maintainable approach to infrastructure deployment that can be easily adapted for different services, environments, and requirements.
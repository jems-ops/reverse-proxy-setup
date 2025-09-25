# Individual Jenkins Server Setup Summary

## Overview
The nginx reverse proxy project has been reconfigured to support individual Jenkins server deployments instead of a clustered/master-slave approach. Each Jenkins server (`jenkins.local` and `jslave.local`) can now be deployed and configured independently with nginx.local serving as a reverse proxy.

## Configuration Changes

### 1. Updated Inventory Structure
**File**: `inventory`

Changed from clustered `jenkins_masters` group to individual server groups:
- `[jenkins_local]` - 192.168.201.11 (jenkins.local)
- `[jslave_local]` - 192.168.92.221 (jslave.local)

Each server has its own configuration and can be targeted independently.

### 2. Created Individual Group Variables

**Files Created**:
- `group_vars/jenkins_local.yml` - Configuration for jenkins.local server
- `group_vars/jslave_local.yml` - Configuration for jslave.local server

Each contains:
- Jenkins-specific settings (port, admin credentials, Java options)
- Server identification and descriptions
- Environment-specific configurations
- Backend proxy reference settings

### 3. Updated nginx.local Configuration
**File**: `group_vars/nginx_local.yml`

- Disabled load balancing (`proxy_load_balancing: false`)
- Added individual server configurations in `jenkins_servers` dictionary
- Maintains SSL and proxy settings for single-backend configurations
- Default backend points to jenkins.local (192.168.201.11:8080)

### 4. Created Individual Deployment Playbooks

**Jenkins Server Playbooks**:
- `playbooks/deploy-jenkins-local.yml` - Deploy Jenkins to jenkins.local
- `playbooks/deploy-jslave-local.yml` - Deploy Jenkins to jslave.local

**Nginx Proxy Playbooks**:
- `playbooks/deploy-nginx-jenkins-local-proxy.yml` - Configure nginx.local → jenkins.local proxy
- `playbooks/deploy-nginx-jslave-local-proxy.yml` - Configure nginx.local → jslave.local proxy

### 5. Added Makefile Targets

**Connection Testing**:
- `make test-jenkins-local` - Test connection to jenkins.local
- `make test-jslave-local` - Test connection to jslave.local

**Individual Deployments**:
- `make deploy-jenkins-local` - Deploy Jenkins to jenkins.local only
- `make deploy-jslave-local` - Deploy Jenkins to jslave.local only
- `make deploy-nginx-jenkins-local-proxy` - Configure nginx.local → jenkins.local proxy
- `make deploy-nginx-jslave-local-proxy` - Configure nginx.local → jslave.local proxy

**Full Deployments**:
- `make deploy-jenkins-local-full` - Deploy Jenkins + configure nginx.local proxy for jenkins.local
- `make deploy-jslave-local-full` - Deploy Jenkins + configure nginx.local proxy for jslave.local

## Usage Instructions

### Deploy to jenkins.local Server
```bash
# Test connection first
make test-jenkins-local

# Deploy Jenkins only
make deploy-jenkins-local

# Or deploy Jenkins + configure nginx.local proxy
make deploy-jenkins-local-full
```

### Deploy to jslave.local Server
```bash
# Test connection first
make test-jslave-local

# Deploy Jenkins only
make deploy-jslave-local

# Or deploy Jenkins + configure nginx.local proxy  
make deploy-jslave-local-full
```

### Switch nginx.local Backend
To switch which Jenkins server nginx.local proxies to:
```bash
# Point nginx.local to jenkins.local
make deploy-nginx-jenkins-local-proxy

# Point nginx.local to jslave.local  
make deploy-nginx-jslave-local-proxy
```

## Access Information

### Direct Jenkins Access
- **jenkins.local**: http://192.168.201.11:8080
- **jslave.local**: http://192.168.92.221:8080

### Via nginx.local Proxy (SSL)
- **HTTPS**: https://nginx.local (proxies to configured backend)
- **HTTP**: http://nginx.local (redirects to HTTPS)

### Default Credentials
- **Username**: admin
- **Password**: jenkins123

## Domain Name Setup (Required)

Add these entries to `/etc/hosts` for domain name resolution:
```
192.168.201.11  jenkins.local
192.168.92.221  jslave.local
192.168.92.220  nginx.local
```

## Key Features

✅ **Individual Server Management** - Each Jenkins server is deployed and managed independently
✅ **Flexible Proxy Configuration** - nginx.local can be configured to proxy to either server
✅ **SSL Termination** - nginx.local handles SSL with self-signed certificates
✅ **HTTP to HTTPS Redirect** - All HTTP traffic redirected to secure HTTPS
✅ **OS-Agnostic Deployment** - Supports both Rocky Linux and Debian-based systems
✅ **Comprehensive Testing** - Connection tests for all servers
✅ **Makefile Integration** - Simple commands for all deployment scenarios

## Next Steps

1. Test connections to both servers
2. Deploy Jenkins to your preferred server first
3. Configure nginx.local proxy to point to that server
4. Access via https://nginx.local
5. If needed, deploy to the second server later and switch proxy as required

This setup provides maximum flexibility while maintaining the simplicity of individual server management without the complexity of clustering or load balancing.
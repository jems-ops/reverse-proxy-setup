# Vagrant Jenkins Deployment Guide

## 🚀 Overview

This guide covers the deployment of Jenkins with an Nginx reverse proxy on Vagrant virtual machines:
- **node01 (192.168.201.11)**: Jenkins server
- **node02 (192.168.201.12)**: Nginx reverse proxy with SSL

## 📋 Prerequisites

### 1. Vagrant Servers Must Be Running
Ensure your Vagrant environment is up and accessible:
```bash
# Check if VMs are running
vagrant status

# Start VMs if needed
vagrant up

# Test connectivity
ping 192.168.201.11
ping 192.168.201.12
```

### 2. SSH Access Verification
Test SSH connectivity:
```bash
ssh vagrant@192.168.201.11  # password: vagrant
ssh vagrant@192.168.201.12  # password: vagrant
```

## 🎯 Deployment Commands

### Quick Start - Full Deployment
```bash
# Test connectivity first
make vagrant-test-connection

# Deploy everything at once
make vagrant-deploy-full
```

### Step-by-Step Deployment
```bash
# 1. Test connection to both nodes
make vagrant-test-connection

# 2. Install Jenkins on node01
make vagrant-deploy-jenkins

# 3. Setup reverse proxy on node02  
make vagrant-setup-proxy

# 4. Check service status
make vagrant-status
```

### Individual Components
```bash
# Just Jenkins installation
make vagrant-deploy-jenkins

# Just reverse proxy setup
make vagrant-setup-proxy

# Check status of services
make vagrant-status
```

## 📁 Project Structure

```
playbooks/
├── inventories/
│   └── vagrant                    # Vagrant inventory file
├── group_vars/
│   └── vagrant.yml               # Vagrant-specific variables
├── templates/
│   ├── nginx_temp.conf.j2        # Temporary nginx config
│   └── nginx_reverse_proxy.conf.j2  # Final nginx config
├── install-jenkins.yml           # Jenkins installation playbook
├── setup-reverse-proxy.yml       # Reverse proxy setup playbook
└── deploy-vagrant-jenkins.yml    # Master deployment playbook
```

## ⚙️ Configuration

### Default Settings
- **Jenkins URL**: http://192.168.201.11:8080
- **Proxy Domain**: jenkins.local  
- **Proxy URL**: https://jenkins.local (via 192.168.201.12)
- **SSL**: Self-signed certificate (for testing)
- **Admin User**: admin / jenkins123

### Customization
Edit `playbooks/group_vars/vagrant.yml` to customize:
```yaml
proxy_domain: jenkins.local        # Change domain name
jenkins_port: 8080                # Change Jenkins port
use_letsencrypt: false            # Enable real SSL (needs real domain)
letsencrypt_email: admin@domain.com
```

## 🔧 Troubleshooting

### 1. Connection Issues
**Problem**: "No route to host" or SSH connection fails
```bash
# Solutions:
# 1. Check if VMs are running
vagrant status

# 2. Restart VMs if needed
vagrant reload

# 3. Check network configuration
vagrant ssh node01 -c "ip addr show"
vagrant ssh node02 -c "ip addr show"

# 4. Test basic connectivity
ping 192.168.201.11
ping 192.168.201.12
```

### 2. SSH Authentication Issues
**Problem**: Permission denied or authentication failures
```bash
# Solutions:
# 1. Use password authentication (inventory is configured for this)
# 2. Check SSH service is running on VMs
vagrant ssh node01 -c "sudo systemctl status sshd"

# 3. Verify credentials
ssh -o PreferredAuthentications=password vagrant@192.168.201.11
```

### 3. Deployment Failures
**Problem**: Playbook tasks fail during execution
```bash
# Debug steps:
# 1. Check individual connectivity
ansible -i playbooks/inventories/vagrant jenkins_servers -m ping
ansible -i playbooks/inventories/vagrant proxy_servers -m ping

# 2. Run with verbose output
cd playbooks && ansible-playbook -i inventories/vagrant -vvv deploy-vagrant-jenkins.yml

# 3. Check service status manually
vagrant ssh node01 -c "sudo systemctl status jenkins"
vagrant ssh node02 -c "sudo systemctl status nginx"
```

### 4. SSL Certificate Issues
**Problem**: Browser shows certificate warnings
```bash
# This is expected with self-signed certificates
# Solutions:
# 1. Accept the certificate in your browser
# 2. Add to /etc/hosts file:
echo "192.168.201.12 jenkins.local" | sudo tee -a /etc/hosts

# 3. For real SSL, edit group_vars/vagrant.yml:
use_letsencrypt: true
proxy_domain: your-real-domain.com
```

## 🧪 Testing the Deployment

### 1. Service Verification
```bash
# Check service status
make vagrant-status

# Manual verification
vagrant ssh node01 -c "curl -s http://localhost:8080" | head -5
vagrant ssh node02 -c "curl -s https://localhost -k" | head -5
```

### 2. End-to-End Testing
```bash
# Add to your /etc/hosts file
echo "192.168.201.12 jenkins.local" | sudo tee -a /etc/hosts

# Test access
curl -k https://jenkins.local
curl -I https://jenkins.local  # Check headers
```

### 3. Browser Testing
1. Add to `/etc/hosts`: `192.168.201.12 jenkins.local`
2. Visit: https://jenkins.local
3. Accept the self-signed certificate warning
4. You should see the Jenkins setup page

## 📊 Expected Results

After successful deployment, you should see:

### Jenkins Server (node01)
- ✅ Jenkins service running on port 8080
- ✅ Java 11 installed
- ✅ Firewall configured
- ✅ Initial admin password generated

### Reverse Proxy (node02)
- ✅ Nginx service running
- ✅ SSL certificate generated
- ✅ Reverse proxy configuration active
- ✅ Firewall configured (ports 80, 443, 22)
- ✅ HTTP to HTTPS redirect working

### Access Points
- **Direct Jenkins**: http://192.168.201.11:8080
- **Via Proxy**: https://jenkins.local (requires /etc/hosts entry)
- **Redirect Test**: http://jenkins.local → https://jenkins.local

## 🔐 Security Features

- UFW firewall enabled on both servers
- HTTPS-only access (HTTP redirects to HTTPS)
- Security headers configured
- SSH access restricted to key/password authentication
- Jenkins isolated behind reverse proxy

## 📚 Advanced Usage

### Custom Domain Setup
1. Edit `group_vars/vagrant.yml`:
```yaml
proxy_domain: jenkins.mycompany.local
use_letsencrypt: false  # Keep false for local domains
```

2. Redeploy:
```bash
make vagrant-deploy-full
```

3. Update /etc/hosts:
```bash
echo "192.168.201.12 jenkins.mycompany.local" | sudo tee -a /etc/hosts
```

### Production-Ready Configuration
For a production deployment with real domains:
```yaml
proxy_domain: jenkins.yourdomain.com
use_letsencrypt: true
letsencrypt_email: admin@yourdomain.com
jenkins_java_options: "-Djava.awt.headless=true -Xmx2048m"
```

## 🆘 Getting Help

If you encounter issues:
1. Check the troubleshooting section above
2. Run with verbose output: `ansible-playbook -vvv`
3. Check system logs on VMs: `sudo journalctl -u jenkins -f`
4. Verify network connectivity between nodes
5. Ensure all prerequisites are met

## 🎉 Next Steps

After successful deployment:
1. Complete Jenkins initial setup wizard
2. Install recommended plugins
3. Create your admin user account
4. Configure Jenkins for your CI/CD needs
5. Set up Jenkins jobs and pipelines
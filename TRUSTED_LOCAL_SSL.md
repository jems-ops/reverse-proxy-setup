# 🔒 Creating Trusted Local SSL Certificates

## 🎯 Problem
Browser shows "connection is insecure" for https://jenkins.local because we're using self-signed certificates.

## ✅ Solution: mkcert (Locally Trusted Certificates)

### What is mkcert?
mkcert is a tool that creates locally-trusted development certificates. It creates a local Certificate Authority (CA) and adds it to your system's trust store.

## 🛠️ Setup Instructions

### Step 1: Install mkcert
```bash
# macOS with Homebrew
brew install mkcert

# Alternative: Download from GitHub
# https://github.com/FiloSottile/mkcert/releases
```

### Step 2: Install Local CA
```bash
# Create and install local Certificate Authority
mkcert -install

# Output should show:
# Created a new local CA 💥
# The local CA is now installed in your system trust store! ⚡️
```

### Step 3: Generate Certificates for Jenkins
```bash
# Navigate to project directory
cd /Users/jimi/nginx_reverse_proxy

# Create certificates directory
mkdir -p ssl-certs

# Generate certificate for jenkins.local
mkcert -key-file ssl-certs/jenkins.local-key.pem \
       -cert-file ssl-certs/jenkins.local.pem \
       jenkins.local

# Output should show:
# Created a new certificate valid for the following names 📜
# - "jenkins.local"
```

### Step 4: Update Ansible Configuration
```bash
# Edit group variables to use new certificates
nano playbooks/group_vars/vagrant.yml
```

Add these lines:
```yaml
# Use mkcert certificates instead of self-signed
use_mkcert_certs: true
ssl_cert_path: /Users/jimi/nginx_reverse_proxy/ssl-certs/jenkins.local.pem
ssl_key_path: /Users/jimi/nginx_reverse_proxy/ssl-certs/jenkins.local-key.pem
```

### Step 5: Copy Certificates to Proxy Server
```bash
# Copy certificates to nginx server
scp ssl-certs/jenkins.local.pem vagrant@192.168.201.12:/tmp/
scp ssl-certs/jenkins.local-key.pem vagrant@192.168.201.12:/tmp/

# SSH to proxy server and install certificates
ssh vagrant@192.168.201.12
sudo mv /tmp/jenkins.local.pem /etc/nginx/ssl/jenkins.local.crt
sudo mv /tmp/jenkins.local-key.pem /etc/nginx/ssl/jenkins.local.key
sudo chown root:root /etc/nginx/ssl/jenkins.local.*
sudo chmod 600 /etc/nginx/ssl/jenkins.local.*

# Restart nginx
sudo systemctl restart nginx
```

### Step 6: Test the Trusted Certificate
```bash
# Test from your Mac
curl -I https://jenkins.local

# Open in browser - should show green lock icon!
open https://jenkins.local
```

## 🎉 Results

After implementing mkcert:
- ✅ **Green Lock Icon**: Browser shows secure connection
- ✅ **No Warnings**: No "insecure connection" messages
- ✅ **Trusted Certificate**: Certificate chain validates properly
- ✅ **Development Friendly**: Easy to use across projects

## 🔄 Ansible Automation for mkcert

### Create Ansible Task to Use mkcert Certificates
Create a new playbook: `playbooks/update-ssl-certs.yml`

```yaml
---
- name: Update SSL certificates with mkcert
  hosts: proxy_servers
  become: yes
  vars:
    local_cert_dir: "/Users/jimi/nginx_reverse_proxy/ssl-certs"
    
  tasks:
    - name: Check if mkcert certificates exist locally
      stat:
        path: "{{ local_cert_dir }}/jenkins.local.pem"
      register: mkcert_cert
      delegate_to: localhost
      become: no
      
    - name: Copy mkcert certificate to proxy server
      copy:
        src: "{{ local_cert_dir }}/jenkins.local.pem"
        dest: /etc/nginx/ssl/jenkins.local.crt
        owner: root
        group: root
        mode: '0600'
      when: mkcert_cert.stat.exists
      notify: restart nginx
      
    - name: Copy mkcert private key to proxy server
      copy:
        src: "{{ local_cert_dir }}/jenkins.local-key.pem"
        dest: /etc/nginx/ssl/jenkins.local.key
        owner: root
        group: root
        mode: '0600'
      when: mkcert_cert.stat.exists
      notify: restart nginx
      
    - name: Test nginx configuration
      command: nginx -t
      register: nginx_test_result
      failed_when: nginx_test_result.rc != 0
      
  handlers:
    - name: restart nginx
      systemd:
        name: nginx
        state: restarted
```

Run the playbook:
```bash
cd /Users/jimi/nginx_reverse_proxy
ansible-playbook -i playbooks/inventories/vagrant playbooks/update-ssl-certs.yml --ask-pass --ask-become-pass
```

## 🎯 Alternative: Chrome Flag (Quick Fix)

If you just want to ignore SSL warnings for localhost/development:

1. Open Chrome
2. Go to: `chrome://flags/#allow-insecure-localhost`
3. Enable "Allow invalid certificates for resources loaded from localhost"
4. Restart Chrome

This will ignore SSL warnings for all localhost/local development sites.

## 📋 Comparison

| Method | Security | Browser Warnings | Setup Complexity | Team Sharing |
|--------|----------|------------------|------------------|-------------|
| **Self-signed** | ✅ Encrypted | ⚠️ Warnings | 🟢 Simple | 🟢 Easy |
| **mkcert** | ✅ Encrypted | ✅ No warnings | 🟡 Medium | 🟡 Each dev needs setup |
| **Chrome flag** | ✅ Encrypted | ✅ Ignored | 🟢 Very simple | 🔴 Individual only |
| **Real CA cert** | ✅ Encrypted | ✅ No warnings | 🔴 Complex | ✅ Works everywhere |

## 🎯 Recommendation

For your Jenkins development setup:

### **Keep Self-signed for Now** ✅
- Works perfectly for development
- Already configured and working
- Easy to share with team
- Security is still present (encryption works)

### **Add mkcert Later** (Optional)
- Better user experience (no warnings)
- Good for frequent development work
- Each team member needs to install mkcert
- More realistic production-like testing

## 🛡️ Security Reminder

**Important**: Both self-signed and mkcert certificates provide the same level of encryption. The browser warning is about trust/authenticity, not about encryption strength. Your Jenkins login and data are still fully protected!
# 🌐 Creating Local Domain Names for Development

## 📋 Overview

This guide explains how to create custom local domain names like `jenkins.local`, `app.dev`, or `myproject.test` for your development environment. This is essential for testing applications with proper domain names, SSL certificates, and realistic production-like setups.

## 🎯 Why Use Local Domains?

### Benefits
- ✅ **Realistic Testing**: Test with real domain names instead of localhost
- ✅ **SSL Development**: Enable HTTPS with proper domain names
- ✅ **Cookie Management**: Proper cookie scope and security
- ✅ **CORS Testing**: Test cross-origin requests accurately
- ✅ **Multi-service Architecture**: Route different services to different domains
- ✅ **Professional URLs**: Clean, memorable development URLs

### Common Use Cases
- Web application development
- Microservices architecture
- API gateway testing
- SSL/TLS development
- Multi-tenant applications
- DevOps and CI/CD pipelines

## 🔧 Method 1: Hosts File (Most Common)

### What is the Hosts File?
The hosts file is a local DNS override that maps domain names to IP addresses on your machine only. It takes precedence over DNS lookups.

### Location by Operating System

| OS | Hosts File Location |
|----|-------------------|
| **macOS** | `/etc/hosts` |
| **Linux** | `/etc/hosts` |
| **Windows** | `C:\Windows\System32\drivers\etc\hosts` |

### Adding Local Domains

#### On macOS/Linux:
```bash
# Add single domain
echo "192.168.201.12 jenkins.local" | sudo tee -a /etc/hosts

# Add multiple domains
echo "192.168.201.12 jenkins.local api.local admin.local" | sudo tee -a /etc/hosts

# Edit hosts file manually
sudo nano /etc/hosts
```

#### On Windows (as Administrator):
```cmd
# Open Command Prompt as Administrator
notepad C:\Windows\System32\drivers\etc\hosts
```

### Example Hosts File Entries
```bash
# Local development servers
127.0.0.1       localhost
127.0.0.1       myapp.local
127.0.0.1       api.local
127.0.0.1       admin.local

# Vagrant VMs
192.168.201.11  jenkins-backend.local
192.168.201.12  jenkins.local
192.168.56.10   database.local

# Docker containers
172.17.0.2      redis.local
172.17.0.3      postgres.local

# Block unwanted sites (bonus tip)
0.0.0.0         ads.example.com
0.0.0.0         tracking.example.com
```

### Best Practices for Domain Names

#### Recommended TLDs for Development
- ✅ `.local` - Traditional choice, works everywhere
- ✅ `.test` - RFC 6761 reserved for testing
- ✅ `.dev` - Reserved by Google, requires HTTPS
- ✅ `.localhost` - RFC 6761 reserved for localhost
- ❌ `.com`, `.org`, `.net` - Avoid real TLDs

#### Naming Conventions
```bash
# Service-based naming
api.local           # API server
frontend.local      # Frontend application  
admin.local         # Admin panel
db.local           # Database

# Environment-based naming
myapp.dev          # Development
myapp.staging      # Staging
myapp.test         # Testing

# Project-based naming
jenkins.local      # Jenkins CI/CD
grafana.local      # Monitoring
vault.local        # Secrets management
```

## 🔧 Method 2: Local DNS Server (Advanced)

For more complex setups, you can run a local DNS server.

### Using dnsmasq (macOS/Linux)

#### Install dnsmasq
```bash
# macOS with Homebrew
brew install dnsmasq

# Ubuntu/Debian
sudo apt-get install dnsmasq

# CentOS/RHEL
sudo yum install dnsmasq
```

#### Configure dnsmasq
```bash
# Create config directory
sudo mkdir -p /etc/dnsmasq.d

# Create local development config
sudo tee /etc/dnsmasq.d/local-dev.conf << EOF
# Route all .local domains to localhost
address=/local/127.0.0.1

# Route all .test domains to test server
address=/test/192.168.1.100

# Specific domain routing
address=/jenkins.local/192.168.201.12
address=/api.local/192.168.201.11
EOF

# Start dnsmasq
sudo brew services start dnsmasq  # macOS
sudo systemctl start dnsmasq      # Linux
```

#### Configure System DNS
```bash
# macOS: Add to System Preferences > Network > Advanced > DNS
# Or use command line:
sudo mkdir -p /etc/resolver
sudo tee /etc/resolver/local << EOF
nameserver 127.0.0.1
port 53
EOF
```

### Using Docker DNS (Docker Desktop)

```yaml
# docker-compose.yml
version: '3.8'
services:
  nginx:
    image: nginx
    ports:
      - "80:80"
      - "443:443"
    networks:
      - app-network

networks:
  app-network:
    driver: bridge
    
# Access via: http://nginx_container_name.docker.internal
```

## 🔧 Method 3: Development Tools Integration

### Laravel Valet (macOS)
```bash
# Install Laravel Valet
composer global require laravel/valet
valet install

# Park a directory (all subdirs become domains)
cd ~/Sites
valet park

# Now ~/Sites/myproject is accessible at myproject.test
```

### XAMPP/MAMP Virtual Hosts
```apache
# In httpd-vhosts.conf
<VirtualHost *:80>
    ServerName myapp.local
    DocumentRoot "/path/to/myapp"
    <Directory "/path/to/myapp">
        AllowOverride All
        Require local
    </Directory>
</VirtualHost>
```

### Docker with Traefik
```yaml
# docker-compose.yml with Traefik
version: '3.8'
services:
  traefik:
    image: traefik:v2.5
    command:
      - --api.insecure=true
      - --providers.docker=true
      - --entrypoints.web.address=:80
    ports:
      - "80:80"
      - "8080:8080"
    volumes:
      - /var/run/docker.sock:/var/run/docker.sock

  app:
    image: nginx
    labels:
      - "traefik.http.routers.app.rule=Host(`app.local`)"
```

## 🧪 Testing Local Domains

### Command Line Testing
```bash
# Test DNS resolution
nslookup jenkins.local
dig jenkins.local

# Test HTTP connectivity
curl -I http://jenkins.local
curl -I https://jenkins.local -k

# Test with specific IP
curl -H "Host: jenkins.local" http://192.168.201.12

# Trace network path
traceroute jenkins.local
```

### Browser Testing
```bash
# Open in default browser
open http://jenkins.local      # macOS
xdg-open http://jenkins.local  # Linux
start http://jenkins.local     # Windows
```

### Network Debugging
```bash
# Check hosts file
cat /etc/hosts | grep local

# Flush DNS cache
sudo dscacheutil -flushcache           # macOS
sudo systemctl restart systemd-resolved # Linux
ipconfig /flushdns                     # Windows

# Check active network connections
netstat -an | grep :80
lsof -i :80
```

## 🔒 SSL/HTTPS with Local Domains

### Self-Signed Certificates
```bash
# Generate self-signed certificate for local domain
openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout jenkins.local.key \
  -out jenkins.local.crt \
  -subj "/CN=jenkins.local"

# Generate with multiple domains
openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout multi.key -out multi.crt \
  -config <(cat <<EOF
[req]
distinguished_name = req_distinguished_name
req_extensions = v3_req
[req_distinguished_name]
[v3_req]
subjectAltName = @alt_names
[alt_names]
DNS.1 = jenkins.local
DNS.2 = api.local
DNS.3 = *.local
EOF
)
```

### Local Certificate Authority (mkcert)
```bash
# Install mkcert
brew install mkcert              # macOS
sudo apt install libnss3-tools  # Linux
choco install mkcert             # Windows

# Create local CA
mkcert -install

# Generate certificates
mkcert jenkins.local api.local "*.local"

# Certificates are automatically trusted!
```

## 🛠️ Automation and Scripting

### Bash Script for Domain Management
```bash
#!/bin/bash
# domain-manager.sh

HOSTS_FILE="/etc/hosts"
BACKUP_FILE="/etc/hosts.backup"

add_domain() {
    local ip=$1
    local domain=$2
    
    # Backup hosts file
    sudo cp $HOSTS_FILE $BACKUP_FILE
    
    # Check if domain exists
    if grep -q "$domain" $HOSTS_FILE; then
        echo "Domain $domain already exists"
        return 1
    fi
    
    # Add domain
    echo "$ip $domain" | sudo tee -a $HOSTS_FILE
    echo "Added: $ip $domain"
}

remove_domain() {
    local domain=$1
    sudo cp $HOSTS_FILE $BACKUP_FILE
    sudo sed -i '' "/$domain/d" $HOSTS_FILE
    echo "Removed: $domain"
}

list_domains() {
    echo "Local domains in $HOSTS_FILE:"
    grep -E "\.(local|test|dev)$" $HOSTS_FILE
}

case $1 in
    add)    add_domain $2 $3 ;;
    remove) remove_domain $2 ;;
    list)   list_domains ;;
    *)      echo "Usage: $0 {add|remove|list} [ip] [domain]" ;;
esac
```

### Usage Examples
```bash
chmod +x domain-manager.sh

# Add domains
./domain-manager.sh add 127.0.0.1 myapp.local
./domain-manager.sh add 192.168.201.12 jenkins.local

# List all local domains
./domain-manager.sh list

# Remove domain
./domain-manager.sh remove myapp.local
```

### Ansible Playbook for Domain Management
```yaml
---
- name: Manage local domains
  hosts: localhost
  become: yes
  vars:
    local_domains:
      - { ip: "192.168.201.12", domain: "jenkins.local" }
      - { ip: "192.168.201.11", domain: "api.local" }
      - { ip: "127.0.0.1", domain: "myapp.local" }
  
  tasks:
    - name: Backup hosts file
      copy:
        src: /etc/hosts
        dest: /etc/hosts.backup
        remote_src: yes
    
    - name: Add local domains to hosts file
      lineinfile:
        path: /etc/hosts
        line: "{{ item.ip }} {{ item.domain }}"
        state: present
      loop: "{{ local_domains }}"
```

## 📱 Mobile Device Testing

### iOS/Android Testing
```bash
# Find your computer's IP address
ifconfig | grep "inet 192"  # Usually 192.168.x.x

# Set up proxy or use Charles/Fiddler
# Configure device to use your computer as HTTP proxy
# Add domains to proxy's hosts file
```

### Network Sharing
```bash
# Share your local development server
# Use ngrok for external access
ngrok http 80 --host-header=jenkins.local

# Use local tunnel
ssh -R 80:localhost:80 user@yourserver.com
```

## 🚨 Troubleshooting

### Common Issues

#### Domain Not Resolving
```bash
# Check hosts file syntax
sudo cat /etc/hosts

# Ensure no typos in domain name
# Check for Windows line endings on Unix systems
# Verify IP address is correct
```

#### Browser Cache Issues
```bash
# Clear browser DNS cache
# Chrome: chrome://net-internals/#dns
# Firefox: about:networking#dns

# Try incognito/private mode
# Restart browser completely
```

#### Permission Issues
```bash
# Ensure proper permissions on hosts file
ls -la /etc/hosts
# Should be: -rw-r--r-- root root

# Fix permissions if needed
sudo chmod 644 /etc/hosts
sudo chown root:root /etc/hosts
```

#### DNS Conflicts
```bash
# Check system DNS settings
cat /etc/resolv.conf    # Linux
scutil --dns            # macOS

# Disable IPv6 if causing issues
# Add to /etc/hosts: ::1 jenkins.local
```

## 🔄 Cleanup and Maintenance

### Regular Maintenance
```bash
# Remove old/unused domains
sudo nano /etc/hosts

# Backup before major changes
sudo cp /etc/hosts /etc/hosts.$(date +%Y%m%d)

# Clean up old backups
sudo find /etc -name "hosts.*" -mtime +30 -delete
```

### Project-Based Management
```bash
# Create project-specific hosts entries
# myproject.hosts
192.168.201.10 frontend.myproject.local
192.168.201.11 api.myproject.local
192.168.201.12 admin.myproject.local

# Activate for project
cat myproject.hosts | sudo tee -a /etc/hosts

# Deactivate after project
sudo sed -i '/myproject\.local/d' /etc/hosts
```

## 🎯 Best Practices Summary

### ✅ Do's
- Use `.local`, `.test`, `.dev`, or `.localhost` TLDs
- Keep consistent naming conventions
- Document your domain mappings
- Backup hosts file before changes
- Use automation for team consistency
- Clean up unused domains regularly

### ❌ Don'ts
- Don't use real TLDs (.com, .org, .net)
- Don't forget to remove test domains
- Don't share hosts file changes in version control
- Don't use spaces in domain names
- Don't point real domains to localhost

## 📚 Additional Resources

### Tools and Utilities
- **mkcert**: Local certificate authority
- **dnsmasq**: Local DNS server
- **ngrok**: Secure tunnels to localhost
- **Laravel Valet**: macOS development environment
- **Traefik**: Modern reverse proxy with Docker

### Documentation Links
- RFC 6761: Special-Use Domain Names
- MDN: Using HTTPS for local development
- Docker networking documentation
- Nginx virtual host configuration

---

**Created for**: Jenkins Local Development Setup  
**Domain Used**: jenkins.local → 192.168.201.12  
**SSL**: Self-signed certificate generated  
**Access Method**: /etc/hosts file modification
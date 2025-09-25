# Dependencies Installation Guide

This project now includes modular dependency installation playbooks for different operating systems.

## Available Playbooks

### 1. Rocky Linux Specific (`install-dependencies-rocky.yml`)

**Purpose**: Optimized dependency installation specifically for Rocky Linux systems.

**Features**:
- ✅ **Rocky Linux Validation**: Ensures playbook only runs on Rocky Linux
- ✅ **Version Detection**: Supports Rocky Linux 8 and 9+  
- ✅ **Complete Package Set**: Installs all required dependencies
- ✅ **Verification**: Validates all installations
- ✅ **System Information**: Displays comprehensive system details

**Installed Components**:
```yaml
# Core packages
- python3-pip
- python3-devel  
- python3-cryptography
- openssl-devel
- libffi-devel

# Build tools  
- rust
- cargo

# System utilities
- openssl
- curl
- wget  
- tar
- unzip

# Repository
- epel-release
```

**Usage**:
```bash
# Direct execution (Rocky Linux only)
make install-rocky-deps

# As part of general preparation  
make prepare-external-server
```

**Sample Output**:
```
✅ Rocky Linux Dependencies Installation Complete!

📋 Installed Components:
• Python cryptography library (36.0.1)
• Development tools and headers
• OpenSSL and security libraries  
• Build tools (rust, cargo)
• System utilities (curl, wget, tar, unzip)

🖥️ System Information:
• Hostname: rocky01-gyp01
• OS: Rocky 9.6
• Architecture: aarch64
• Python: 3.9.21
• OpenSSL: OpenSSL 3.2.2 4 Jun 2024
• SELinux: Enforcing

🚀 Ready for:
• SSL certificate generation
• Nginx installation and configuration
• Ansible crypto operations
```

### 2. Generic Multi-OS (`prepare-external-server.yml`)

**Purpose**: Universal dependency installer that detects OS and uses appropriate methods.

**Supported Operating Systems**:
- Rocky Linux (uses specific playbook)
- RHEL/CentOS 8+
- RHEL/CentOS 7
- Debian/Ubuntu

**Features**:
- 🔍 **OS Detection**: Automatically detects operating system
- 📦 **Package Manager**: Uses correct package manager (dnf/yum/apt)
- 🔄 **Fallback Support**: pip installation as fallback
- 📊 **Universal Verification**: Works across all platforms

## Make Commands

### Rocky Linux Specific
```bash
# Install dependencies only for Rocky Linux
make install-rocky-deps
```

### General Purpose  
```bash
# Install dependencies for any supported OS
make prepare-external-server

# Test server connectivity first
make test-external-connection

# Full deployment workflow
make deploy-external-full
```

## Integration with Deployment

The dependency installation is automatically integrated into the full deployment process:

```bash
# Full deployment sequence:
make deploy-external-full
# 1. prepare-external-server (includes OS-specific deps)
# 2. deploy-external-ssl  
# 3. deploy-external-nginx
```

## Advanced Usage

### Environment-Specific Installation
```bash
# Target specific host group
ansible-playbook -i inventory playbooks/install-dependencies-rocky.yml --limit rocky_servers

# Use with different credentials
ansible-playbook -i inventory playbooks/install-dependencies-rocky.yml --ask-pass --ask-become-pass
```

### Custom Variables
```bash
# Override package lists (in group_vars or host_vars)
rocky_base_packages:
  - python3-pip
  - python3-devel
  - custom-package
```

## Verification

After running any dependencies installation:

```bash
# Check installed components
ansible -i inventory external_test -m shell -a 'python3 -c "import cryptography; print(cryptography.__version__)"' --ask-pass

# Verify OpenSSL
ansible -i inventory external_test -m shell -a 'openssl version' --ask-pass

# Check SELinux status (Rocky Linux)
ansible -i inventory external_test -m shell -a 'getenforce' --ask-pass
```

## Troubleshooting

### Common Issues

1. **Package Installation Fails**:
   ```bash
   # Check if EPEL repository is available
   ansible -i inventory external_test -m shell -a 'dnf repolist' --ask-pass
   ```

2. **Cryptography Import Error**:
   ```bash
   # Fallback to pip installation
   ansible -i inventory external_test -m pip -a 'name=cryptography>=3.3 executable=pip3' --ask-pass
   ```

3. **SELinux Issues**:
   ```bash
   # Check SELinux status and policies
   ansible -i inventory external_test -m shell -a 'sestatus' --ask-pass
   ```

## Benefits of Modular Approach

✅ **OS-Specific Optimization**: Each OS gets tailored package installation  
✅ **Maintainable Code**: Separate concerns for different operating systems  
✅ **Comprehensive Validation**: OS-specific verification and reporting  
✅ **Flexible Deployment**: Can run individual components or full workflow  
✅ **Better Error Handling**: Specific error messages for each OS type  
✅ **Enhanced Reporting**: Detailed system information display  

This modular approach ensures reliable dependency installation across different environments while maintaining code clarity and reusability.
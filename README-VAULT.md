# Ansible Vault Usage for Vagrant

This project uses Ansible Vault to securely store Vagrant credentials.

## Vault Configuration

### Credentials
- **User**: vagrant
- **SSH Password**: vagrant 
- **Sudo Password**: vagrant
- **Vault Password**: vagrant

### Files
- `.vault-password-file` - Contains the vault password (ignored by git)
- `group_vars/vagrant_vault.yml` - Encrypted vault file with Vagrant credentials

## Make Commands

### Vault Management
```bash
# View encrypted credentials
make vault-view

# Edit encrypted credentials  
make vault-edit

# Temporarily decrypt vault files
make vault-decrypt

# Re-encrypt vault files after editing
make vault-encrypt

# Test connection to Vagrant hosts
make test-vagrant-connection
```

### Deployment Commands (now using vault)
```bash
# Install Jenkins on node01
make install-jenkins

# Setup reverse proxy on node02
make setup-reverse-proxy

# Setup SSL certificates
make setup-ssl-selfsigned

# Install SonarQube on node03
make install-sonarqube

# Setup SonarQube reverse proxy
make setup-sonar-proxy
```

## Manual Ansible Commands

If you need to run ansible commands manually:

```bash
# Run playbooks with vault
ansible-playbook -i inventory playbooks/install-jenkins.yml --vault-password-file .vault-password-file

# Test connectivity
ansible -i inventory vagrant -m ping --vault-password-file .vault-password-file

# Run ad-hoc commands
ansible -i inventory vagrant -a "uptime" --vault-password-file .vault-password-file
```

## Security Notes

- The `.vault-password-file` is excluded from git for security
- Vault files are encrypted at rest
- All Vagrant commands now use vault instead of interactive passwords
- The vault password is "vagrant" for development convenience

## Troubleshooting

If you get vault-related errors:

1. Ensure `.vault-password-file` exists and contains "vagrant"
2. Check that `group_vars/vagrant_vault.yml` is encrypted
3. Verify ansible.cfg points to the correct vault password file
4. Test vault decryption with `make vault-view`
# Troubleshooting Guide - Nginx Reverse Proxy Role

## 🔧 Common Issues and Solutions

### 1. Ansible Version Mismatch Error

**Error Message:**
```
Ansible CLI (2.18.1) and python module (2.19.2) versions do not match. 
This indicates a broken execution environment.
```

**Cause:** Multiple Ansible installations or mixed package sources (pip, conda, system packages).

**Solutions:**

#### Quick Fix
```bash
make diagnose      # Check current environment
make ansible-fix   # Auto-fix version issues
```

#### Manual Fix
```bash
# Uninstall all ansible packages
pip uninstall ansible ansible-core ansible-lint

# Reinstall with consistent versions
pip install ansible-core ansible-lint

# Verify fix
ansible --version
ansible-lint --version
```

#### Conda Environment Fix
```bash
# If using conda/anaconda
conda uninstall ansible ansible-core ansible-lint
conda install ansible

# Or use conda-forge
conda install -c conda-forge ansible ansible-lint
```

### 2. Permission Errors

**Error:** Permission denied when running tests

**Solution:**
```bash
# Make sure test files are executable
chmod +x run_tests.sh

# Check file permissions
make info
```

### 3. Docker Issues (Molecule Testing)

**Error:** Container fails to start or initialize

**Solutions:**
```bash
# Check Docker status
docker --version
docker info

# Clean up Docker
make molecule-reset

# Alternative: Use local testing instead
make test-basic
make test-comprehensive
```

### 4. Missing Dependencies

**Error:** Command not found or import errors

**Solutions:**
```bash
# Check what's installed
make check-deps

# Install missing tools
make dev-setup

# Diagnose environment
make diagnose
```

### 5. Template Rendering Issues

**Error:** Jinja2 template errors or undefined variables

**Solutions:**
```bash
# Check template with verbose output
make test-verbose

# Validate specific configuration
make test-custom BACKEND=your-backend.com

# Check default variables
make show-config
```

## 🛠️ Diagnostic Commands

### Environment Diagnosis
```bash
make diagnose          # Complete environment check
make check-deps        # Check required dependencies
make info             # Role information
```

### Testing Issues
```bash
make test-verbose     # Detailed test output
make validate         # Quick validation
make syntax          # YAML syntax check
```

### Reset and Cleanup
```bash
make clean           # Clean temporary files
make molecule-reset  # Reset container environment
make ansible-fix     # Fix Ansible environment
```

## 📋 Verification Steps

### 1. Basic Environment Check
```bash
# These should all work without errors
ansible --version
ansible-lint --version
python3 --version
make --version
```

### 2. Role Structure Validation
```bash
# Check role files
make info

# Verify YAML syntax
make syntax

# Quick test
make test-basic
```

### 3. Full Testing
```bash
# Complete test suite
make test

# If that fails, try individual tests
make test-basic
make test-comprehensive
make lint
```

## 🚨 Known Issues

### macOS with Anaconda
- **Issue:** Version mismatch between CLI and Python module
- **Solution:** Use `make ansible-fix` or install via conda
- **Alternative:** Use local testing instead of molecule

### Container Testing on macOS
- **Issue:** Docker container initialization problems
- **Solution:** Focus on local testing which provides equivalent validation
- **Command:** Use `make test-basic` and `make test-comprehensive`

### Python Environment Conflicts
- **Issue:** Multiple Python environments (system, conda, virtualenv)
- **Solution:** Use consistent environment or create dedicated virtualenv
- **Check:** Run `make diagnose` to identify conflicts

## 🎯 Best Practices

### 1. Environment Setup
- Use a single package manager (either pip or conda, not both)
- Consider using virtual environments for isolation
- Keep Ansible versions consistent across tools

### 2. Development Workflow
- Run `make check-deps` before starting work
- Use `make diagnose` if you encounter issues
- Prefer local testing for daily development

### 3. Troubleshooting Steps
1. Run `make diagnose` first
2. Check environment with `make check-deps`
3. Try `make ansible-fix` for version issues
4. Use `make test-verbose` for detailed debugging
5. Fall back to individual commands if make targets fail

## 📞 Getting Help

### Quick Commands for Support
```bash
# Environment information
make diagnose

# Current status
make check-deps
make info

# Test results
make test-verbose 2>&1 | head -20
```

### Common Error Patterns

| Error Type | Command to Diagnose | Solution |
|------------|-------------------|----------|
| Version mismatch | `make diagnose` | `make ansible-fix` |
| Missing command | `make check-deps` | `make dev-setup` |
| Template error | `make test-verbose` | Check variable definitions |
| Container issue | `docker info` | `make molecule-reset` |
| Permission error | `ls -la` | Check file permissions |

## 💡 Pro Tips

1. **Use `make help`** - Always start here to see available commands
2. **Run `make diagnose`** - When something isn't working
3. **Prefer local testing** - Faster and more reliable than containers
4. **Keep it simple** - Use `make test` for comprehensive validation
5. **Document issues** - Add new problems and solutions to this guide

## 🔄 Recovery Commands

If everything breaks:
```bash
# Nuclear option - reset everything
make clean
make ansible-fix
make dev-setup
make check-deps
make test
```

## ✅ Verification Checklist

After fixing issues, verify:
- [ ] `ansible --version` works without errors
- [ ] `ansible-lint --version` shows version
- [ ] `make check-deps` shows all tools available
- [ ] `make test-basic` passes
- [ ] `make lint` passes
- [ ] `make test` completes successfully

---

**Remember:** The Makefile approach makes troubleshooting much easier than complex bash scripts. When in doubt, run `make help` to see all available diagnostic commands!
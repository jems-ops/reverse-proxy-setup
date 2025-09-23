# Browser Testing Guide - HTTP to HTTPS Redirect Validation

## 🌐 Overview

The nginx reverse proxy role now includes comprehensive browser testing capabilities to validate HTTP to HTTPS redirect behavior. This ensures that the proxy correctly redirects HTTP traffic to HTTPS and properly handles SSL termination.

## 🎯 What Gets Tested

### 1. **HTTP Redirect Configuration**
- Verifies that HTTP requests return a 301 redirect to HTTPS
- Validates the `return 301 https://$host$request_uri` directive

### 2. **HTTPS SSL Termination**
- Tests SSL certificate configuration
- Validates HTTPS server block setup
- Confirms SSL cipher and protocol settings

### 3. **Backend Proxy Configuration**
- Verifies backend server proxy settings
- Tests `proxy_pass` directive configuration
- Validates proxy headers (X-Forwarded-For, X-Real-IP, etc.)

## 🚀 Available Commands

### Quick Testing
```bash
# Generate browser test setup
make test-browser

# Generate tests and open HTML test page
make test-browser-open

# Run curl-based redirect tests
make test-curl
```

### Complete Testing
```bash
# Full test suite (includes browser tests)
make test
```

## 📋 Generated Test Files

When you run browser tests, the following files are created:

| File | Purpose | Location |
|------|---------|----------|
| **nginx_browser_test.conf** | Test nginx configuration | `/tmp/nginx_browser_test.conf` |
| **browser_test_commands.sh** | Curl test scripts | `/tmp/browser_test_commands.sh` |
| **nginx_browser_test.html** | Visual browser test page | `/tmp/nginx_browser_test.html` |

## 🧪 Test Scenarios

### Scenario 1: Default Configuration
```yaml
HTTP Port: 8080 → Redirect to HTTPS
HTTPS Port: 8443 → SSL termination
Backend: https://httpbin.org:80
```

### Scenario 2: Custom Configuration
You can test with custom variables:
```bash
# Modify test_browser.yml to use your settings
nginx_reverse_proxy_backend_host: "your-api.com"
nginx_reverse_proxy_backend_port: 3000
nginx_reverse_proxy_backend_protocol: "http"
```

## 🌍 Browser Testing Methods

### 1. **Visual Browser Testing**
```bash
# Open HTML test page
make test-browser-open
```

**Test Steps:**
1. Click on test links in the browser
2. Verify HTTP redirects to HTTPS
3. Accept self-signed certificate warning
4. Confirm backend content is displayed

### 2. **Command Line Testing**
```bash
# Run automated curl tests
make test-curl
```

**Tests Performed:**
- HTTP redirect response check
- HTTPS SSL connection test
- Full redirect chain validation

### 3. **Manual Curl Testing**
```bash
# Test HTTP redirect
curl -I http://localhost:8080

# Test HTTPS connection
curl -k -I https://localhost:8443

# Test redirect chain
curl -L -k http://localhost:8080
```

## 📊 Expected Results

### ✅ **Successful Test Results**

#### HTTP Redirect Test
```http
HTTP/1.1 301 Moved Permanently
Location: https://localhost:8443/
```

#### HTTPS Connection Test
```http
HTTP/1.1 200 OK
Content-Type: application/json
Server: nginx/1.x.x
```

#### Browser Behavior
1. Navigate to `http://localhost:8080`
2. Automatic redirect to `https://localhost:8443`
3. Certificate warning (self-signed certificate)
4. After accepting: Backend content displayed

### ❌ **When Tests Fail**

**Common Issues:**
- **Connection refused**: Nginx not running
- **No redirect**: Missing redirect configuration
- **SSL errors**: Certificate or SSL configuration issues
- **Backend errors**: Upstream server unreachable

## 🔧 Setting Up Real Testing

### 1. **Install and Configure Nginx**
```bash
# Install nginx (macOS)
brew install nginx

# Or on Linux
sudo apt-get install nginx
# sudo yum install nginx
```

### 2. **Deploy Test Configuration**
```bash
# Generate test config
make test-browser

# Copy to nginx configuration directory
sudo cp /tmp/nginx_browser_test.conf /etc/nginx/sites-available/test-proxy
sudo ln -s /etc/nginx/sites-available/test-proxy /etc/nginx/sites-enabled/

# Test configuration
sudo nginx -t

# Start/restart nginx
sudo systemctl restart nginx
# or on macOS: sudo brew services restart nginx
```

### 3. **Generate SSL Certificates**
```bash
# Create certificate directory
sudo mkdir -p /etc/nginx/tls

# Generate self-signed certificate
sudo openssl req -x509 -nodes -days 365 \
  -newkey rsa:2048 \
  -keyout /etc/nginx/tls/selfsigned.key \
  -out /etc/nginx/tls/selfsigned.crt \
  -subj "/C=US/ST=Test/L=Test/O=Test/OU=Test/CN=localhost"

# Generate DH parameters
sudo openssl dhparam -out /etc/nginx/tls/dhparam.pem 2048
```

### 4. **Run Live Tests**
```bash
# Test the live configuration
make test-curl

# Or open browser test page
make test-browser-open
```

## 📱 HTML Test Page Features

The generated HTML test page includes:

### 📋 **Test Configuration Display**
- Shows current HTTP/HTTPS ports
- Displays backend configuration
- Lists server name settings

### 🧪 **Interactive Test Links**
- Clickable HTTP redirect test link
- Direct HTTPS access link
- Expected behavior descriptions

### 🔧 **Command Examples**
- Copy-paste curl commands
- Nginx configuration validation
- Setup instructions

### ✅ **Expected Results Guide**
- Visual indicators for test outcomes
- Troubleshooting tips
- Success criteria explanations

## 🎯 Integration with Main Tests

Browser testing is now integrated into the main test suite:

```bash
make test  # Includes browser configuration validation
```

**Test Sequence:**
1. ✅ YAML syntax validation
2. ✅ Ansible lint checks  
3. ✅ Basic template rendering
4. ✅ Comprehensive functionality tests
5. ✅ **Browser redirect configuration** ← New!
6. ✅ Molecule syntax validation

## 🔍 Troubleshooting

### **Issue: Connection Refused**
```
curl: (7) Failed to connect to localhost port 8080: Connection refused
```
**Solution:** Nginx is not running. Start nginx with test configuration.

### **Issue: No Redirect**
```
HTTP/1.1 200 OK (instead of 301)
```
**Solution:** Check nginx configuration for `return 301` directive.

### **Issue: SSL Certificate Error**
```
SSL: certificate verify failed
```
**Solution:** Use `-k` flag with curl, or accept certificate in browser.

### **Issue: Backend Unreachable**
```
502 Bad Gateway
```
**Solution:** Check backend server availability and configuration.

## 💡 Pro Tips

### 1. **Development Workflow**
```bash
# Quick validation during development
make test-browser

# Full live testing when ready
make test-browser-open  # Visual testing
make test-curl          # Command line validation
```

### 2. **CI/CD Integration**
```bash
# In CI pipelines, use configuration validation
make test  # Includes browser config validation
```

### 3. **Custom Testing**
Edit `test_browser.yml` to test with your specific:
- Backend servers
- Custom ports  
- Different SSL configurations
- Specific server names

## 📚 Additional Resources

- **Main Testing Guide**: `TESTING.md`
- **Makefile Commands**: `MAKEFILE_GUIDE.md`  
- **Troubleshooting**: `TROUBLESHOOTING.md`
- **Role Documentation**: `README.md`

---

## 🎉 Summary

The browser testing feature provides comprehensive validation of HTTP to HTTPS redirect functionality:

**✅ Configuration Validation**: Ensures nginx config is correct  
**✅ Visual Testing**: Interactive HTML test page  
**✅ Command Line Testing**: Automated curl-based validation  
**✅ Integration**: Built into main test suite  
**✅ Documentation**: Complete setup and troubleshooting guides

**Use `make test-browser-open` to get started with visual testing!** 🌐
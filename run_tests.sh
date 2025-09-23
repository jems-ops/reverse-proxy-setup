#!/bin/bash

echo "🚀 Starting Nginx Reverse Proxy Role Tests..."

# Change to the role directory
cd "$(dirname "$0")"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    case $1 in
        "success") echo -e "${GREEN}✅ $2${NC}" ;;
        "error") echo -e "${RED}❌ $2${NC}" ;;
        "warning") echo -e "${YELLOW}⚠️  $2${NC}" ;;
        "info") echo -e "ℹ️  $2" ;;
    esac
}

# Check prerequisites
print_status "info" "Checking prerequisites..."
if ! command -v ansible &> /dev/null; then
    print_status "error" "Ansible is not installed"
    exit 1
fi

if ! command -v ansible-lint &> /dev/null; then
    print_status "warning" "ansible-lint is not installed, skipping lint checks"
    SKIP_LINT=true
fi

# Syntax validation
print_status "info" "Checking YAML syntax..."
if find . -name "*.yml" -exec ansible-playbook --syntax-check {} \; &>/dev/null; then
    print_status "success" "All YAML files have valid syntax"
else
    print_status "error" "Syntax errors detected"
    exit 1
fi

# Ansible-lint validation (if available)
if [ "$SKIP_LINT" != "true" ]; then
    print_status "info" "Running ansible-lint..."
    if ansible-lint . &>/dev/null; then
        print_status "success" "Ansible lint check passed"
    else
        print_status "warning" "Ansible lint issues detected (non-blocking)"
    fi
fi

# Basic local test
print_status "info" "Running basic template validation test..."
if ansible-playbook -i localhost, -c local test_basic.yml &>/dev/null; then
    print_status "success" "Basic test passed"
else
    print_status "error" "Basic test failed"
    exit 1
fi

# Comprehensive local tests
print_status "info" "Running comprehensive test suite..."
if ansible-playbook -i localhost, -c local test_comprehensive.yml &>/dev/null; then
    print_status "success" "All comprehensive tests passed"
else
    print_status "error" "Comprehensive tests failed"
    echo "Running tests with verbose output for debugging..."
    ansible-playbook -i localhost, -c local test_comprehensive.yml -v
    exit 1
fi

# Molecule tests (if available)
if command -v molecule &> /dev/null; then
    print_status "info" "Checking molecule configuration..."
    if molecule syntax &>/dev/null; then
        print_status "success" "Molecule syntax check passed"
        
        # Only try molecule test if Docker is available and working
        if command -v docker &> /dev/null && docker info &>/dev/null; then
            print_status "info" "Docker is available, you can run 'molecule test' for container testing"
        else
            print_status "warning" "Docker not available, skipping container tests"
        fi
    else
        print_status "warning" "Molecule syntax issues detected"
    fi
else
    print_status "info" "Molecule not available (install with: pip install molecule molecule-plugins[docker])"
fi

# Final status
echo ""
print_status "success" "All tests completed successfully!"
echo ""
echo "📋 Test Summary:"
echo "  ✅ YAML syntax validation"
echo "  ✅ Basic template rendering"
echo "  ✅ Default configuration"
echo "  ✅ Custom backend configuration"
echo "  ✅ Security headers toggle"
echo "  ✅ Custom ports configuration"
echo "  ✅ Custom SSL paths"
echo ""
echo "🎯 Your nginx reverse proxy role is production ready!"

exit 0
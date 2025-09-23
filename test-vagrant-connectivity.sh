#!/bin/bash

# Vagrant Connectivity Test Script
# Tests network connectivity and port accessibility for Jenkins deployment

echo "🔍 Testing Vagrant Server Connectivity"
echo "======================================"
echo

# Test basic network connectivity
echo "📡 Testing basic network connectivity..."
for ip in 192.168.201.11 192.168.201.12; do
    echo -n "  $ip: "
    if ping -c 1 -W 1000 $ip >/dev/null 2>&1; then
        echo "✅ Reachable"
    else
        echo "❌ Unreachable"
    fi
done
echo

# Test SSH port (22)
echo "🔐 Testing SSH port accessibility..."
for ip in 192.168.201.11 192.168.201.12; do
    echo -n "  $ip:22 (SSH): "
    if nc -z -w 3 $ip 22 2>/dev/null; then
        echo "✅ Open"
    else
        echo "❌ Closed/Filtered"
    fi
done
echo

# Test other important ports
echo "🌐 Testing application ports..."
echo -n "  192.168.201.11:8080 (Jenkins): "
if nc -z -w 3 192.168.201.11 8080 2>/dev/null; then
    echo "✅ Open"
else
    echo "❌ Closed/Filtered"
fi

echo -n "  192.168.201.12:80 (HTTP): "
if nc -z -w 3 192.168.201.12 80 2>/dev/null; then
    echo "✅ Open"
else
    echo "❌ Closed/Filtered"
fi

echo -n "  192.168.201.12:443 (HTTPS): "
if nc -z -w 3 192.168.201.12 443 2>/dev/null; then
    echo "✅ Open"
else
    echo "❌ Closed/Filtered"
fi
echo

# SSH connection test
echo "🔑 Testing SSH authentication..."
for ip in 192.168.201.11 192.168.201.12; do
    node_name=$([ "$ip" = "192.168.201.11" ] && echo "node01" || echo "node02")
    echo -n "  $node_name ($ip): "
    
    # Try SSH with timeout
    if timeout 5 sshpass -p vagrant ssh -o StrictHostKeyChecking=no -o ConnectTimeout=3 vagrant@$ip 'echo "SSH OK"' 2>/dev/null | grep -q "SSH OK"; then
        echo "✅ SSH authentication successful"
    else
        echo "❌ SSH authentication failed"
    fi
done
echo

# Vagrant status check
echo "📦 Checking Vagrant status..."
if command -v vagrant >/dev/null 2>&1; then
    echo "Vagrant command available. Current status:"
    vagrant status 2>/dev/null || echo "❌ No Vagrantfile found or error reading status"
else
    echo "❌ Vagrant command not found"
fi
echo

echo "🔧 Troubleshooting Suggestions:"
echo "================================"

if ! ping -c 1 -W 1000 192.168.201.11 >/dev/null 2>&1; then
    echo "❌ Network connectivity issue detected:"
    echo "   • Check if Vagrant VMs are running: vagrant status"
    echo "   • Start VMs if stopped: vagrant up"
    echo "   • Check VM network configuration"
    echo "   • Verify network adapter settings in Vagrant"
fi

if ! nc -z -w 3 192.168.201.11 22 2>/dev/null; then
    echo "❌ SSH port access issue detected:"
    echo "   • SSH service may not be running on VMs"
    echo "   • Firewall may be blocking SSH (port 22)"
    echo "   • Try accessing VMs via vagrant ssh node01/node02"
    echo "   • Check sshd service: vagrant ssh node01 -c 'sudo systemctl status sshd'"
fi

echo
echo "🚀 Quick fixes to try:"
echo "====================="
echo "1. Restart Vagrant VMs:"
echo "   vagrant reload"
echo
echo "2. Access VMs directly and enable SSH:"
echo "   vagrant ssh node01"
echo "   sudo systemctl enable sshd"
echo "   sudo systemctl start sshd"
echo "   sudo ufw allow ssh"
echo
echo "3. Test manual SSH connection:"
echo "   ssh -o StrictHostKeyChecking=no vagrant@192.168.201.11"
echo "   ssh -o StrictHostKeyChecking=no vagrant@192.168.201.12"
echo
echo "4. Check VM network configuration:"
echo "   vagrant ssh node01 -c 'ip addr show'"
echo "   vagrant ssh node02 -c 'ip addr show'"
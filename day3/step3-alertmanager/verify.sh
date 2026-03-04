#!/bin/bash

# Verification script for Step 3: Alertmanager

echo "=== Verifying Alertmanager Setup ==="
echo ""

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if Prometheus container is running
echo "1. Checking if Prometheus container is running..."
if docker ps | grep -q "prometheus"; then
    echo -e "${GREEN}✓${NC} Prometheus container is running"
else
    echo -e "${RED}✗${NC} Prometheus container is NOT running"
    exit 1
fi
echo ""

# Check if Alertmanager container is running
echo "2. Checking if Alertmanager container is running..."
if docker ps | grep -q "alertmanager"; then
    echo -e "${GREEN}✓${NC} Alertmanager container is running"
else
    echo -e "${RED}✗${NC} Alertmanager container is NOT running"
    echo "   Run: docker compose up -d"
    exit 1
fi
echo ""

# Check Alertmanager health
echo "3. Checking Alertmanager health..."
if curl -s http://localhost:9093/-/healthy > /dev/null 2>&1; then
    echo -e "${GREEN}✓${NC} Alertmanager is healthy"
else
    echo -e "${RED}✗${NC} Alertmanager is not responding"
    echo "   Check logs: docker compose logs alertmanager"
    exit 1
fi
echo ""

# Check Alertmanager readiness
echo "4. Checking Alertmanager readiness..."
if curl -s http://localhost:9093/-/ready > /dev/null 2>&1; then
    echo -e "${GREEN}✓${NC} Alertmanager is ready"
else
    echo -e "${RED}✗${NC} Alertmanager is not ready"
    exit 1
fi
echo ""

# Check Prometheus -> Alertmanager connection
echo "5. Checking Prometheus -> Alertmanager connection..."
if docker exec prometheus wget -qO- http://alertmanager:9093/-/healthy > /dev/null 2>&1; then
    echo -e "${GREEN}✓${NC} Prometheus can reach Alertmanager"
else
    echo -e "${RED}✗${NC} Prometheus cannot reach Alertmanager"
    echo "   Check network configuration"
fi
echo ""

# Check Alertmanager configuration
echo "6. Checking Alertmanager configuration..."
CONFIG_STATUS=$(curl -s http://localhost:9093/api/v2/status | grep -o '"status":"success"' | wc -l)
if [ "$CONFIG_STATUS" -gt 0 ]; then
    echo -e "${GREEN}✓${NC} Alertmanager configuration loaded"
else
    echo -e "${RED}✗${NC} Alertmanager configuration issue"
fi
echo ""

# Validate configuration syntax
echo "7. Validating Alertmanager config syntax..."
VALIDATION=$(docker exec alertmanager amtool check-config /etc/alertmanager/alertmanager.yml 2>&1)
if echo "$VALIDATION" | grep -q "SUCCESS"; then
    echo -e "${GREEN}✓${NC} Configuration syntax is valid"
else
    echo -e "${YELLOW}⚠${NC} Validation output:"
    echo "$VALIDATION"
fi
echo ""

# Check if any alerts are being received
echo "8. Checking for alerts in Alertmanager..."
ALERTS=$(curl -s http://localhost:9093/api/v2/alerts | grep -o '"labels"' | wc -l)
if [ "$ALERTS" -gt 0 ]; then
    echo -e "${GREEN}✓${NC} Alertmanager has received $ALERTS alert(s)"
else
    echo -e "${YELLOW}⚠${NC} No alerts received yet (check Prometheus Alerts page)"
fi
echo ""

echo "=== Verification Complete ==="
echo ""
echo "Alertmanager URL: http://localhost:9093"
echo "Prometheus URL: http://localhost:9090"
echo ""
echo "Next steps:"
echo "  - Visit http://localhost:9093 to see Alertmanager UI"
echo "  - Check the 'Status' page for configuration"
echo "  - Look at Prometheus Alerts page to see alerts being sent"
echo "  - Proceed to Step 4: Mattermost Setup"
